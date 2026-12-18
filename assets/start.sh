#!/bin/sh
set -eu
cd /usr/src/app
# Never open the first-visitor setup page with a missing or empty database.
test -s /config/manyfold.sqlite3
s6-setuidgid "$PUID:$PGID" bundle exec ruby -rsqlite3 -e '
  db = SQLite3::Database.new("/config/manyfold.sqlite3", readonly: true)
  sql = "SELECT 1 FROM users JOIN users_roles ON users.id=users_roles.user_id
         JOIN roles ON roles.id=users_roles.role_id
         WHERE users.id=? AND roles.name=? AND roles.resource_id IS NULL"
  abort "Original administrator is missing" unless db.get_first_value(sql, [Integer(ENV.fetch("STARTOS_OWNER")), "administrator"])
'
chown redis:redis /var/lib/redis
chmod 700 /var/lib/redis
# Keep Solo's service ordering and its PID 1. Limit the queue to this package
# and preserve unfinished jobs when the server stops for a backup.
cp /opt/startos/redis.sh /etc/s6-overlay/s6-rc.d/redis/run
chmod 755 /etc/s6-overlay/s6-rc.d/redis/run
exec /init
