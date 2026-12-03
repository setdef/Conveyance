# frozen_string_literal: true

require_relative "../test_helper"

module Conveyance
  class UsageTest < Minitest::Test
    FIXTURES = File.expand_path("../fixtures", __dir__)

    def setup
      @usage = Usage.load
    end

    def test_the_spec_has_the_version_of_the_gem
      assert_equal VERSION, @usage.version
    end

    def test_the_long_version_is_the_name_and_the_version
      assert_equal "conveyance #{VERSION}", Ferro::UsageLib::Spec.parse_file(Usage::PATH).long_version
    end

    def test_no_flags_is_a_plain_run
      assert_equal Options.new(check: false, quiet: false, project: nil), @usage.parse([])
    end

    def test_reads_every_flag
      assert_equal Options.new(check: true, quiet: true, project: "gems/shop"), @usage.parse(%w[--check -q -C gems/shop])
    end

    def test_reads_the_long_form_of_project
      assert_equal "gems/shop", @usage.parse(%w[--project=gems/shop]).project
    end

    def test_short_help_is_a_page_with_no_exit_statuses
      page = @usage.parse(%w[-h])

      assert_instance_of Usage::Page, page
      assert_match(/\AConveyance #{Regexp.escape(VERSION)}\n/, page.text)
      assert_match(/^Usage: conveyance \[FLAGS\]$/, page.text)
      refute_includes page.text, "Exit status"
    end

    def test_long_help_is_a_page_that_ends_with_the_exit_statuses_of_the_spec
      page = @usage.parse(%w[--help])

      assert_includes page.text, "Conveyance writes nothing until RDoc renders every entry the same"
      assert_includes page.text, "\nExit status:\n  0    Every doc comment is on its declaration"
      assert_includes page.text, "\n  130  You interrupted Conveyance with Ctrl-C.\n"
    end

    def test_help_among_other_flags_is_still_help
      assert_instance_of Usage::Page, @usage.parse(%w[--check -qh])
    end

    def test_dash_capital_v_is_the_bare_version
      assert_equal VERSION, @usage.parse(%w[-V]).text
    end

    def test_version_is_the_name_and_the_version
      assert_equal "conveyance #{VERSION}", @usage.parse(%w[--version]).text
    end

    def test_refuses_an_unknown_flag
      error = assert_raises(Usage::Mistake) { @usage.parse(%w[--chek]) }
      assert_equal "Invalid flag `--chek`: no such flag", error.message
    end

    def test_refuses_a_word
      error = assert_raises(Usage::Mistake) { @usage.parse(%w[lib/foo.rb]) }
      assert_equal "unexpected word: lib/foo.rb", error.message
    end

    def test_refuses_the_word_help
      error = assert_raises(Usage::Mistake) { @usage.parse(%w[help]) }
      assert_equal "unexpected word: help", error.message
    end

    def test_refuses_project_with_no_folder
      error = assert_raises(Usage::Mistake) { @usage.parse(%w[-C]) }
      assert_equal "Invalid flag `--project`: requires an argument", error.message
    end

    def test_refuses_what_the_parse_reports_without_raising
      error = assert_raises(Usage::Mistake) { Usage.load(File.join(FIXTURES, "needs-a-word.usage.kdl")).parse([]) }
      assert_equal "Missing required arg: <word>", error.message
    end
  end
end
