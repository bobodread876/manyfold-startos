set -eux
cd /repair
sha256sum -c SHA256SUMS
apk --no-network add ./runtime/*.apk
apk --no-network add --virtual .fleet-build ./build/*.apk
cd /usr/src/app
cp /repair/Gemfile.lock Gemfile.lock
d="$PWD/vendor/bundle/ruby/3.4.0"
for old in puma-8.1.2 websocket-driver-0.8.2 websocket-extensions-0.1.5 action_text-trix-2.1.19 omniauth-2.4.2 crass-1.0.8 graphql-2.6.11 bootsnap-1.26.2 rdoc-8.1.0 vite_ruby-3.10.2 rack-proxy-0.8.3; do
 test -e "$d/specifications/$old.gemspec"
 rm -rf "$d/gems/$old" "$d/specifications/$old.gemspec" "$d/cache/$old.gem" "$d"/extensions/*/*/"$old"
done
gem install --local --no-document --ignore-dependencies --install-dir "$d" /repair/gems/*.gem

gem install --local --no-document --ignore-dependencies --install-dir /tmp/defaults /repair/defaults/*.gem
ruby /repair/replace-defaults.rb
rm -rf /tmp/defaults
ruby --disable-gems -rjson -rpsych -e 'abort unless JSON::VERSION=="2.21.2" && Psych::VERSION=="5.5.5"'
ruby -rjson -rpsych -rrdoc -e 'abort unless JSON::VERSION=="2.21.2" && Psych::VERSION=="5.5.5" && RDoc::VERSION=="8.2.0"'
rdoc --version

/bin/sh /repair/sql-runtime.sh
/bin/sh /repair/ruby-runtime.sh
/bin/sh /repair/nc/install.sh
apk --no-network del .fleet-build
export BUNDLE_PATH=vendor/bundle BUNDLE_FROZEN=true BUNDLE_WITHOUT=development:test:mysql:postgres
bundle check
bundle exec ruby -rpuma -rpuma/const -e '
  abort unless Gem.loaded_specs.fetch("puma").version.to_s=="8.1.5"
  abort unless Puma::Const::PUMA_VERSION=="8.1.5" && Puma.ssl?
  abort unless $LOADED_FEATURES.any? { |f| f.end_with?("/puma/puma_http11.so") }
  puts "PASS Puma 8.1.5 native HTTP parser and OpenSSL support loaded"
'
bundle exec ruby -rffi -rllhttp -e '
  module Probe
    extend FFI::Library
    ffi_lib FFI::Library::LIBC
    attach_function :strlen, [:string], :size_t
  end
  abort unless Probe.strlen("mfold")==5
  parser=LLHttp::Parser.new(LLHttp::Delegate.new,type: :response)
  parser << "HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nok"
  parser.finish
  abort unless parser.status_code==200
  begin
    parser.reset
    parser << "invalid\r\n"
    abort "invalid response accepted"
  rescue LLHttp::Error
  end
  puts "PASS system ffi, LLHttp response and error"
'
bundle exec ruby -rwebsocket/driver -rgraphql -rcrass -romniauth -rbootsnap -e '
  abort unless Gem.loaded_specs.fetch("websocket-driver").version.to_s=="0.9.2" && Gem.loaded_specs.fetch("websocket-extensions").version.to_s=="0.3.0"
  abort unless $LOADED_FEATURES.grep(/websocket_mask[.]so/).any?
  text="test message"
  key="abcd"
  abort unless WebSocket::Mask.mask(WebSocket::Mask.mask(text.dup,key),key)==text
  abort unless GraphQL.parse("{ status }").definitions.length==1
  puts "WebSocket native extension and round trip, GraphQL parser and imports passed"
'
bundle exec ruby -rjson -rpsych -rrdoc -rvite_ruby -rrack/proxy -e '
  abort unless Gem.loaded_specs.fetch("rack-proxy").version.to_s=="2.0.2" && Gem.loaded_specs.fetch("vite_ruby").version.to_s=="3.11.1"
  abort unless JSON.parse(JSON.generate({"ok"=>true}))=={"ok"=>true}
  abort unless Psych.safe_load(Psych.dump({"ok"=>true}))=={"ok"=>true}
  puts "Vite Ruby and Rack proxy loaded. JSON and YAML round trips passed."
'
bundle exec ruby -rsqlite3 -rnokogiri -e '
  abort unless SQLite3::SQLITE_VERSION=="3.55.0" && Nokogiri::VERSION=="1.19.8"
  abort unless Nokogiri::VERSION_INFO["libxml"]["source"]=="system"
  abort unless Nokogiri::XML("<proof>pass</proof>").root.text=="pass"
  db=SQLite3::Database.new("/tmp/test-fts-1224.db")
  db.execute("PRAGMA journal_mode=WAL")
  db.execute("CREATE VIRTUAL TABLE articles USING fts5(name)")
  db.execute("INSERT INTO articles VALUES (?)",["hinge"])
  abort unless db.get_first_value("SELECT name FROM articles WHERE articles MATCH ?",["hinge"])=="hinge"
  abort unless db.get_first_value("PRAGMA integrity_check")=="ok"
  db.close
  puts "PASS SQLite FTS5 with WAL, integrity, Nokogiri system XML"
'
rm -f /tmp/test-fts-1224.db
rm -rf /repair
