#!/bin/sh
# This subcontainer runs with the service stopped. No web listener is started.
set -eu
cd /usr/src/app
chown "$PUID:$PGID" /config /models
chmod 750 /config /models
# Rails needs Redis even during database preparation. Keep this instance temporary.
s6-setuidgid redis redis-server --bind 127.0.0.1 --port 6379 --dir /tmp --save '' --appendonly no --daemonize yes --pidfile /tmp/setup.pid
trap 'redis-cli -h 127.0.0.1 shutdown nosave >/dev/null 2>&1 || true' EXIT
bin/docker-entrypoint.sh bundle exec rails runner /opt/startos/admin.rb
