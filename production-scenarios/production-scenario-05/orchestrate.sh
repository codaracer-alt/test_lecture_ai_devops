#!/usr/bin/env bash
# orchestration engine v2.7 — do not modify without approval from platform-lead
# original author: M.K. (no longer with company)
# last change: 2023-08-14 — "fixed that thing with the ports"

set -euo pipefail

# --- config ---
readonly BG_DIR="${DEPLOY_STATE_DIR:-/opt/platform/state}"
readonly LCK="${BG_DIR}/.deploy.lock"
readonly MAX_W=120
readonly HC_INT=5
readonly HC_RETRIES=12
readonly MIG_TIMEOUT=300
readonly CLN_KEEP=2
readonly LOG_F="${BG_DIR}/deploy-$(date +%Y%m%d-%H%M%S).log"

# --- colors ---
_r() { printf '\033[0;31m%s\033[0m\n' "$*"; }
_g() { printf '\033[0;32m%s\033[0m\n' "$*"; }
_y() { printf '\033[0;33m%s\033[0m\n' "$*"; }
_b() { printf '\033[0;34m%s\033[0m\n' "$*"; }

# --- logging ---
ts() { date '+%Y-%m-%d %H:%M:%S'; }
log() { echo "[$(ts)] $*" | tee -a "$LOG_F"; }
die() { _r "[FATAL] $*" | tee -a "$LOG_F"; exit 1; }
wrn() { _y "[WARN] $*" | tee -a "$LOG_F"; }

# --- locking ---
acq_lock() {
    local c=0
    while [ -f "$LCK" ]; do
        c=$((c + 1))
        [ $c -ge $MAX_W ] && die "Lock wait timeout after ${MAX_W}s — stale lock? Check PID in $LCK"
        sleep 1
    done
    echo $$ > "$LCK"
    trap 'rel_lock' EXIT INT TERM
    log "Lock acquired (PID: $$)"
}

rel_lock() {
    rm -f "$LCK"
    log "Lock released"
}

# --- state management ---
get_active() {
    [ -f "${BG_DIR}/active_slot" ] && cat "${BG_DIR}/active_slot" || echo "blue"
}

get_inactive() {
    [ "$(get_active)" = "blue" ] && echo "green" || echo "blue"
}

set_active() {
    echo "$1" > "${BG_DIR}/active_slot"
    log "Active slot switched to: $1"
}

get_svc_name() {
    local slot=$1 svc=$2
    echo "platform-${svc}-${slot}"
}

# --- health checking ---
hc() {
    local cname=$1 port=${2:-8000} path=${3:-/health}
    local url="http://localhost:${port}${path}"
    local i=0
    _b "Health checking ${cname} at ${url}..."
    while [ $i -lt $HC_RETRIES ]; do
        if docker exec "$cname" curl -sf "$url" > /dev/null 2>&1; then
            _g "✓ ${cname} healthy"
            return 0
        fi
        i=$((i + 1))
        log "Health check ${i}/${HC_RETRIES} failed for ${cname}"
        sleep $HC_INT
    done
    _r "✗ ${cname} failed health check after $((HC_RETRIES * HC_INT))s"
    return 1
}

# --- database operations ---
run_mig() {
    local slot=$1
    local db_cname=$(get_svc_name "$slot" "db")
    local api_cname=$(get_svc_name "$slot" "api")

    log "Running migrations on ${db_cname}..."

    local mig_out
    mig_out=$(docker exec "$api_cname" python -m alembic upgrade head 2>&1) || {
        wrn "Migration output: $mig_out"
        return 1
    }

    log "Migrations complete: $mig_out"
}

check_mig_status() {
    local slot=$1
    local api_cname=$(get_svc_name "$slot" "api")

    docker exec "$api_cname" python -m alembic current 2>/dev/null | grep -q "head" && return 0
    return 1
}

# --- deployment ---
deploy_slot() {
    local slot=$1
    local img=${2:-"mycompany/platform-api:latest"}
    local net="platform-net"

    log "Deploying to slot: ${slot} with image: ${img}"

    local api_name=$(get_svc_name "$slot" "api")
    local wrk_name=$(get_svc_name "$slot" "worker")

    # determine ports based on slot
    local api_port wrk_port
    if [ "$slot" = "blue" ]; then
        api_port=8001
        wrk_port=9001
    else
        api_port=8002
        wrk_port=9002
    fi

    # stop existing containers in this slot (ignore errors)
    docker stop "$api_name" "$wrk_name" 2>/dev/null || true
    docker rm "$api_name" "$wrk_name" 2>/dev/null || true

    # pull latest
    docker pull "$img" || die "Failed to pull image: $img"

    # start api
    docker run -d \
        --name "$api_name" \
        --network "$net" \
        --restart unless-stopped \
        -p "${api_port}:8000" \
        -e "DATABASE_URL=${DATABASE_URL:-postgresql://app:secret@platform-db-${slot}:5432/platform}" \
        -e "REDIS_URL=${REDIS_URL:-redis://platform-redis:6379/0}" \
        -e "WORKER_MODE=false" \
        -e "SLOT=${slot}" \
        --memory 512m \
        --health-cmd "curl -f http://localhost:8000/health || exit 1" \
        --health-interval 15s \
        --health-retries 3 \
        --health-start-period 30s \
        "$img" || die "Failed to start API container: $api_name"

    # start worker
    docker run -d \
        --name "$wrk_name" \
        --network "$net" \
        --restart unless-stopped \
        -e "DATABASE_URL=${DATABASE_URL:-postgresql://app:secret@platform-db-${slot}:5432/platform}" \
        -e "REDIS_URL=${REDIS_URL:-redis://platform-redis:6379/0}" \
        -e "WORKER_MODE=true" \
        -e "SLOT=${slot}" \
        --memory 256m \
        "$img" worker || die "Failed to start worker: $wrk_name"

    log "Containers started for slot: ${slot}"
}

# --- traffic switching ---
switch_traffic() {
    local target_slot=$1
    local target_port
    [ "$target_slot" = "blue" ] && target_port=8001 || target_port=8002

    log "Switching traffic to slot: ${target_slot} (port: ${target_port})"

    # update nginx upstream
    local nginx_cname="platform-proxy"
    docker exec "$nginx_cname" sh -c "
        cat > /etc/nginx/conf.d/upstream.conf << INNEREOF
upstream api_backend {
    server host.docker.internal:${target_port};
}
INNEREOF
        nginx -t && nginx -s reload
    " || {
        _r "Failed to switch traffic!"
        return 1
    }

    _g "Traffic switched to ${target_slot}"
}

# --- rollback ---
do_rollback() {
    local cur=$(get_active)
    local prev=$(get_inactive)

    wrn "ROLLING BACK from ${cur} to ${prev}..."

    # switch traffic back
    switch_traffic "$prev" || die "Rollback traffic switch failed!"

    # update state
    set_active "$prev"

    # stop failed deployment
    local api_name=$(get_svc_name "$cur" "api")
    local wrk_name=$(get_svc_name "$cur" "worker")
    docker stop "$api_name" "$wrk_name" 2>/dev/null || true

    _y "Rollback complete. Active slot: ${prev}"
    log "ROLLBACK COMPLETE — review logs at ${LOG_F}"
}

# --- cleanup ---
cln_old() {
    log "Cleaning up old containers and images..."

    # remove stopped platform containers
    local old_containers
    old_containers=$(docker ps -a --filter "name=platform-" --filter "status=exited" -q)
    if [ -n "$old_containers" ]; then
        echo "$old_containers" | xargs docker rm -f
        log "Removed $(echo "$old_containers" | wc -l) old containers"
    fi

    # remove old images, keep last N
    local old_images
    old_images=$(docker images "mycompany/platform-api" --format '{{.ID}} {{.CreatedAt}}' | \
        sort -k2 -r | tail -n +$((CLN_KEEP + 1)) | awk '{print $1}')
    if [ -n "$old_images" ]; then
        echo "$old_images" | xargs docker rmi -f 2>/dev/null || true
        log "Removed old images"
    fi

    # remove old logs
    find "$BG_DIR" -name "deploy-*.log" -mtime +30 -delete 2>/dev/null || true
    log "Cleanup complete"
}

# --- pre-flight checks ---
preflight() {
    log "Running pre-flight checks..."

    command -v docker >/dev/null || die "docker not found"
    command -v curl >/dev/null || die "curl not found"
    docker info >/dev/null 2>&1 || die "Docker daemon not running"

    [ -d "$BG_DIR" ] || mkdir -p "$BG_DIR"

    # check disk space (need at least 2GB free)
    local free_kb
    free_kb=$(df "$BG_DIR" | tail -1 | awk '{print $4}')
    [ "$free_kb" -lt 2097152 ] && die "Insufficient disk space: ${free_kb}KB free, need 2GB"

    # check if proxy is running
    docker ps --filter "name=platform-proxy" --format '{{.Names}}' | grep -q "platform-proxy" || \
        die "Proxy container (platform-proxy) not running"

    _g "Pre-flight checks passed"
}

# --- main ---
main() {
    local cmd=${1:-"deploy"}
    local img=${2:-"mycompany/platform-api:latest"}

    log "=== Deployment started: cmd=${cmd} img=${img} ==="

    case "$cmd" in
        deploy)
            acq_lock
            preflight

            local target=$(get_inactive)
            log "Target slot: ${target}"

            deploy_slot "$target" "$img"

            local api_name=$(get_svc_name "$target" "api")
            if ! hc "$api_name" 8000; then
                wrn "Health check failed — initiating rollback"
                do_rollback
                die "Deployment failed — rolled back to $(get_active)"
            fi

            # run migrations on the new slot's database
            if ! run_mig "$target"; then
                wrn "Migration failed — initiating rollback"
                do_rollback
                die "Migration failed — rolled back to $(get_active)"
            fi

            # verify migration
            if ! check_mig_status "$target"; then
                wrn "Migration verification failed"
                do_rollback
                die "Migration state inconsistent — rolled back"
            fi

            switch_traffic "$target" || {
                do_rollback
                die "Traffic switch failed — rolled back"
            }

            set_active "$target"

            _g "=== Deployment successful: ${target} slot active ==="
            log "Deployment complete. Active: ${target}"

            cln_old
            ;;

        rollback)
            acq_lock
            do_rollback
            ;;

        status)
            echo "Active slot: $(get_active)"
            echo "---"
            docker ps --filter "name=platform-" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
            ;;

        cleanup)
            acq_lock
            cln_old
            ;;

        *)
            echo "Usage: $0 {deploy|rollback|status|cleanup} [image]"
            exit 1
            ;;
    esac
}

main "$@"
