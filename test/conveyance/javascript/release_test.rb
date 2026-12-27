# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"

class ReleaseTest < Minitest::Test
  def readable(*versions) = versions.select { |version| Conveyance::JavaScript::Release.new(version:).readable? }

  def test_reads_with_those_whose_api_it_knows
    known = %w[4.9.5 5.9.3 6.0.3 6.1.0-beta 7.1.0 7.1.2 7.2.0-dev.20261217.1]

    assert_equal known, readable(*known)
  end

  def test_does_not_read_with_any_other
    assert_empty readable("4.8.4", "7.0.0-dev.20260101", "7.0.2", "7.1.0-beta", "8.0.0-beta", "8.0.0")
  end

  def test_reads_its_version_in_a_manifest
    assert_equal "TypeScript 6.0.3", Conveyance::JavaScript::Release.in('{ "name": "typescript", "version": "6.0.3" }').to_s
  end

  def test_the_later_ones_are_programs
    assert_equal([false, true, true], %w[6.0.3 7.1.2 10.0.0].map { |version| Conveyance::JavaScript::Release.new(version:).native? })
  end

  def test_says_which_one_it_is
    assert_equal "TypeScript 7.1.2", Conveyance::JavaScript::Release.new(version: "7.1.2").to_s
  end
end
