# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"
require "tmpdir"

class OwnersTest < Minitest::Test
  def owners(*ids) = Conveyance::JavaScript::Owners.new(ids:)

  def test_own_what_one_of_them_has_made
    Dir.mktmpdir do |folder|
      id = File.stat(folder).uid

      assert owners(id + 1, id).own?(folder)
      refute owners(id + 1).own?(folder)
    end
  end

  # A link belongs to whoever made it, also when it leads nowhere.
  def test_own_a_link_that_one_of_them_has_made
    Dir.mktmpdir do |folder|
      link = File.join(folder, "node_modules")
      File.symlink("gone", link)

      assert owners(File.stat(folder).uid).own?(link)
    end
  end

  def test_are_the_administrator_the_person_and_the_owner_of_the_project
    assert_equal [0, Process.euid, File.stat(__dir__).uid], Conveyance::JavaScript::Owners.trusted_with(__dir__).ids
  end
end
