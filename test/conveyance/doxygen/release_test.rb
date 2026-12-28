# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"

class DoxygenReleaseTest < Minitest::Test
  def release(version) = Conveyance::Doxygen::Release.new(version:)

  def test_takes_the_oldest_and_what_came_later
    assert_equal([nil] * 4, %w[1.9.1 1.9.8 1.18.0 10.0.0].map { |version| release(version).confirm("doxygen") })
  end

  def test_refuses_an_older_one
    error = assert_raises(Conveyance::Unready) { release("1.9.0").confirm("/usr/bin/doxygen") }

    assert_equal "/usr/bin/doxygen is Doxygen 1.9.0, and Conveyance reads doxygen comments with Doxygen 1.9.1 or later. Install a newer one", error.message
  end

  def test_asks_the_program
    assert_match(/\A1\.\d+\.\d+\z/, Conveyance::Doxygen::Release.of(Conveyance::Doxygen::Installation.on_path.path).version)
  end

  HELP = "Make it print one here, or put the folder of another Doxygen in front of its folder on your PATH"

  def refusal(program = "/shims/doxygen") = assert_raises(Conveyance::Unready) { yield program }.message

  def test_a_program_that_prints_something_else_is_no_doxygen
    message = refusal(RbConfig.ruby) { |program| Conveyance::Doxygen::Release.of(program) }

    assert_match(/\A#{Regexp.escape(RbConfig.ruby)} doesn't say its version of Doxygen\. With --version, it prints "ruby \d.*"\. #{HELP}\z/, message)
  end

  def test_has_the_reason_of_a_program_that_fails
    said = "\n mise ERROR No version is set for shim: doxygen \nSet one with: mise use doxygen@1.18.0\n"

    assert_equal "/shims/doxygen doesn't say its version of Doxygen. With --version, it prints \"mise ERROR No version is set for shim: doxygen\". #{HELP}", refusal { |program| Conveyance::Doxygen::VersionAnswer.new(program:, text: said, works: false).version }
    assert_equal "/shims/doxygen doesn't say its version of Doxygen. With --version, it prints \"1.9.8\". #{HELP}", refusal { |program| Conveyance::Doxygen::VersionAnswer.new(program:, text: "1.9.8\n", works: false).version }
    assert_equal "/shims/doxygen doesn't say its version of Doxygen. With --version, it prints \"\". #{HELP}", refusal { |program| Conveyance::Doxygen::VersionAnswer.new(program:, text: "", works: true).version }
  end

  def test_a_program_can_say_why_on_standard_error
    before = ENV.fetch("RUBYOPT", nil)
    ENV["RUBYOPT"] = "--nonsense"

    assert_match(/ it prints "\S.*nonsense.*"\. /, refusal(RbConfig.ruby) { |program| Conveyance::Doxygen::VersionAnswer.of(program).version })
  ensure
    ENV["RUBYOPT"] = before
  end

  def test_finds_the_version_below_a_warning
    assert_equal "1.9.8", Conveyance::Doxygen::VersionAnswer.new(program: "doxygen", text: "a warning\n1.9.8 (c2fe5c3e)\n", works: true).version
  end

  def test_a_program_that_does_not_start
    assert_match(/\A#{Regexp.escape(__FILE__)} doesn't start: [^-]+\. Install Doxygen again, or put the folder of another one in front of its folder on your PATH\z/, refusal(__FILE__) { |program| Conveyance::Doxygen::Release.of(program) })
  end
end
