# frozen_string_literal: true

require_relative "../../typescript"
require_relative "../../../tasks/moves/conveyance"
require_relative "../../../tasks/moves/made_up_javascript"
require_relative "../../../tasks/moves/trial"

class MovesMadeUpJavaScriptTest < Minitest::Test
  HOMES = TypeScriptPackages.pinned.map(&:home)

  def projects(seed, homes = HOMES) = Moves::MadeUpJavaScript.new(seed:, files: 12, homes:).projects

  def test_makes_the_same_modules_each_time
    assert_equal projects(1), projects(1)
    refute_equal projects(1), projects(2)
  end

  def test_makes_a_project_that_typescript_checks_and_one_that_it_does_not
    versions = HOMES.map { |home| File.basename(home) }

    assert_equal versions.flat_map { |version| ["made-up JavaScript with TypeScript #{version}, seed 1 jsdoc", "checked made-up JavaScript with TypeScript #{version}, seed 1 jsdoc"] }, projects(1).map(&:to_s)
    assert_equal([false, true] * 2, projects(1).map { |project| project.files.key?("jsconfig.json") })
  end

  def test_every_comment_comes_back
    project = projects(1, HOMES.first(1)).first
    trial = Dir.mktmpdir(nil, project.home) { |folder| Moves::Trial.new(project, conveyance: Moves::Conveyance.new, folder: File.join(folder, "project")).tap { |tried| assert_empty tried.findings.map(&:to_s) } }

    assert_equal project.origin.comments.size, trial.moved
  end
end
