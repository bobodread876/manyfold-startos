set -eu
test "$(readlink /usr/lib/libsqlite3.so.0)" = libsqlite3.so.3.54.1
test -f /usr/lib/libsqlite3.so.3.54.1
mkdir -p /tmp/sqlbuild
cd /tmp/sqlbuild
cp /repair/sqlsrc/sqlite-fixed.c sqlite3.c
cp /repair/sqlsrc/sqlite3.h /repair/sqlsrc/sqlite3ext.h .
chmod 644 sqlite3.h sqlite3ext.h
gcc -shared -fPIC -O2 -fstack-protector-strong -D_FORTIFY_SOURCE=2 -fno-strict-aliasing \
 -DSQLITE_THREADSAFE=1 -DSQLITE_ENABLE_COLUMN_METADATA -DSQLITE_ENABLE_DBSTAT_VTAB \
 -DSQLITE_ENABLE_FTS3 -DSQLITE_ENABLE_FTS3_PARENTHESIS -DSQLITE_ENABLE_FTS4 -DSQLITE_ENABLE_FTS5 \
 -DSQLITE_ENABLE_GEOPOLY -DSQLITE_ENABLE_MATH_FUNCTIONS -DSQLITE_ENABLE_RTREE \
 -DSQLITE_ENABLE_STAT4 -DSQLITE_ENABLE_UNLOCK_NOTIFY -DSQLITE_ENABLE_PREUPDATE_HOOK \
 -DSQLITE_ENABLE_SESSION -DSQLITE_ENABLE_SNAPSHOT -DSQLITE_ENABLE_API_ARMOR -DSQLITE_ENABLE_EXPLAIN_COMMENTS \
 -DSQLITE_ENABLE_NORMALIZE -DSQLITE_ENABLE_FTS3_TOKENIZER -DSQLITE_TEMP_STORE=1 -DSQLITE_DQS=0 -DSQLITE_SECURE_DELETE \
 -Wl,-z,relro,-z,now,-soname,libsqlite3.so.0 -o libsqlite3.so.3.55.0-atoll sqlite3.c -lm -ldl -lpthread
strip --strip-unneeded libsqlite3.so.3.55.0-atoll
install -m 0755 libsqlite3.so.3.55.0-atoll /usr/lib/
ln -sf libsqlite3.so.3.55.0-atoll /usr/lib/libsqlite3.so.0
rm /usr/lib/libsqlite3.so.3.54.1
test ! -e /usr/lib/libsqlite3.so
ln -s libsqlite3.so.0 /usr/lib/libsqlite3.so
cd /usr/src/app
d="$PWD/vendor/bundle/ruby/3.4.0"
for old in sqlite3-2.10.2-*-linux-musl nokogiri-1.19.7-*-linux-musl pg-1.7.0-*-linux-musl mysql2-0.5.6; do
 for dir in "$d"/gems/$old;do
  test -d "$dir";n=${dir##*/}
  rm -rf "$dir" "$d/specifications/$n.gemspec" "$d/cache/$n.gem" "$d"/extensions/*/*/"$n"
 done
done
gem install --local --no-document --ignore-dependencies --install-dir "$d" /repair/sqlsrc/mini_portile2-2.8.9.gem
gem install --local --no-document --ignore-dependencies --install-dir "$d" /repair/sqlsrc/sqlite3-2.10.2.gem -- --enable-system-libraries --with-sqlite3-include=/tmp/sqlbuild --with-sqlite3-lib=/usr/lib
gem install --local --no-document --ignore-dependencies --install-dir "$d" /repair/sqlsrc/nokogiri-1.19.8.gem -- --use-system-libraries
rm /usr/lib/libsqlite3.so
rm -rf /tmp/sqlbuild
for f in "$d"/gems/sqlite3-2.10.2/lib/sqlite3/sqlite3_native.so "$d"/gems/nokogiri-1.19.8/lib/nokogiri/nokogiri.so; do
 test -e "$f"; readelf -d "$f" |grep NEEDED
done
