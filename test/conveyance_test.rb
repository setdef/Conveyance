# frozen_string_literal: true

require_relative "test_helper"
require "open3"

class ConveyanceTest < Minitest::Test
  # A release version is the exact text Gem::Version prints for it, so
  # an empty or unnormalized VERSION fails here.
  def test_version_is_a_canonical_rubygems_version
    assert_equal Conveyance::VERSION, Gem::Version.new(Conveyance::VERSION).to_s
  end

  # Asserts which tools of a language a Ruby of its own has loaded after `script`.
  def assert_tools(tools, script)
    print = "print [:RDoc, :RBS, :Prism].select { |tool| Object.const_defined?(tool) }"
    out, err, status = Open3.capture3(RbConfig.ruby, "-I", File.expand_path("../lib", __dir__), "-e", "#{script}; #{print}")

    assert_equal [tools.inspect, "", 0], [out, err, status.exitstatus]
  end

  def test_the_core_loads_no_tool_of_a_language
    assert_tools [], "require 'conveyance'"
  end

  # So that a run can say at once that it has started.
  def test_ruby_loads_its_tools_only_when_it_reads_a_project
    made = "require 'conveyance'; require 'conveyance/ruby'; language = Conveyance::Ruby::Kind.new.language('markdown', nil)"

    assert_tools [], made
    assert_tools %i[RDoc RBS Prism], "#{made}; language.render(Conveyance::Sources.new({}))"
  end
end
