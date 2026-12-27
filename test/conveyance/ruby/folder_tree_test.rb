# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby/tools"

class FolderTreeTest < Minitest::Test
  TREE = Conveyance::Ruby::FolderTree.new(%w[lib/a.rb lib/sub/deep/b.rb lib/sub/c.rb])

  def test_has_every_file_and_folder_once
    assert_equal %w[lib/ lib/a.rb lib/sub/ lib/sub/c.rb lib/sub/deep/ lib/sub/deep/b.rb], TREE.paths.sort
  end

  def test_has_what_is_right_inside_a_folder
    assert_equal ["lib/"], TREE.inside("")
    assert_equal ["lib/a.rb", "lib/sub/"], TREE.inside("lib/").sort
    assert_equal ["lib/sub/deep/b.rb"], TREE.inside("lib/sub/deep/")
    assert_empty TREE.inside("sig/")
  end
end
