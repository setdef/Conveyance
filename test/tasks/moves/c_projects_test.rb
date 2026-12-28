# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../../tasks/moves/c_projects"
require_relative "../../../tasks/moves/conveyance"
require_relative "../../../tasks/moves/trial"

class MovesCProjectsTest < Minitest::Test
  FILES = {
    "CMakeLists.txt" => "project(till)\n",
    "docs/api.Doxyfile" => "PROJECT_NAME = till\n",
    "include/till.H" => "int till_pay(int cents);\n",
    "src/till.cpp" => "/** Takes +cents+. */\nint till_pay(int cents) { return cents; }\n",
    "README.md" => "Till\n",
    "src/CMakeLists.txt" => "add_library(till till.cpp)\n",
  }.freeze

  def projects(record = "")
    Dir.mktmpdir do |folder|
      home = File.join(folder, "1.2.0")
      FILES.each do |path, text|
        FileUtils.mkdir_p(File.dirname(File.join(home, path)))
        File.binwrite(File.join(home, path), text)
      end
      File.write(File.join(folder, "till.txt"), record)
      yield Moves::CProjects.new({ "till" => home }, records: folder, found: File.join(folder, "found")).projects.first, folder
    end
  end

  def test_takes_the_files_that_conveyance_reads
    projects do |project, _folder|
      assert_equal "till 1.2.0 doxygen", project.to_s
      assert_equal %w[CMakeLists.txt docs/api.Doxyfile include/till.H src/till.cpp], project.files.keys
    end
  end

  def test_moves_the_comments_of_a_project_to_where_its_record_has_them
    projects("src/till.cpp:1 -> include/till.H:1\n") do |project, folder|
      trial = Moves::Trial.new(project, conveyance: Moves::Conveyance.new, folder: File.join(folder, "project"))

      assert_empty trial.findings.map(&:to_s)
      assert_equal 1, trial.moved
    end
  end

  def test_every_project_has_a_record_and_a_pin
    pinned = File.read(File.expand_path("../../../mise.moves.toml", __dir__))

    Moves::CProjects::NAMES.each do |name|
      assert_match(/^"http:#{name}" = \{ .*checksum = "sha256:\h{64}"/, pinned)
      assert_match(/\A(?:[^:\n]+:\d+ -> [^:\n]+:\d+\n)+\z/, File.read(File.join(Moves::CProjects::RECORDS, "#{name}.txt")))
    end
  end
end
