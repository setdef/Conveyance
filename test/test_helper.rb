# frozen_string_literal: true

# Coverage starts before anything from lib loads, so it sees every line.
require_relative "../tasks/test_coverage"
TestCoverage.start

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "conveyance"
require "minitest/autorun"

# What a plan of a project without `leave` leaves alone.
NOTHING_LEFT = Conveyance::LeftAlone.new([], root: ".")
