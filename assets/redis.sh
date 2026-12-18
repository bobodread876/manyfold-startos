#!/command/with-contenv sh
exec s6-setuidgid redis redis-server --bind 127.0.0.1 --dir /var/lib/redis --appendonly yes --save ''
