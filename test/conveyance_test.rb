# frozen_string_literal: true

require_relative "test_helper"

class ConveyanceTest < Minitest::Test
  # A release version is the exact text Gem::Version prints for it, so
  # an empty or unnormalized VERSION fails here.
  def test_version_is_a_canonical_rubygems_version
    assert_equal Conveyance::VERSION, Gem::Version.new(Conveyance::VERSION).to_s
  end

  def test_the_core_loads_no_tool_of_a_language
    script = "require 'conveyance'; print [:RDoc, :RBS, :Prism].select { |tool| Object.const_defined?(tool) }"

    assert_equal "[]", IO.popen([RbConfig.ruby, "-I", File.expand_path("../lib", __dir__), "-e", script], &:read)
  end
end
