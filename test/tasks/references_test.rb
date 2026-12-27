# frozen_string_literal: true

require_relative "../test_helper"
require "tmpdir"
require_relative "../../tasks/references"

class ReferencesTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  SPEC = <<~KDL
    bin "shop"
    about "Sell things"
    long_about "Sells things, and counts them."
    flag "-q --quiet" global=#true help="Say less"
    flag "--version" help="Print the version"
    cmd "open" help="Open the shop" {
      long_help "Opens the shop for a day."
      arg "[day]" help="A day" {
        choices "monday" "friday"
      }
      flag "--till <name>" help="Use a till" {
        long_help "Uses this till."
      }
      example "shop open monday" header="Open on a Monday"
    }
    cmd "close" help="Close the shop" {
      flag "--till <name>" help="Use a till" {
        long_help "%s"
      }
    }
    exit_code 3 "The shop is on fire."
  KDL

  SCHEMA = <<~KDL
    document {
        node open description="When the shop opens." {
            prop on description="The day." {
                required #true
                type string
                enum monday friday
            }
            children {
                node tills description="The folders of tills." {
                    value {
                        min 1
                    }
                }
            }
        }
    }
  KDL

  def test_the_page_of_the_command_line_has_everything_that_the_spec_says
    page = command_page

    ["# The `shop` command", "Sells things, and counts them.", "| [`open`](#shop-open) | Open the shop |", "## `shop open`\n\nOpens the shop for a day.", "is one of `monday`, `friday`. A day.", "# Open on a Monday\nshop open monday\n", "### `-q, --quiet`\n\nSay less.", "| `3` | The shop is on fire. |"].each { |part| assert_includes page, part }
  end

  def test_a_flag_of_two_commands_is_there_once
    assert_equal 1, command_page.scan("### `--till`").size
    assert_includes command_page, "Uses this till.\n\n- **Usage:** `--till <name>`\n- **Commands:** [`open`](#shop-open), [`close`](#shop-close)\n"
    assert_includes command_page, "[`--till`](#--till)"
  end

  def test_says_which_flags_go_after_every_command
    assert_includes command_page, "Say less.\n\n- **Commands:** every command\n"
    assert_includes command_page, "Print the version.\n\n- **Commands:** none"
  end

  def test_a_flag_cannot_say_two_things
    assert_equal "--till <name> has 2 texts", assert_raises(KeyError) { command_page("Uses that till.") }.message
  end

  def test_the_page_of_the_settings_has_every_word_of_the_schema
    page = page_of("a.schema.kdl", SCHEMA) { SettingsPage.new(it) }

    assert_includes page, "| [`open`](#open) | On a line of its own | `on`, and then braces if you need them |\n| [`on`](#on) | Right after `open` | `=monday` or `=friday` |\n| [`tills`](#tills) | In the braces of `open` | One or more paths |\n"
    assert_includes page, "## `open`\n\nWhen the shop opens.\n\n### `on`\n\nThe day.\n\n- **Values:** `monday`, `friday`\n- **Required:** yes\n\n### `tills`\n\nThe folders of tills.\n"
  end

  def test_no_page_has_lines_that_a_template_left_empty
    References.new(ROOT).pages.each_value { |page| refute_match(/\n\n\n|\n\n\z/, page) }
  end

  def test_says_which_pages_are_as_before
    Dir.mktmpdir do |root|
      %w[conveyance.usage.kdl conveyance.schema.kdl].each { FileUtils.cp(File.join(ROOT, it), root) }
      FileUtils.mkdir_p(File.join(root, "docs", "reference"))
      references = References.new(root)

      assert_equal %w[docs/reference/command.md docs/reference/settings.md], references.stale
      references.write

      assert_empty references.stale
      File.write(File.join(root, "docs/reference/settings.md"), "By hand.")

      assert_equal %w[docs/reference/settings.md], references.stale
    end
  end

  private def command_page(text = "Uses this till.") = page_of("a.usage.kdl", format(SPEC, text)) { CommandPage.new(it) }

  private def page_of(name, text)
    Dir.mktmpdir do |folder|
      file = File.join(folder, name)
      File.write(file, text)
      yield(file).to_s
    end
  end
end
