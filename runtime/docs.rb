# Build a passive reference from the shipped schema. Do not interpret the schema as ERB.
require "json"
require "cgi"
require "digest"
require "fileutils"
path = "app/api/v0/openapi.json"
abort unless Digest::SHA256.file(path).hexdigest == "7ca71106280aac4af8172bdc8c46966c0cdc9a87f753fe03f1ca08899314c0e1"
schema = JSON.parse(File.read(path))
html = <<~HTML
  <!doctype html>
  <html lang="en"><head><meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <meta http-equiv="Content-Security-Policy" content="default-src 'none';style-src 'unsafe-inline';base-uri 'none';form-action 'none'">
  <title>Manyfold API · v0</title>
  <style>
    :root{color-scheme:light dark;font:1rem/1.55 system-ui,sans-serif}
    body{max-width:54rem;padding:1rem;margin:auto;overflow-wrap:anywhere}
    details{border-block-start:1px solid #89898980;padding:.8rem 0}
    summary{cursor:pointer;padding-block:.45rem}
    code{font-weight:700}pre{white-space:pre-wrap;font-size:.9rem;padding:1rem;background:#8881}
    small{display:block;margin-top:.4rem}
  </style></head><body><main><h1>Manyfold API · v0</h1>
  <p>Explore this instance’s endpoints. Open any row for its parameters and responses.</p>
  <p><a href="v0/openapi.json">Open the full OpenAPI schema</a></p>
HTML
count = 0
schema.fetch("paths").each do |route, item|
  item.each do |verb, operation|
    next if verb == "parameters"
    abort unless %w[get head options put post patch delete].include?(verb)
    count += 1
    details = item.slice("parameters").merge("operation" => operation)
    html << "<details><summary><code>" << CGI.escapeHTML(verb.upcase + " " + route)
    html << "</code><small>" << CGI.escapeHTML(operation["summary"].to_s)
    html << "</small></summary><pre>" << CGI.escapeHTML(JSON.pretty_generate(details))
    html << "</pre></details>\n"
  end
end
html << "</main></body></html>\n"
abort unless count == 36 && !html.include?("<%") && !html.include?("<script")
bundle = "vendor/bundle/ruby/3.4.0"
ui = "#{bundle}/gems/rswag-ui-2.17.0"
dist = "#{ui}/node_modules/swagger-ui-dist"
abort unless JSON.parse(File.read("#{dist}/package.json")).fetch("version") == "5.9.4"
abort unless File.read("#{dist}/swagger-ui-bundle.js").include?('version="3.0.6"')
# Keep attribution for the original distribution, outside the static web root.
FileUtils.mkdir_p("/usr/share/licenses/manyfold/swagger")
%w[NOTICE LICENSE].each { |file| FileUtils.cp("#{dist}/#{file}", "/usr/share/licenses/manyfold/swagger/") }
Dir.children(dist).each do |entry|
  f = "#{dist}/#{entry}"
  abort unless File.file?(f) && !File.symlink?(f)
  File.unlink(f)
end
template = "#{ui}/lib/rswag/ui/index.erb"
abort unless File.file?(template) && !File.symlink?(template)
File.write(template, html)
puts "Generated 36 script-free API operations"
source = '<a href="https://github.com/bobodread876/manyfold-startos/tree/v0.155.0_1" rel="noreferrer">StartOS package source</a>'
footer = "app/views/application/_footer.html.erb"
original = File.read(footer)
anchor = '<li class="mb-2"><%= t ".open_source_html" %></li>'
abort unless original.scan(anchor).size == 1
File.write(footer, original.sub(anchor, anchor + "\n        <li class=\"mb-2\">" + source + "</li>"))
File.write(template, html.sub("</main>", "<p>" + source + "</p></main>"))
