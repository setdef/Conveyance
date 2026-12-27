# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"

class AncestryTest < Minitest::Test
  TOP = File.expand_path("/")

  def folders(folder, shared_drives:) = Conveyance::JavaScript::Ancestry.new(folder:, shared_drives:).folders.map(&:to_s)

  def test_has_each_folder_above_the_nearest_first
    assert_equal [File.join(TOP, "work"), TOP], folders(File.join(TOP, "work/shop"), shared_drives: false)
  end

  def test_leaves_out_the_root_of_a_shared_drive
    assert_equal [File.join(TOP, "work")], folders(File.join(TOP, "work/shop"), shared_drives: true)
    assert_empty folders(TOP, shared_drives: true)
  end

  def test_drives_are_shared_on_windows
    assert_equal [TOP, Gem.win_platform?], Conveyance::JavaScript::Ancestry.of(TOP).then { |ancestry| [ancestry.folder, ancestry.shared_drives] }
  end
end
