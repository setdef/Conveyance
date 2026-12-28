# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../../tasks/moves/c_projects"
require_relative "../../../tasks/moves/npm_packages"
require_relative "../../../tasks/moves/trial"

class MovesNpmPackagesTest < Minitest::Test
  FILES = {
    "till.js" => "/** Sells. */\nexport class Till {\n  /** Pays. */\n  pay() {}\n}\n/** Alone. */\n",
    "till.d.ts" => "/** Sells. */\nexport class Till {\n    /** Pays. */\n    pay(): void;\n    /** Only here. */\n    sum: number;\n}\n",
    "other.js" => "/** Has no declarations. */\n",
  }.freeze

  BARE = "export class Till {\n    pay(): void;\n    /** Only here. */\n    sum: number;\n}\n"

  def project(stopped: 0, away: 0)
    Dir.mktmpdir do |folder|
      FILES.each { |path, text| File.binwrite(File.join(folder, path), text) }
      Moves::NpmPackages.new({ "shop" => folder }, home: "/typescript/6.0.3", numbers: { "shop" => { "6" => [stopped, away] } }).projects.first
    end
  end

  # What is wrong when a move leaves +types+ in the declaration file.
  def faults(types, messages = [], **)
    project = project(**)
    project.origin.faults(project, Moves::Outcome.new(after: { "till.d.ts" => types }, messages:, moves: []))
  end

  def test_takes_off_the_comments_that_the_code_has_too
    project = project()

    assert_equal "shop with TypeScript 6.0.3 jsdoc", project.to_s
    assert_equal({ "package.json" => "{}\n", "till.js" => FILES.fetch("till.js"), "till.d.ts" => BARE }, project.files)
    assert_equal({ "till.d.ts:1" => ["/** Sells. */\n"], "till.d.ts:2" => ["/** Pays. */\n"] }, project.origin.comments.transform_keys(&:to_s))
  end

  def test_finds_when_a_comment_is_not_back
    assert_empty faults(FILES.fetch("till.d.ts"))
    assert_empty faults(BARE.sub("    pay", "    /** Pays. */\n    pay"), away: 1)
    assert_equal({ "2 comments aren't back where they were, not 0" => ["till.d.ts:1: /** Sells. */\n", "till.d.ts:2: /** Pays. */\n"] }, faults(BARE))
  end

  def test_finds_when_runs_stop_at_other_comments
    message = "till.js:1: Till has no declaration."

    assert_empty faults(FILES.fetch("till.d.ts"), [message], stopped: 1)
    assert_equal({ "runs stopped at 1 comments, not 0" => [message] }, faults(FILES.fetch("till.d.ts"), [message]))
  end

  def test_every_package_has_its_numbers_and_its_pin
    pinned = File.read(File.expand_path("../../../mise.moves.toml", __dir__)).scan(/^"http:([\w-]+)" = /).flatten

    assert_equal pinned - Moves::CProjects::NAMES, Moves::NpmPackages::NUMBERS.keys
  end
end
