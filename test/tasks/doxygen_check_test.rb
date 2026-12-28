# frozen_string_literal: true

require_relative "../test_helper"
require "conveyance/doxygen"
require_relative "../../tasks/doxygen_check"
require_relative "../../tasks/moves/c_projects"
require_relative "../../tasks/moves/conveyance"
require_relative "../../tasks/moves/trial"

# This needs the Doxygen on PATH, so it is one of the tests of Doxygen.
class DoxygenCheckTest < Minitest::Test
  def test_passes_an_app_that_moves_the_comments
    app = AppCheck::Run.new([RbConfig.ruby, "-I", File.expand_path("../../lib", __dir__), File.expand_path("../../exe/conveyance", __dir__)])

    assert DoxygenCheck.new(app:).call
  end
end

# The check of real C and C++ projects, with a project made up for it.
class MovesDoxygenTest < Minitest::Test
  RECORD = "src/drawer.cpp:4 -> include/drawer.hpp:4\nsrc/till.c:3 -> include/till.h:1\n"

  def test_moves_the_comments_of_a_project_to_where_its_record_has_them
    Dir.mktmpdir do |folder|
      home = File.join(folder, "1.2.0")
      DoxygenCheck::PROJECT.each do |path, (before, _after)|
        FileUtils.mkdir_p(File.dirname(File.join(home, path)))
        File.binwrite(File.join(home, path), before)
      end
      File.write(File.join(folder, "till.txt"), RECORD)
      project = Moves::CProjects.new({ "till" => home }, records: folder, found: File.join(folder, "found")).projects.first
      trial = Moves::Trial.new(project, conveyance: Moves::Conveyance.new, folder: File.join(folder, "project"))

      assert_empty trial.findings.map(&:to_s)
      assert_equal 2, trial.moved
    end
  end
end
