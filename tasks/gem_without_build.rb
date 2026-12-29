# frozen_string_literal: true

# ruby tasks/gem_without_build.rb FILE
#
# Installs FILE, the gem for the platform ruby as `fledge build` writes it, which
# a person gets on a computer that the app has no build for, and fails unless the
# install stops and says so. It stops on every computer, so it runs on any.
#
# CI runs this file on whichever Ruby an image has, so it keeps to Ruby 3.2 and
# the standard library.

require "open3"
require "rubygems/package"
require "tmpdir"
require_relative "app_check"
require_relative "environment"

# The gem that has no app in it.
class GemWithoutBuild
  def initialize(path, version:, inherited: ENV)
    @path = File.expand_path(path)
    @version = version
    @inherited = inherited
  end

  # Raises AppCheck::Failure unless a release can have the gem.
  def check
    publishable
    Dir.mktmpdir { |folder| stops(*install(folder)) }
  end

  private def publishable
    written = Gem::Package.new(@path).spec.original_platform.to_s
    name = "conveyance-#{@version}.gem"
    return if written == "ruby" && File.basename(@path) == name

    fail!("its platform is #{written.inspect}, and the gem for computers without a build is #{name}, with the platform \"ruby\"")
  end

  # From the folder that has the file, as a person installs it, and with
  # nothing on PATH but Ruby's folder, so no compiler.
  private def install(folder)
    gem = Environment.program("gem", path: @inherited.fetch("PATH"), extensions: [".cmd", ".bat", ".exe", ""])
    environment = Environment.cleared(home: folder, path: [File.dirname(gem)], inherited: @inherited)
    command = [gem, "install", "--no-document", "--no-user-install", File.basename(@path)]
    Open3.capture2e(environment.merge("GEM_HOME" => File.join(folder, "gems")), *command, chdir: File.dirname(@path), unsetenv_others: true)
  end

  private def stops(output, status)
    fail!("it installed, and has to stop:\n#{output}") if status.success?

    message = "conveyance #{@version} wasn't installed. This gem is for computers that conveyance has no build for, and has no app in it."
    fail!("it stopped without saying #{message.inspect}:\n#{output}") unless output.include?(message)
  end

  private def fail!(message) = raise(AppCheck::Failure, message)
end

if $PROGRAM_NAME == __FILE__
  version = File.read(File.expand_path("../lib/conveyance/version.rb", __dir__))[/VERSION = "([^"]+)"/, 1]
  begin
    GemWithoutBuild.new(ARGV.fetch(0), version:).check
    puts "#{ARGV.fetch(0)}: stops the install and says that there is no build"
  rescue AppCheck::Failure => failure
    abort "#{ARGV.fetch(0)}: #{failure.message}"
  end
end
