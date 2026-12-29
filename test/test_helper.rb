# frozen_string_literal: true

# Coverage starts before anything from lib loads, so it sees every line.
require_relative "../tasks/test_coverage"
TestCoverage.start

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "conveyance"
require "minitest/autorun"

# What a plan of a project without `leave` leaves alone.
NOTHING_LEFT = Conveyance::LeftAlone.new([], root: ".")

module Plans
  # The plan that a run makes for the files of one language.
  def self.of(language, sources, selection: Conveyance::WholeProject.new, left: NOTHING_LEFT) = Conveyance::LanguageFiles.new(language:, sources:, left:).plan(selection)

  # What a run says about a plan's problems.
  def self.said(plan) = Conveyance::WholePlan.new(plans: [plan], unread: [], left_out: []).problems.map(&:to_s)
end
