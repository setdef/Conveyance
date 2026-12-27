# frozen_string_literal: true

# ruby tasks/gem_platform.rb GEM
#
# Fledge 0.35.0 writes the platform of every gem with -gnu after it, such as
# x86_64-linux-musl-gnu. RubyGems reads x86_64-linux-musl from that, but looks
# for the gem under the name as written, so `gem install` of the file fails
# with "Unable to find spec" (RubyGems 3.5.22 and 4.0.20). This writes the gem
# again with the platform as RubyGems reads it.

require "rubygems/package"
require "tmpdir"

# The platform in a gem's specification.
class GemPlatform
  def initialize(path)
    @path = File.expand_path(path)
  end

  def normalize
    package = Gem::Package.new(@path)
    specification = package.spec
    platform = specification.platform.to_s
    return if specification.original_platform == platform

    specification.platform = platform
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
