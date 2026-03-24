#!/bin/bash

# Deploy script - written quickly, needs cleanup

app="myapp"
env="prod"
server1="10.0.1.10"
server2="10.0.1.11"
server3="10.0.1.12"

echo "deploying $app to $env"

# build
cd /home/deploy/apps/$app
tar czf /tmp/$app.tar.gz .
if [ $? -ne 0 ]; then
echo "tar failed"
exit 1
fi

# copy to servers
scp /tmp/$app.tar.gz deploy@$server1:/opt/apps/
scp /tmp/$app.tar.gz deploy@$server2:/opt/apps/
scp /tmp/$app.tar.gz deploy@$server3:/opt/apps/

# deploy on each server
ssh deploy@$server1 "cd /opt/apps && tar xzf $app.tar.gz && systemctl restart $app"
ssh deploy@$server2 "cd /opt/apps && tar xzf $app.tar.gz && systemctl restart $app"
ssh deploy@$server3 "cd /opt/apps && tar xzf $app.tar.gz && systemctl restart $app"

# check status
sleep 5
ssh deploy@$server1 "systemctl status $app"
ssh deploy@$server2 "systemctl status $app"
ssh deploy@$server3 "systemctl status $app"

echo "deploy done"

# cleanup - sometimes we forget this
rm /tmp/$app.tar.gz

# send notification
curl -X POST https://hooks.slack.com/services/T00000000/B00000000/XXXXXXXXXXXXXXXXXXXXXXXX -d '{"text":"Deploy of '$app' to '$env' complete"}'
