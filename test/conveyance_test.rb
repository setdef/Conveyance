# frozen_string_literal: true

require_relative "test_helper"

class ConveyanceTest < Minitest::Test
  # A release version is the exact text Gem::Version prints for it, so
  # an empty or unnormalized VERSION fails here.
  def test_version_is_a_canonical_rubygems_version
    assert_equal Conveyance::VERSION, Gem::Version.new(Conveyance::VERSION).to_s
  end

  # The tools of a language that a Ruby of its own has loaded after `script`.
  def tools_after(script)
    print = "print [:RDoc, :RBS, :Prism].select { |tool| Object.const_defined?(tool) }"
    IO.popen([RbConfig.ruby, "-I", File.expand_path("../lib", __dir__), "-e", "#{script}; #{print}"], &:read)
  end

  def test_the_core_loads_no_tool_of_a_language
    assert_equal "[]", tools_after("require 'conveyance'")
  end

  # So that a run can say at once that it has started.
  def test_ruby_loads_its_tools_only_when_it_reads_a_project
    made = "require 'conveyance'; require 'conveyance/ruby'; language = Conveyance::Ruby::Kind.new.language('markdown', nil)"

    assert_equal "[]", tools_after(made)
    assert_equal "[:RDoc, :RBS, :Prism]", tools_after("#{made}; language.render(Conveyance::Sources.new({}))")
  end
end
