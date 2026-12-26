# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby"

# The notices below are examples. REUSE-IgnoreStart
class CommentBlockTest < Minitest::Test
  # What keeps `comment` from moving, when it is below some code.
  def objections(comment) = Conveyance::Ruby::RubyText.new("lib/a.rb", "a = 1\n#{comment}def pay = 1\n").block_at(2).objections(Conveyance::Ruby::AsWritten.new)

  def assert_asks_about(name, line)
    expected = "has a line that looks like a directive for a tool, #{name}. Put it below a line that is only #--, or if it is documentation, move this comment onto its declaration by hand"

    assert_equal [expected], objections("# Pays.\n#{line}\n"), line
    assert_empty objections("# Pays.\n#--\n#{line}\n"), line
  end

  def assert_moves(line) = assert_empty(objections("# Pays.\n#{line}\n"), line)

  def test_asks_about_a_directive_of_a_tool_it_does_not_know
    {
      "brakeman:ignore" => "# brakeman:ignore",
      "reek:LongMethod" => "#reek:LongMethod { max: 5 }",
      "REUSE-IgnoreStart" => "# REUSE-IgnoreStart",
      "prettier-ignore" => "# prettier-ignore: all ",
      "semgrep_disable" => "  # semgrep_disable(x)",
      "nosemgrep" => "# nosemgrep",
      "NOSONAR" => "# NOSONAR too long",
      "cspell" => "# cspell: disable",
      "zizmor" => "# zizmor: ignore[unpinned-uses]",
      "pragma" => "# pragma: allowlist secret",
      "i18n-tasks-use" => "# i18n-tasks-use t('pay')",
      "@type" => "# @type self: Till",
      "@sg-ignore" => "# @sg-ignore Needs a nil check",
      "@yard-skip" => "# @yard-skip",
      "@formatter:off" => "# @formatter:off",
      "ruff" => "# ruff: noqa",
      "noqa" => "# noqa: E501",
      "nolint" => "# nolint",
      "nosec" => "# nosec B101",
      "rubyfmt" => "# rubyfmt: off",
      "yapf" => "# yapf: on ",
      "shellcheck" => "# shellcheck disable=SC1091",
      "yamllint" => "# yamllint disable-line",
      "codeql" => "# codeql[rb/sql-injection]",
      "lgtm" => "# lgtm[rb/sql-injection]",
      "nocov" => "# nocov",
      "tag" => "# tag::pay[]",
      "snippet-start" => "# snippet-start:[till.pay]",
      "[START" => "# [START pay]",
      "[END" => "# [END pay]",
      "region" => "#region Paying",
      "endregion" => "# endregion",
      "@override" => "# @override(allow_incompatible: true)",
      "@overridable" => "# @overridable",
      "@interface" => "# @interface",
      "@final" => "# @final",
      "@sealed" => "# @sealed",
      "@requires_ancestor" => "# @requires_ancestor: Till",
      "@implements" => "# @implements Till",
      "@dynamic" => "# @dynamic pay",
    }.each { |name, line| assert_asks_about name, line }
  end

  def test_asks_about_what_a_tool_finds_anywhere_in_a_line
    {
      "mutant:disable" => "#   # mutant:disable",
      "@sg-ignore" => "# Pays. @sg-ignore",
      "nosemgrep" => "# Pays. nosemgrep: a.b",
    }.each { |name, line| assert_asks_about name, line }
    # Written out, these would hold in this file.
    [%w[REUSE-Ignore Start], %w[REUSE-Ignore End], %w[:reek: LongMethod]].map(&:join).each { |name| assert_asks_about name, "#   Examples. #{name} now" }
  end

  def test_asks_whether_the_text_below_a_reason_is_more_of_it
    run_on = "has text right below the reason for a directive, standard:disable, that may be more of the reason. Indent that text if it is, or put a line that is only # above it if it is documentation"

    assert_equal [run_on], objections("# standard:disable Metrics/AbcSize -- too long\n# to split\n")
    assert_equal [run_on], objections("# Pays.\n# standard:disable A --\n#   too long\n#to split\n")
    assert_equal 1, objections("# mutant:disable \u2014 it is\n# slow\n").size
  end

  def test_does_not_ask_about_the_text_below_a_reason_that_ends_there
    [
      "# standard:disable A -- too long.\n# Pays.\n",
      "# standard:disable A -- why?\n# Pays.\n",
      "# standard:disable A -- too long\n#\n# Pays.\n",
      "# standard:disable A -- too long\n# standard:enable B\n",
      "# standard:disable A\n# Pays.\n",
      "# standard:disable A -- too\n#   long.\n# Pays.\n",
      "#--\n# standard:disable A -- too long\n# to split\n",
      "# standard:disable A -- too long\n",
    ].each { |comment| assert_empty objections(comment), comment }
  end

  def test_asks_about_a_directive_in_a_form_it_does_not_know
    {
      "rubocop:disable" => "# rubocop:disable Lint/Void because it is",
      "rubocop:future" => "# rubocop:future Lint/Void",
      "standard" => "# standard : disable the alarm",
      "simplecov" => "# simplecov: enable branches",
      "steep:ignore" => "# steep:ignore the rest",
    }.each { |name, line| assert_asks_about name, line }
  end

  def test_asks_about_a_directive_below_one_that_it_knows
    assert_equal 1, objections("# stree-ignore\n# brakeman:ignore\n").size
  end

  def test_asks_about_a_directive_in_an_example
    {
      "rubocop:disable" => "#   rubocop:disable Lint/Void",
      "typed" => "#\n#   typed: true",
      "SPDX-License-Identifier" => "#\n#   SPDX-License-Identifier: MIT",
      "SPDX-SnippetComment" => "#\t\tSPDX-SnippetComment: MIT",
      "@rbs" => "#   @rbs skip",
    }.each { |name, line| assert_asks_about name, line }
  end

  def test_asks_about_a_line_for_an_editor
    ["# -*- mode: ruby -*-", "#vim:ts=2 sw=2:", "  #   vi: set ts=2", "# vim: se nowrap", "# ex: set ts=2:", "# ex:  se ts=2", "# Local Variables:"].each do |line|
      assert_equal ["has a line for an editor in its comment. Put that line in another comment above this one, with a blank line between them"], objections("# Pays.\n#{line}\n"), line
    end
  end

  def test_asks_about_a_type_that_rbs_would_read_differently
    torn = "has a type for RBS that would read differently once the documentation is gone. Put the type below the documentation, under a line that is only #--"

    # RBS takes an example for more of the type, and a line that RDoc follows, too.
    ["#: () -> Integer\n#\n#   till.pay\n", "# @rbs return: Integer -- the sum\n#   :category: Money\n", "#:() -> Integer\n"].each do |comment|
      assert_equal [torn], objections("# Pays.\n#{comment}"), comment
      assert_empty objections("# Pays.\n#--\n#{comment}"), comment
    end
  end

  def test_asks_about_nothing_in_documentation
    [
      "# Till::Drawer has it, and so does re-enable it.",
      "# rdoc-ref:Till",
      "# https://example.com:80/a",
      "# mailto:a@example.com",
      "# sum: the sum",
      "# 10:30am: a_b",
      "# Array[Till]",
      "# till[https://example.com]",
      "# [Required Parameters]",
      "# region of the drawer",
      "# default: on a till",
      "# Turn it off",
      "# Skip re-enabled tills",
      "# @final sum",
      "# See premutant:disable and mutant:disabled.",
      "# skip: whether to skip",
      "# default: ignored when nil",
      "# ignore the rest",
      "# re-enable the drawer",
      "# vim: an editor",
      "# Emacs reads # -*- mode: ruby -*- there.",
      "# @param sum",
      "# @typed",
      "# @abstract",
      "# @!visibility private",
      "# @!attribute [r] sum",
      "#   db:migrate",
      "# See rubocop:disable.",
    ].each { |line| assert_moves line }
  end
end
# REUSE-IgnoreEnd
