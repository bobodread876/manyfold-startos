set -eu
cd /usr/src/app
d="$PWD/vendor/bundle/ruby/3.4.0"
# MRI uses the compiled system-library bindings. Keep production sources and all licenses.
for name in \
  sqlite3-2.10.2/ports/archives/sqlite-autoconf-3540100.tar.gz \
  ed25519-1.4.0/lib/ed25519_jruby.jar \
  concurrent-ruby-1.3.8/lib/concurrent-ruby/concurrent/concurrent_ruby.jar \
  mini_portile2-2.8.9/test/assets/test-download-archive.tar.gz \
  i18n-js-4.2.4/lib/i18n-js/lint.js \
  graphql-2.6.16/lib/graphql/dashboard/statics/bootstrap-5.3.3.min.js; do
  test -f "$d/gems/$name" && test ! -L "$d/gems/$name" || exit 1
  rm "$d/gems/$name"
done
test -f .yarn/releases/yarn-4.19.0.cjs
rm .yarn/releases/yarn-4.19.0.cjs
test "$(find "$d/cache" -name '*.gem' -type f | wc -l)" -eq 237
find "$d/cache" -type f -name '*.gem' -exec rm '{}' +
find /usr/local/lib/ruby/gems/3.4.0 -type f -name '*.o' -exec rm '{}' +
ruby /runtime/docs.rb
BUNDLE_FROZEN=true BUNDLE_PATH=vendor/bundle bundle check
BUNDLE_FROZEN=true BUNDLE_PATH=vendor/bundle bundle exec ruby -rsqlite3 -rnokogiri -rconcurrent -red25519 -e '
  abort unless RUBY_ENGINE=="ruby" && SQLite3::SQLITE_VERSION=="3.55.0"
  abort unless Nokogiri::HTML5("<p>test</p>").at_css("p").text=="test"
  abort unless Concurrent::AtomicFixnum.new(7).increment==8
  puts "Runtime bindings verified"
'
echo '1143094a66b28e6602676d5a756ba8427ee3ca710ac8808b84b126c223763e1b  bin/docker-entrypoint.sh' | sha256sum -c -
install -m 0755 /runtime/start bin/docker-entrypoint.sh
install -m 0644 /runtime/NOTICES.txt /usr/share/licenses/manyfold/NOTICES.txt
target=/usr/src/app/public/manyfold-local-0155-r1
test ! -e "$target"
mkdir -m 0755 "$target" "$target/ldraw" "$target/rhino"
install -m 0644 /runtime/rhino/rhino3dm.js /runtime/rhino/rhino3dm.wasm "$target/rhino/"
cat /runtime/parts.tgz.part* >/tmp/mf7-ldraw.tgz
echo '684a6f55a97a6866c49eba730dc8ae199188ad4dd16f29aeab274af4522b7944  /tmp/mf7-ldraw.tgz' | sha256sum -c -
tar xzf /tmp/mf7-ldraw.tgz -C "$target/ldraw"
rm /tmp/mf7-ldraw.tgz
test "$(find "$target/ldraw" -type f | wc -l)" -eq 29198
chmod -R a+rX "$target"
