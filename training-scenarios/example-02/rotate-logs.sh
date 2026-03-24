#!/bin/bash

# Log rotation script
# Rotates application logs, compresses old ones, removes very old ones

LOGDIR="/var/log/myapp"
MAX_AGE=30
COMPRESS_AGE=7

# find logs older than COMPRESS_AGE days and gzip them
for f in $(find $LOGDIR -name "*.log" -mtime +$COMPRESS_AGE -not -name "*.gz"); do
    echo "Compressing $f..."
    gzip $f
    if [ $? -ne 0 ]; then
        echo "Failed to compress $f"
    fi
done

# delete logs older than MAX_AGE days
for f in $(find $LOGDIR -name "*.log.gz" -mtime +$MAX_AGE); do
    echo "Deleting $f..."
    rm -f $f
    if [ $? -ne 0 ]; then
        echo "Failed to delete $f"
    fi
done

# also handle access logs in a different directory
ACCESS_LOGDIR="/var/log/myapp/access"
for f in $(find $ACCESS_LOGDIR -name "access_*.log" -mtime +$COMPRESS_AGE); do
    SIZE=$(stat --format=%s "$f" 2>/dev/null)
    if [ "$SIZE" -gt 1048576 ]; then
        echo "Compressing large access log $f ($(($SIZE / 1024))KB)..."
        gzip $f
    else
        echo "Skipping small access log $f ($(($SIZE / 1024))KB)"
    fi
done

for f in $(find $ACCESS_LOGDIR -name "access_*.log.gz" -mtime +$MAX_AGE); do
    echo "Deleting old access log $f..."
    rm -f $f
done

# generate report
TOTAL_LOGS=$(find $LOGDIR -name "*.log" | wc -l)
COMPRESSED_LOGS=$(find $LOGDIR -name "*.log.gz" | wc -l)
TOTAL_SIZE=$(du -sh $LOGDIR 2>/dev/null | cut -f1)

echo "=== Log Rotation Report ==="
echo "Active logs: $TOTAL_LOGS"
echo "Compressed logs: $COMPRESSED_LOGS"
echo "Total size: $TOTAL_SIZE"
echo "=========================="

# write report to file
echo "$(date '+%Y-%m-%d %H:%M:%S') - Active: $TOTAL_LOGS, Compressed: $COMPRESSED_LOGS, Size: $TOTAL_SIZE" >> /var/log/rotation_report.txt
