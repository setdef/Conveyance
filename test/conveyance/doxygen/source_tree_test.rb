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

  def files(*left) = LAYOUT.read(Conveyance::Project.new(@root, leave: left)).sources.map(&:first).sort

  def test_reads_source_files_headers_and_settings_for_doxygen_wherever_they_are
    code = %w[a.c a.h docs/Doxyfile lib/b.cc lib/b.hh lib/c.cpp lib/c.hpp lib/d.cxx lib/d.hxx lib/e.c++ lib/e.h++ lib/F.C lib/F.H]
    keep(*code, "README.md", "a.py", "a.cs", "till.inl", "config.h.in", "a.c.txt", ".cache/a.c")

    assert_equal code.sort, files
  end

  def test_passes_over_what_a_build_wrote_and_another_repository
    keep("a.c", "build/a.c", "build/CMakeCache.txt", "out/debug/a.c", "out/debug/build.ninja", "obj/a.c", "obj/meson-private/x", "deps/till/a.c", "deps/till/a.h", "deps/till/.git")

    assert_equal %w[a.c], files
  end

  def test_passes_over_what_a_package_manager_installed
    keep("a.c", "node_modules/till/a.c", "node_modules/till/a.h", "vcpkg_installed/x64-linux/include/a.h", "vcpkg_installed/x64-linux/src/a.c", "vendor/bundle/ruby/4.1.0/gems/till-1.0.0/ext/a.c", "vendor/bundle/ruby/4.1.0/gems/till-1.0.0/ext/a.h")

    assert_equal %w[a.c], files
  end

  # vcpkg looks for .vcpkg-root to find its own folder, which has installed/ in it.
  def test_passes_over_a_folder_of_vcpkg_under_any_name
    keep("a.c", "tools/vcpkg/.vcpkg-root", "tools/vcpkg/installed/x64-linux/include/a.h", "tools/vcpkg/buildtrees/till/src/a.c")

    assert_equal %w[a.c], files
  end

  # Each of Conveyance's archives has a fledge.cfg at the top of the app.
  def test_passes_over_an_unpacked_app_of_conveyance_under_any_name
    keep("a.c", "Conveyance-x86_64-linux/fledge.cfg", "Conveyance-x86_64-linux/include/ruby-4.1.0/ruby.h", "tools/cv/fledge.cfg", "tools/cv/ruby/include/a.c")

    assert_equal %w[a.c], files
  end

  def test_still_reads_folders_that_only_look_like_those
    read = %w[bundle/a.c lib/vendor/bundled/a.c node_module/a.c old_vendor/bundle/a.c vcpkg/a.c vendor/a.c]
    keep(*read, "deep/er/vendor/bundle/a.c")

    assert_equal read, files
  end

  def test_still_reads_the_headers_that_are_left_alone
    keep("a.c", "vendor/a.c", "vendor/a.h", "vendor/deep/b.hpp", "one.h", "one.c")
    keep("vendor/odd.h", text: "\xFF")
    FileUtils.mkdir_p(File.join(@root, "vendor/folder.h"))

    assert_equal %w[a.c one.c one.h vendor/a.h vendor/deep/b.hpp], files("vendor", "one.h")
    assert_equal %w[a.c vendor/a.c vendor/a.h vendor/deep/b.hpp vendor/odd.h], [*files("one.c", "vendor/odd.h", "one.h"), "vendor/odd.h"].sort - %w[one.h]
  end

  def test_reads_nothing_from_a_left_header_with_an_open_brace
    keep("vendor/open.h", text: "BLOCK {\n/** Logs. */\nvoid log(void);\n")

    assert_equal "", LAYOUT.read(Conveyance::Project.new(@root, leave: ["vendor"])).sources["vendor/open.h"]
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
