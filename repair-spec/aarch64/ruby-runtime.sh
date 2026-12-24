set -eu
cd /usr/src/app
d="$PWD/vendor/bundle/ruby/3.4.0"
cpu=$(apk --print-arch)
test "$cpu" = aarch64 || test "$cpu" = x86_64
extensions="$d/extensions/$cpu-linux-musl/3.4.0"
for name in "ffi-1.17.4-$cpu-linux-musl" "google-protobuf-4.36.2-$cpu-linux-musl" pg_query-6.2.5 pghero-4.1.0; do
    test -f "$d/specifications/$name.gemspec"
    rm -rf "$d/gems/$name" "$d/specifications/$name.gemspec" "$d/cache/$name.gem" "$extensions/$name"
done
# Only the embedded SQLite configuration is supported. Remove unused native client libraries.
for file in /usr/lib/tdbcpostgres1.1.12 /usr/lib/tdbcmysql1.1.12 /usr/lib/libmariadb.so.3 /usr/lib/libpq.so.5 /usr/lib/libpq.so.5.18; do
    test -e "$file"
    rm -rf "$file"
done
apk info -e libffi=3.8.3-r0
gem install --local --no-document --ignore-dependencies --install-dir "$d" /repair/rubysrc/ffi-1.17.4.gem -- --enable-system-libffi
rm -rf "$d/gems/ffi-1.17.4/ext/ffi_c/libffi"
rm -f "$d/cache/ffi-1.17.4.gem" "$extensions/ffi-1.17.4"/gem_make.out "$extensions/ffi-1.17.4"/mkmf.log
for f in "$d/gems/ffi-1.17.4/lib/ffi_c.so" "$extensions/ffi-1.17.4/ffi_c.so";do
    readelf -d "$f" | grep -F '[libffi.so.8]'
done
cd "$d/gems/llhttp-0.6.2/ext/llhttp"
rm -f Makefile *.o *.so
cp /repair/rubysrc/llhttp/* .
ruby extconf.rb
make -j2
for f in ../../lib/llhttp_ext.so "$extensions/llhttp-0.6.2/llhttp_ext.so";do
    test -f "$f"
    install -m 0755 llhttp_ext.so "$f"
done
rm -f *.o *.so mkmf.log Makefile "$d/cache/llhttp-0.6.2.gem"
