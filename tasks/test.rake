# frozen_string_literal: true

require_relative "test_area"

areas = TestArea.all

namespace :test do
  what = {
    "lib" => "what no other task here runs, such as the core, Ruby, and the documentation",
    "javascript" => "lib/conveyance/javascript/",
    "doxygen" => "lib/conveyance/doxygen/",
    "tasks" => "the Rake tasks",
  }
  areas.each do |area|
    desc "Run the tests of #{what.fetch(area.name)}"
    task(area.name) { area.run }
  end
end

chosen, left = TestArea.without(ENV.fetch("LEAVE_OUT", "").split, areas)

desc "Run every test, or with LEAVE_OUT=doxygen, those that need no Doxygen"
task(test: chosen.map { |area| "test:#{area.name}" }) { puts left }
