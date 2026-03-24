# Incident Report — INC-2024-0892

## Summary

**Severity:** SEV-1 (Production outage)
**Duration:** 47 minutes (02:13 UTC — 03:00 UTC)
**Impact:** All API requests returning 502 errors. Customer-facing application completely down.

## Timeline

| Time (UTC) | Event |
|------------|-------|
| 02:10 | On-call engineer triggered deployment of `mycompany/platform-api:3.3.0` via `./orchestrate.sh deploy mycompany/platform-api:3.3.0` |
| 02:11 | Script reported: deploying to slot "green" |
| 02:12 | New containers started. Health check began. |
| 02:13 | Health check passed on green slot. |
| 02:13 | Migration started on green slot. |
| 02:14 | Migration completed successfully (script reported success). |
| 02:14 | Traffic switched from blue to green. |
| 02:15 | Monitoring alert: 502 error rate exceeded 50% |
| 02:17 | Engineer noticed API logs showing: `sqlalchemy.exc.ProgrammingError: relation "order_events" does not exist` |
| 02:20 | Engineer attempted rollback: `./orchestrate.sh rollback` |
| 02:21 | Rollback script reported: switching traffic back to blue |
| 02:22 | Blue slot containers had been stopped during green deployment. Rollback traffic switch succeeded but blue slot had no running containers. |
| 02:23 | 502 errors continued — now on both slots |
| 02:30 | Engineer manually started blue slot containers with old image (`3.2.1`) |
| 02:35 | Blue slot API started but returned database errors — schema had been migrated to 3.3.0 format |
| 02:40 | Engineer ran manual migration rollback: `docker exec platform-api-blue python -m alembic downgrade -1` |
| 02:45 | Migration downgrade succeeded |
| 02:50 | Blue slot API healthy and processing requests |
| 02:55 | Monitoring confirmed error rate back to normal |
| 03:00 | Incident resolved. Traffic stable on blue slot with version 3.2.1 |

## Observations

1. The new image `3.3.0` included a database migration that added new tables and modified existing columns.
2. The migration ran against the **blue slot's database** (the currently active database), not a separate green database — because both slots share the same PostgreSQL instance.
3. After migration, the blue slot (running old code 3.2.1) was still serving traffic with a schema designed for 3.3.0.
4. The health check on the green slot passed because `/health` only checks if the service responds, not if it can serve real queries.
5. Traffic was switched to green, but the green slot code had a bug: it referenced a table `order_events` that the migration was supposed to create but actually named `order_event` (singular).
6. The rollback script switched traffic back to blue, but the blue containers had already been stopped by the deployment script.
7. Even after manually restarting blue containers, the database schema was now incompatible with the old code.

## Questions for Root-Cause Analysis

- Why did the script run migrations before verifying the new code could actually handle traffic?
- Why does the rollback not check if the target slot's containers are actually running?
- Why is there no database migration rollback in the automated rollback procedure?
- Why does the health check not verify database connectivity with real queries?
- Could this have been prevented with a different deployment strategy?
