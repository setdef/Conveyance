# frozen_string_literal: true

require "yaml"
require_relative "../test_helper"

# A job that checks out the commit that was pushed, and not the one that Cutter made
# for the release, tests or builds what nobody gets, and passes. `cutter lint` finds
# such a job in ci.yml, and reads no workflow that ci.yml calls.
class ReleaseCommitTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  CALLED = %r{\A\./(\.github/workflows/.+)\z}

  def test_ci_gives_the_commit_of_the_release_to_every_workflow_of_this_repository_that_it_calls
    refute_empty calls
    calls.each do |name, job|
      assert_equal "${{ needs.prepare.outputs.commit }}", job.dig("with", "commit"), name
      # GitHub leaves the output of a job empty where nothing waits for it.
      assert_includes [*job["needs"]], "prepare", name
    end
  end

  def test_every_checkout_in_a_workflow_that_ci_calls_takes_the_commit_that_it_is_given
    calls.each_value do |call|
      file = call.fetch("uses")[CALLED, 1]
      checkouts = jobs(file).values.flat_map { it.fetch("steps") }.select { it["uses"].to_s.start_with?("actions/checkout@") }

      refute_empty checkouts, file
      assert_equal ["${{ inputs.commit }}"], checkouts.map { it.dig("with", "ref") }.uniq, file
    end
  end

  private def calls = jobs(".github/workflows/ci.yml").select { |_name, job| CALLED.match?(job["uses"]) }

  private def jobs(file) = YAML.safe_load_file(File.join(ROOT, file)).fetch("jobs")
end
