require 'rubygems/package'
require 'fileutils'
require 'rbconfig'

# Relocate every file from the new default gems into Ruby's actual standard
# library and native extension trees, including --disable-gems load paths.
lib = RbConfig::CONFIG.fetch('rubylibdir')
arch = RbConfig::CONFIG.fetch('archdir')
home = Gem.default_dir
abort unless lib == '/usr/local/lib/ruby/3.4.0' && home == '/usr/local/lib/ruby/gems/3.4.0'
abort unless arch.start_with?(lib + '/')
vendor = '/usr/src/app/vendor/bundle/ruby/3.4.0'
# RDoc 8 requires newer Prism and RBS. Use this CPU's existing installed
# artifacts from the same runtime, with their specifications and notices.
%w[prism-1.9.0 rbs-4.2.0].each do |id|
  paths = ["gems/#{id}", "specifications/#{id}.gemspec"]
  paths += Dir.glob("extensions/*/*/#{id}", base: vendor)
  paths.each do |name|
    target = File.join(home, name)
    abort if File.exist?(target)
    FileUtils.mkdir_p File.dirname(target)
    FileUtils.cp_r File.join(vendor, name), target
  end
end

{'json'=>['2.9.1','2.21.2'], 'psych'=>['5.2.2','5.5.5'], 'rdoc'=>['6.14.0','8.2.0']}.each do |name,(old,ver)|
  oldspec = File.join(home,'specifications','default',"#{name}-#{old}.gemspec")
  abort unless File.file?(oldspec)
  id = "#{name}-#{ver}"
  pkg = Gem::Package.new("/repair/defaults/#{id}.gem")
  pkg.verify
  spec = pkg.spec
  abort unless spec.full_name == id
  built = "/tmp/defaults/gems/#{id}"
  native = Dir.glob("#{built}/lib/**/*.so")
  abort 'missing compiled native code' if name != 'rdoc' && native.empty?
  # Remove the previous implementation, not just the specification.
  FileUtils.rm_rf [File.join(lib,name), File.join(lib,name+'.rb'), File.join(arch,name), File.join(arch,name+'.so'), File.join(home,'gems',"#{name}-#{old}")]
  FileUtils.rm oldspec
  files=[]
  Dir.glob("#{built}/lib/**/*").sort.each do |src|
    next if File.directory?(src)
    abort if File.symlink?(src)
    rel=src.delete_prefix("#{built}/lib/")
    dest=File.join(rel.end_with?('.so') ? arch : lib,rel)
    FileUtils.mkdir_p File.dirname(dest)
    FileUtils.cp src,dest
    files<<rel
  end
  spec.executables.each do |exe|
    rel=File.join(spec.bindir,exe)
    dst=File.join(home,'gems',id,rel)
    FileUtils.mkdir_p File.dirname(dst)
    FileUtils.cp File.join(built,rel),dst
    files<<rel
  end
  # Retain upstream notices as shipped. Preserve the original gem too.
  notice = "/usr/local/share/licenses/#{id}"
  FileUtils.mkdir_p notice
  Dir.glob("#{built}/{LICENSE*,COPYING*,LEGAL*,README*}").each { |item| FileUtils.cp item,notice if File.file?(item) }
  FileUtils.cp "/repair/defaults/#{id}.gem",notice
  spec.files=files
  File.binwrite(File.join(home,'specifications','default',id+'.gemspec'),spec.to_ruby)
  puts "Updated default #{id}, installed #{files.length} files"
end
