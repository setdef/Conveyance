# frozen_string_literal: true

require_relative "../test_helper"
require "tmpdir"
require_relative "../../tasks/notices"

class NoticesTest < Minitest::Test
  Work = Data.define(:to_s, :license, :authors, :texts, :problems)
  Rust = Data.define(:version, :to_s, :notices)

  def test_lists_each_work_and_has_each_text_once
    text = notices.files.fetch("LICENSE-DEPENDENCIES.txt")

    assert_includes text, "GEMS\n\ng 1.0.0\n  License: MIT\n  Authors: Ann, Bo\n  Text: LICENSE of g 1.0.0\n"
    assert_includes text, "RUST LIBRARIES COMPILED INTO g\n\na 2.0.0\n  License: MIT\n  Text: LICENSE of g 1.0.0\n  Text: NOTICE of a 2.0.0\n"
    assert text.end_with?("TEXTS\n\n=== LICENSE of g 1.0.0\n\nMIT text\n\n=== NOTICE of a 2.0.0\n\nBy Al\n")
  end

  def test_has_rusts_own_notices_and_says_which_rust_they_are_for
    files = notices.files

    assert_equal "<html>", files.fetch("LICENSE-RUST.html")
    assert_includes files.fetch("LICENSE-DEPENDENCIES.txt"), "\n  Rust's standard library, commit abc\n"
  end

  def test_says_which_files_are_as_before
    Dir.mktmpdir do |folder|
      assert_equal %w[LICENSE-DEPENDENCIES.txt LICENSE-RUST.html], notices.stale(folder)

      notices.write(folder)

      assert_empty notices.stale(folder)
      File.write(File.join(folder, "LICENSE-RUST.html"), "<old>")

      assert_equal ["LICENSE-RUST.html"], notices.stale(folder)
    end
  end

  def test_has_the_problems_of_gems_and_of_libraries
    assert_equal ["g is wrong", "a is wrong"], notices.problems
  end

  private def notices
    gem = Work.new("g 1.0.0", "MIT", %w[Ann Bo], { "LICENSE" => "MIT text\n" }, ["g is wrong"])
    library = Work.new("a 2.0.0", "MIT", [], { "LICENSE" => "MIT text\n", "NOTICE" => "By Al" }, ["a is wrong"])
    Notices.new(gems: [gem], libraries: { "g" => [library] }, rust: Rust.new("1.2.3", "Rust's standard library, commit abc", "<html>"))
  end
end
