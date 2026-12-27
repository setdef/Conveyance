# frozen_string_literal: true

require_relative "notices"
require_relative "runtime_notices"
require_relative "rust_extension"
require_relative "rust_library"

NOTICES = File.expand_path("../notices", __dir__)

# The notices of what the app gets now, by Gemfile.lock and the installed gems.
def current_notices
  runtime = RuntimeNotices.new(File.join(RbConfig::CONFIG.fetch("prefix"), "notices"))
  specs = Bundler.definition.specs_for([:default]).reject { |spec| spec.name == "conveyance" || runtime.gem?(spec.name, spec.version.to_s) }.sort_by(&:name)
  gems = specs.map do |spec|
    LicensedWork.new(name: spec.name, version: spec.version.to_s, license: spec.licenses.join(", "), authors: spec.authors, folder: spec.full_gem_path)
  end
  manifests = specs.to_h { |spec| [spec.name, Dir[File.join(spec.full_gem_path, "ext", "*", "Cargo.toml")].first] }.compact
  notices = Notices.new(gems:, libraries: manifests.transform_values { |manifest| RustExtension.new(manifest).libraries }, rust: RustLibrary.new)
  abort "rake notices: the app can't have these yet:\n#{notices.problems.join("\n")}" if notices.problems.any?
  notices
end

desc "Fail when notices/ lacks a notice of a gem or a Rust library that the app gets, or a license needs the maintainer's word"
task :notices do
  stale = current_notices.stale(NOTICES)
  abort "rake notices: the app's gems or Rust changed, and notices/ is as before: #{stale.join(', ')}. Run bundle exec rake notices:write, and commit what it writes." if stale.any?
  puts "The notices are up to date"
end

desc "Write the notices of the gems and the Rust libraries that the app gets, into notices/"
task("notices:write") { current_notices.write(NOTICES) }
