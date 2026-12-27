# frozen_string_literal: true

# ruby tasks/gem_platform.rb GEM
#
# Fledge 0.35.0 writes the platform of every gem with -gnu after it, such as
# x86_64-linux-musl-gnu or arm64-darwin-gnu. RubyGems reads the platform
# without it, but `gem install` in the folder of such a file fails with "Unable
# to find spec" (RubyGems 3.5.22, 4.0.20, and 4.1.1), and RubyGems.org would
# take the platform as written. This writes the gem again with the platform as
# RubyGems reads it, and leaves a gem for Linux with glibc as it is. It needs a
# newer RubyGems than 3.4, which reads arm64-darwin-gnu without its -gnu and so
# finds nothing to write.
#
# A gem for musl gets a required RubyGems version too.

require "rubygems/package"
require "tmpdir"

# The platform in a gem's specification.
class GemPlatform
  # RubyGems before 3.3.21 takes a gem for musl on a system with glibc too, where
  # its command can't run. With this on the gem for musl, it takes the gem for
  # glibc there. The gem for glibc goes without it: RubyGems would refuse it on
  # the systems whose RubyGems is that old, such as Debian 12.
  MUSL_RUBYGEMS = Gem::Requirement.new(">= 3.3.21")

  def initialize(path)
    @path = File.expand_path(path)
  end

  def normalize
    package = Gem::Package.new(@path)
    specification = package.spec
    platform = specification.platform.to_s
    requirement = platform.end_with?("-musl") ? MUSL_RUBYGEMS : specification.required_rubygems_version
    return if specification.original_platform == platform && specification.required_rubygems_version == requirement

    specification.platform = platform
    specification.required_rubygems_version = requirement
    Dir.mktmpdir { |folder| write(package, specification, folder) }
  end

  private def write(package, specification, folder)
    package.extract_files(folder)
    Dir.chdir(folder) do
      Gem::DefaultUserInteraction.use_ui(Gem::SilentUI.new) { Gem::Package.build(specification, true, false, @path) }
    end
  end
end

GemPlatform.new(ARGV.fetch(0)).normalize if $PROGRAM_NAME == __FILE__
