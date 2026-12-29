# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby/tools"

class ProgramProofTest < Minitest::Test
  # A comment of one line, which leaves its file.
  def comment(name, file, line)
    place = Conveyance::Place.new(file:, line:)
    Conveyance::Comment.new(place:, names: [name], explained: [], notice: "", text: "", lines: [], homes: [""], removal: Conveyance::Edit.new(place:, count: 1, lines: []), revealed: "")
  end

  def test_names_each_file_that_ruby_would_read_differently_at_its_first_comment
    encoded = "# In encoding: us-ascii.\nTILL = 1\n# Lends.\nBANK = 2\n"
    sources = Conveyance::Sources.new("lib/a.rb" => encoded, "lib/b.rb" => "# Sells.\nSHOP = 1\n", "lib/c.rb" => encoded)
    comments = [comment("BANK", "lib/a.rb", 3), comment("TILL", "lib/a.rb", 1), comment("SHOP", "lib/b.rb", 1), comment("COIN", "lib/c.rb", 1)]

    assert_equal ["lib/a.rb:1: TILL", "lib/c.rb:1: COIN"], Conveyance::Ruby::ProgramProof.new(sources, comments).problems.map { |problem| problem.to_s[/.*(?= has a line)/] }
  end
end
