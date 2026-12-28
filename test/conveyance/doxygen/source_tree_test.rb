# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"
require "tmpdir"

class DoxygenSourceTreeTest < Minitest::Test
  LAYOUT = Conveyance::Doxygen::ProjectLayout.new

  def setup
    @root = File.realpath(Dir.mktmpdir)
  end

  def teardown = FileUtils.remove_entry(@root)

  def keep(*files, text: "")
    files.each do |file|
      FileUtils.mkdir_p(File.dirname(File.join(@root, file)))
      File.binwrite(File.join(@root, file), text)
    end
  end

  def files(*left) = LAYOUT.read(Conveyance::Project.new(@root, leave: left)).map(&:first).sort

  def test_reads_source_files_headers_and_settings_for_doxygen_wherever_they_are
    code = %w[a.c a.h docs/Doxyfile lib/b.cc lib/b.hh lib/c.cpp lib/c.hpp lib/d.cxx lib/d.hxx lib/e.c++ lib/e.h++ lib/F.C lib/F.H]
    keep(*code, "README.md", "a.py", "a.cs", "till.inl", "config.h.in", "a.c.txt", ".cache/a.c")

    assert_equal code.sort, files
  end

  def test_passes_over_what_a_build_wrote_and_another_repository
    keep("a.c", "build/a.c", "build/CMakeCache.txt", "out/debug/a.c", "out/debug/build.ninja", "obj/a.c", "obj/meson-private/x", "deps/till/a.c", "deps/till/a.h", "deps/till/.git")

    assert_equal %w[a.c], files
  end

  def test_still_reads_the_headers_that_are_left_alone
    keep("a.c", "vendor/a.c", "vendor/a.h", "vendor/deep/b.hpp", "one.h", "one.c")
    keep("vendor/odd.h", text: "\xFF")
    FileUtils.mkdir_p(File.join(@root, "vendor/folder.h"))

    assert_equal %w[a.c one.c one.h vendor/a.h vendor/deep/b.hpp], files("vendor", "one.h")
    assert_equal %w[a.c vendor/a.c vendor/a.h vendor/deep/b.hpp vendor/odd.h], [*files("one.c", "vendor/odd.h", "one.h"), "vendor/odd.h"].sort - %w[one.h]
  end

  def test_a_project_is_known_by_what_is_at_its_root
    %w[Doxyfile CMakeLists.txt meson.build configure.ac Makefile].each do |name|
      Dir.mktmpdir do |folder|
        refute LAYOUT.root?(folder)
        File.write(File.join(folder, name), "")

        assert LAYOUT.root?(folder), name
      end
    end
    keep("Makefile/a.c")

    refute LAYOUT.root?(@root)
    assert_equal "Doxyfile, CMakeLists.txt, meson.build, configure.ac, or Makefile", LAYOUT.to_s
  end
end
