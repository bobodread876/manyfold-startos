#!/bin/sh
set -eu
test "$(redis-cli -h 127.0.0.1 ping)" = PONG
wget -q -T 6 -O /dev/null http://127.0.0.1:3214/health
