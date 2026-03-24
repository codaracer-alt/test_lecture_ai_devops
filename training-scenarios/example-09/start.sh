#!/bin/bash
# Start all services

# Start nginx
nginx &

# Start the API with gunicorn  
cd /app && gunicorn --bind 0.0.0.0:5000 --workers 4 app:app &

# Start the Celery worker
cd /app && celery -A tasks worker --loglevel=info &

# Wait for any process to exit
wait -n

# Exit with status of process that exited first
exit $?
