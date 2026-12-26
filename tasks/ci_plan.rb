# frozen_string_literal: true

require "bundler"
require "digest"
require_relative "commit"
require_relative "system_code"

# Whether a CI run takes one of GitHub's Macs, which are few, and why. A Mac
# compiles the app's gems when one of them, Ruby, or Fledge changes, checks an
# app before people get it, and tests code that depends on the system when
# that code changes. CI runs this file as:
#
#   VERSION=... BASE=... ruby tasks/ci_plan.rb >> "$GITHUB_OUTPUT"
#
# VERSION is the version that Cutter names for the run, empty for none. BASE is
# the commit of the branch's last run that passed, empty for none. In the
# build cop's search, FAILED_ON_MAC says whether the job that failed ran on a
# Mac.
class CiPlan
  # The files whose code runs on a Mac.
  CODE = %r{\A(?:(?:lib|tasks|test)/.+\.(?:rb|rake)|exe/.+)\z}

  # The workflow that says what the job on a Mac does.
  WORKFLOW = ".github/workflows/ci.yml"

  # The file that states the app's version.
  VERSION_FILE = "lib/conveyance/version.rb"

  def initialize(head:, base:, version:, failed_on_mac: nil)
    @head = head
    @base = base
    @version = version
    @failed_on_mac = failed_on_mac
  end

  # Why the run takes a Mac, and nothing when it takes none.
  def reasons
    return @failed_on_mac ? ["the job that failed ran on a Mac"] : [] unless @failed_on_mac.nil?

    release = releases? ? ["the run would release #{@version}"] : []
    release + changes
  end

  def outputs = { "mac" => !reasons.empty?, "gems_key" => gems_key(@head), "bundle_key" => bundle_key }

  # Whether the run would release its version. Cutter releases a commit only
  # when its files state that version. In a run of any other, it commits the
  # version to them, and the run of that commit releases it.
  private def releases? = !@version.empty? && @head.read(VERSION_FILE).to_s.include?("VERSION = \"#{@version}\"")

  # Names the gems that `fledge vendor` compiled. Fledge compiles one again for
  # another lock of it or of what it depends on, other build options, or
  # another Ruby in Fledge's runtime, which fledge.kdl and Fledge's version
  # choose.
  private def gems_key(commit) = digest(pin(commit, "github:setdef/Fledge"), pin(commit, "rust"), commit.read("fledge.kdl"), app_gems(commit))

  # Names the gems that Bundler installed for the tests.
  private def bundle_key = digest(ruby(@head), pin(@head, "rust"), @head.read("Gemfile.lock").gsub(/^ +conveyance \(.*\n/, ""))

  # The Ruby that the tests run on.
  private def ruby(commit) = pin(commit, "github:outfit-rb/builds")

  # What Gemfile.lock locks for the gems that the app gets: what Conveyance
  # depends on, and what those depend on.
  private def app_gems(commit)
    specs = Bundler::LockfileParser.new(commit.read("Gemfile.lock")).specs
    names = ["conveyance"]
    loop do
      more = specs.select { |spec| names.include?(spec.name) }.flat_map { |spec| spec.dependencies.map(&:name) } - names
      break if more.empty?

      names |= more
    end
    locked = specs.select { |spec| names.include?(spec.name) && spec.name != "conveyance" }
    locked.map { |spec| "#{spec.full_name} #{spec.source.options['revision']}" }.sort.join("\n")
  end

  # The line of mise.toml that pins +tool+.
  private def pin(commit, tool) = commit.read("mise.toml")[/^"?#{Regexp.escape(tool)}"? = .*$/] || raise(KeyError, "mise.toml pins no #{tool}")

  private def digest(*parts) = Digest::SHA256.hexdigest(parts.join("\0"))

  private def changes
    changed = @base && @head.changed_since(@base)
    return ["no run has passed to compare this commit with"] unless changed

    reasons = []
    reasons << "the app's gems, Ruby, or Fledge changed" if gems_key(@head) != gems_key(@base) || ruby(@head) != ruby(@base)
    reasons << "the CI workflow changed" if changed.include?(WORKFLOW)
    reasons + changed.grep(CODE).flat_map { |path| [path, namesake(path)].compact }.uniq.filter_map { |path| dependence(path) }
  end

  # The file that a file of tests is named for.
  private def namesake(path)
    name = path[%r{\Atest/(.+)_test\.rb\z}, 1]
    name && (name.start_with?("tasks/") ? "#{name}.rb" : "lib/#{name}.rb")
  end

  # What makes +path+ depend on the system, before or after the change.
  private def dependence(path)
    uses = [@head, @base].filter_map { |commit| commit.read(path) }.map { |source| SystemCode.uses(source) }
    return "#{path} isn't Ruby that Prism can read" if uses.include?(nil)

    constructs = uses.reduce([], :|)
    "#{path} has #{constructs.join(', ')}" unless constructs.empty?
  end
end

if $PROGRAM_NAME == __FILE__
  base = ENV.fetch("BASE")
  plan = CiPlan.new(head: Commit.new(Dir.pwd, "HEAD"), base: (Commit.new(Dir.pwd, base) unless base.empty?),
    version: ENV.fetch("VERSION"), failed_on_mac: { "true" => true, "false" => false }[ENV.fetch("FAILED_ON_MAC", "")])
  reasons = plan.reasons
  warn(reasons.empty? ? "macOS: nothing here can differ there" : reasons.map { |reason| "macOS: #{reason}" })
  plan.outputs.each { |name, value| puts "#{name}=#{value}" }
end
