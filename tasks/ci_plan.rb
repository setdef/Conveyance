# frozen_string_literal: true

require "bundler"
require "digest"
require_relative "commit"
require_relative "system_code"

# Whether a CI run takes one of GitHub's computers that are few, and why. Each
# system's computer checks its app before people get it, and tests code that
# depends on the system when that code changes. CiPlan::Mac and CiPlan::Windows
# say what else only theirs can show. CI runs this file as:
#
#   BASE=... ruby tasks/ci_plan.rb >> "$GITHUB_OUTPUT"
#
# BASE is the commit of the branch's last run that passed, empty for none. In the
# build cop's search, and only there, FAILED_JOBS names the jobs that failed.
# GitHub sets GITHUB_EVENT_NAME, which says whether a push started the run.
class CiPlan
  # The files whose code runs on each system.
  CODE = %r{\A(?:(?:lib|tasks|test)/.+\.(?:rb|rake)|exe/.+)\z}

  # The workflow that says what the job on each system does.
  WORKFLOW = ".github/workflows/ci.yml"

  # The file that states the app's version.
  VERSION_FILE = "lib/conveyance/version.rb"

  def initialize(head:, base:, pushed:, failed_jobs: nil)
    @head = head
    @base = base
    @pushed = pushed
    @failed_jobs = failed_jobs
  end

  # Why the run takes the computer, and nothing when it takes none.
  def reasons
    return search unless @failed_jobs.nil?
    return ["no push started the run, so its jobs do all of their work"] unless @pushed

    release + changes
  end

  # The reasons, as CI's log has them.
  def report
    found = reasons
    found.empty? ? ["#{system_name}: nothing here can differ there"] : found.map { |reason| "#{system_name}: #{reason}" }
  end

  private def search = @failed_jobs.include?(job) ? ["the job that failed ran on #{computer}"] : []

  # A version without a tag is about to come out: in this run, or for 1.0.0, once
  # a person has seen this run pass and pushes the tag. Cutter names no version
  # for the second, so the plan goes by the tag.
  private def release
    version = @head.read(VERSION_FILE)[/VERSION = "(.+)"/, 1]
    @head.tag?("v#{version}") ? [] : ["v#{version} isn't out yet"]
  end

  # Names the gems that Bundler installed for the tests.
  private def bundle_key = digest(ruby(@head), pin(@head, "rust"), @head.read("Gemfile.lock").gsub(/^ +conveyance \(.*\n/, ""))

  # The Ruby that the tests run on.
  private def ruby(commit) = pin(commit, "github:outfit-rb/builds")

  # The line of mise.toml that pins +tool+.
  private def pin(commit, tool) = commit.read("mise.toml")[/^"?#{Regexp.escape(tool)}"? = .*$/] || raise(KeyError, "mise.toml pins no #{tool}")

  private def digest(*parts) = Digest::SHA256.hexdigest(parts.join("\0"))

  private def changes
    changed = @base && @head.changed_since(@base)
    return ["no run has passed to compare this commit with"] unless changed

    reasons = own_changes(changed)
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

  # What a Mac does, besides what every system's computer does: it compiles the
  # app's gems, when one of them, Ruby, or Fledge changes.
  class Mac < self
    def outputs = { "mac" => !reasons.empty?, "gems_key" => gems_key(@head), "bundle_key" => bundle_key }

    private def job = "macos"

    private def computer = "a Mac"

    private def system_name = "macOS"

    private def own_changes(_changed)
      return [] if gems_key(@head) == gems_key(@base) && ruby(@head) == ruby(@base)

      ["the app's gems, Ruby, or Fledge changed"]
    end

    # Names the gems that `fledge vendor` compiled. Fledge compiles one again for
    # another lock of it or of what it depends on, other build options, or
    # another Ruby in Fledge's runtime, which fledge.kdl and Fledge's version
    # choose.
    private def gems_key(commit) = digest(pin(commit, "github:setdef/Fledge"), pin(commit, "rust"), commit.read("fledge.kdl"), app_gems(commit))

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
  end

  # What Windows does, besides what every system's computer does: it tests with
  # the tools that mise.windows.toml lists. Linux builds the app for Windows,
  # gems and all.
  class Windows < self
    def outputs = { "windows" => !reasons.empty? }

    private def job = "windows"

    private def computer = "a Windows computer"

    private def system_name = "Windows"

    private def own_changes(changed) = changed.include?("mise.windows.toml") ? ["mise.windows.toml changed"] : []
  end
end

if $PROGRAM_NAME == __FILE__
  base = ENV.fetch("BASE")
  run = {
    head: Commit.new(Dir.pwd, "HEAD"),
    base: (Commit.new(Dir.pwd, base) unless base.empty?),
    pushed: ENV.fetch("GITHUB_EVENT_NAME") == "push",
    failed_jobs: ENV["FAILED_JOBS"]&.split,
  }
  plans = [CiPlan::Mac, CiPlan::Windows].map { |system| system.new(**run) }
  warn(plans.flat_map(&:report))
  plans.map(&:outputs).reduce(:merge).each { |name, value| puts "#{name}=#{value}" }
end
