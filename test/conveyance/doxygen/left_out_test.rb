# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"
require "tmpdir"

# Which files a project's Doxyfile leaves out. The rules for paths and patterns are what
# Doxygen 1.9.1, 1.9.4, 1.9.8, 1.12.0, 1.13.2, 1.14.0, and 1.18.0 did with such settings.
class DoxygenLeftOutTest < Minitest::Test
  LAYOUT = Conveyance::Doxygen::ProjectLayout.new

  SHOP = %w[main.c src/till.c src/till.h src/deep/drawer.c vendor/zip.c vendor/zip.h vendor/deep/crc.c].freeze

  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @root = File.join(@folder, "test/shop")
    keep(*SHOP)
  end

  def teardown = FileUtils.remove_entry(@folder)

  def keep(*files, text: "")
    files.each do |file|
      FileUtils.mkdir_p(File.dirname(File.join(@root, file)))
      File.binwrite(File.join(@root, file), text)
    end
  end

  def left(settings, in_file: "Doxyfile", leave: [])
    keep(in_file, text: "#{settings}\n")
    @project = LAYOUT.narrow(Conveyance::Project.new(@root, leave:))
    files = Dir.glob("**/*", base: @root).select { |file| File.file?(File.join(@root, file)) && file.match?(Conveyance::Doxygen::SourcePath::CODE) }
    files.sort.select { |file| @project.left.include?(file) }
  end

  def documented = @project.left.left_out.first.omission(Conveyance::WholeProject.new).files

  # Every source file but those that +read+ has.
  def sources_but(*read) = SHOP.grep(/c\z/).sort - read

  VENDOR = %w[vendor/deep/crc.c vendor/zip.c vendor/zip.h].freeze

  def test_what_exclude_lists_is_left_out
    ["vendor", "vendor/", "./vendor", "src/../vendor", '"vendor"', "vendor,nothing", "\\\n  vendor # ours", "@OTHER@ vendor $(MORE)"].each do |value|
      assert_equal VENDOR, left("RECURSIVE = YES\nEXCLUDE = #{value}"), value
    end
    assert_equal %w[main.c src/till.c], left("RECURSIVE = YES\nEXCLUDE = src/till.c\nEXCLUDE += main.c")
    assert_equal SHOP.sort, left("RECURSIVE = YES\nEXCLUDE = .")
    assert_equal VENDOR, left("RECURSIVE = YES\nEXCLUDE = #{File.join(@root, 'vendor')}")
  end

  def test_a_name_in_exclude_is_no_pattern_and_has_its_capitals
    assert_empty left("RECURSIVE = YES\nEXCLUDE = vend* Vendor gone ../vendor")
  end

  # Doxygen's own list has only the files that FILE_PATTERNS and RECURSIVE would let it read
  # there. It reads none of the others either.
  def test_exclude_covers_what_is_in_a_folder_whatever_the_other_settings_say
    assert_equal VENDOR, left("FILE_PATTERNS = *.h\nEXCLUDE = vendor")
  end

  def test_what_doxygen_reads_is_never_left_out
    assert_equal sources_but("vendor/deep/crc.c", "main.c") + %w[vendor/zip.h], left("INPUT = . vendor vendor/deep\nEXCLUDE = vendor")
    assert_equal sources_but("vendor/zip.c") + %w[vendor/zip.h], left("INPUT = vendor/zip.c\nFILE_PATTERNS = *.h\nEXCLUDE = vendor")
    assert_equal sources_but("vendor/zip.c") + %w[vendor/zip.h], left("INPUT = vendor/zip.c\nEXCLUDE_PATTERNS = */vendor/*")
    assert_equal sources_but(*VENDOR), left("INPUT = vendor\nRECURSIVE = YES\nEXCLUDE_PATTERNS = vendor")
  end

  def test_patterns_fit_a_name_or_the_whole_path
    {
      "vendor" => VENDOR,
      "*/vendor/*" => VENDOR,
      "*/vendor" => VENDOR,
      '"*/vendor/*"' => VENDOR,
      "*vendor*" => VENDOR,
      "**/vendor/**" => VENDOR,
      "zip.c" => %w[vendor/zip.c],
      "*.c=cat" => SHOP.sort.grep(/c\z/),
      "*/src/*.[ch]" => %w[src/deep/drawer.c src/till.c src/till.h],
      "?ip.*" => %w[vendor/zip.c vendor/zip.h],
      "*[^p].c" => %w[main.c src/deep/drawer.c src/till.c vendor/deep/crc.c],
      "vendor/*" => [],
      "./vendor/*" => [],
      "vendor/" => [],
      ".*" => [],
      "*\\vendor\\*" => [],
      "*[" => [],
      "*.{c,h}" => [],
      "*[!p].c" => [],
      "*/Vendor/*" => [],
    }.each { |pattern, files| assert_equal files, left("RECURSIVE = YES\nEXCLUDE_PATTERNS = #{pattern}"), pattern }
  end

  def test_a_pattern_with_the_path_of_the_project_counts
    assert_equal VENDOR, left("RECURSIVE = YES\nEXCLUDE_PATTERNS = #{@root}/vendor/* */shop/vendor/*")
  end

  # The project is in a folder called test, as it can be on one computer alone.
  def test_a_pattern_that_fits_where_the_project_is_counts_from_its_root_on
    keep("src/test/pay.c")

    assert_equal %w[src/test/pay.c], left("RECURSIVE = YES\nEXCLUDE_PATTERNS = */test/*")
  end

  # Doxygen goes by capitals on Linux, and doesn't on macOS and Windows.
  def test_capitals_count_unless_the_doxyfile_says_that_they_never_do
    assert_equal VENDOR, left("RECURSIVE = YES\nCASE_SENSE_NAMES = NO\nEXCLUDE_PATTERNS = */Vendor/*")
    assert_empty left("RECURSIVE = YES\nCASE_SENSE_NAMES = YES\nEXCLUDE_PATTERNS = */Vendor/*")
    assert_empty left("RECURSIVE = YES\nFILE_PATTERNS = *.[CH]")
  end

  def test_what_input_does_not_reach_is_left_out
    assert_equal sources_but("src/till.c"), left("INPUT = src")
    assert_equal sources_but("src/till.c", "src/deep/drawer.c"), left("INPUT = src/ gone\nRECURSIVE = 1")
    assert_equal %w[main.c], left("INPUT = . src\nRECURSIVE = YES\nFILE_PATTERNS = till.c drawer.c zip.c crc.c")
    assert_equal VENDOR.grep(/c\z/), left("INPUT = main.c src\nRECURSIVE = YES\nFILE_PATTERNS =")
    assert_empty left("INPUT = ../..\nRECURSIVE = YES")
  end

  def test_a_header_is_left_out_only_where_the_doxyfile_excludes_it
    keep("include/till.h")

    assert_equal %w[main.c src/deep/drawer.c vendor/deep/crc.c vendor/zip.c], left("INPUT = src")
    assert_empty left("RECURSIVE = YES\nFILE_PATTERNS = *.c")
    assert_equal %w[include/till.h main.c src/deep/drawer.c vendor/deep/crc.c vendor/zip.c], left("INPUT = src\nEXCLUDE = include")
    assert_equal %w[include/till.h main.c src/deep/drawer.c vendor/deep/crc.c vendor/zip.c], left("INPUT = src\nEXCLUDE_PATTERNS = */include/*")
  end

  def test_input_counts_only_when_it_reaches_source_files
    assert_empty left("INPUT = src\nFILE_PATTERNS = *.h")
    assert_empty left("INPUT = gone ../other")
    assert_equal VENDOR, left("INPUT = src\nFILE_PATTERNS = *.h\nEXCLUDE = vendor")
    # The source files that it reaches are left out themselves.
    assert_equal VENDOR, left("INPUT = src/till.h vendor\nRECURSIVE = YES\nEXCLUDE = vendor")
  end

  def test_input_counts_only_when_all_of_it_is_known
    [
      "INPUT = src @MORE@",
      "INPUT = src $(MORE)",
      "INPUT = src ${MORE}",
      "INPUT = src lib\\till",
      "INPUT = src /not/there",
      "INPUT = src D:/shop",
      "INPUT = src\nRECURSIVE = @DEEP@",
      "INPUT = src\nFILE_PATTERNS = *.c @MORE@",
      "INPUT = src\n@INCLUDE = more.cfg",
      "INPUT = src\n  @MORE@",
      "INPUT = src\n$(MORE)",
].each do |settings|
      assert_empty left(settings), settings
    end
  end

  # A line from elsewhere can't change what a line below it gives anew.
  def test_a_setting_counts_below_what_is_from_elsewhere
    known = "INPUT = src\nRECURSIVE = NO\nFILE_PATTERNS =\n"

    assert_equal sources_but("src/till.c"), left("@INCLUDE_PATH = more\n@INCLUDE = more.cfg\n#{known}")
    assert_equal VENDOR, left("@INCLUDE = more.cfg\nEXCLUDE = vendor")
    assert_empty left("@INCLUDE = more.cfg\nEXCLUDE += vendor")
  end

  def test_settings_that_say_nothing_about_files_leave_nothing_out
    ["", "PREDEFINED = A", "INPUT =\nFILE_PATTERNS = *.c *.h\nRECURSIVE = NO\nEXCLUDE =\nEXCLUDE_PATTERNS =\nEXCLUDE_SYMLINKS = YES"].each { |settings| assert_empty left(settings), settings }
    File.delete(File.join(@root, "Doxyfile"))
    project = Conveyance::Project.new(@root, leave: [])

    assert_empty LAYOUT.narrow(project).left.left_out
  end

  def test_paths_start_where_doxygen_runs
    assert_equal VENDOR, left("INPUT = ..\nRECURSIVE = YES\nEXCLUDE = ../vendor", in_file: "docs/Doxyfile")
    File.delete(File.join(@root, "docs/Doxyfile"))

    assert_equal VENDOR, left("INPUT = main.c src\nRECURSIVE = YES\nEXCLUDE = vendor", in_file: "etc/doxygen/Doxyfile")
  end

  def test_what_both_folders_have_is_left_out_only_where_both_leave_it_out
    keep("docs/vendor/zip.c")

    assert_equal %w[], left("RECURSIVE = YES\nEXCLUDE = vendor", in_file: "docs/Doxyfile")
    assert_equal ["docs/vendor/zip.c", *VENDOR], left("RECURSIVE = YES\nEXCLUDE_PATTERNS = */vendor/*", in_file: "docs/Doxyfile")
  end

  def link(to, from) = File.symlink(to, File.join(@root, from))

  # From 1.9.8 on, Doxygen reads what a link leads to under the name that it has there.
  def test_what_a_link_leads_to_is_read_where_it_is
    link("../vendor", "src/zip")

    assert_equal %w[main.c], left("INPUT = src\nRECURSIVE = YES")
    assert_equal %w[main.c src/deep/drawer.c vendor/deep/crc.c], left("INPUT = src src/zip")
    assert_equal %w[main.c src/deep/drawer.c src/till.c vendor/zip.c], left("INPUT = src/zip/deep")
  end

  def test_exclude_leaves_out_nothing_through_a_link
    link("vendor", "zip")
    link("vendor/zip.c", "zip.c")

    assert_empty left("RECURSIVE = YES\nEXCLUDE = zip\nEXCLUDE_SYMLINKS = YES")
    assert_equal VENDOR + %w[zip.c], left("RECURSIVE = YES\nEXCLUDE = vendor zip.c")
  end

  def test_links_can_go_round
    link("..", "src/up")

    assert_empty left("INPUT = src\nRECURSIVE = YES")
  end

  def test_what_cannot_be_read_stops_nothing_when_it_is_left_out
    link(@folder, "vendor/outside")
    link("gone", "vendor/gone.c")
    keep("vendor/latin.c", "src/more/latin.c", text: "/** Caf\xE9 */\n")

    assert_empty left("EXCLUDE = vendor src/more") - [*VENDOR, "vendor/latin.c", "src/more/latin.c"]
    assert_equal (SHOP + %w[Doxyfile]).sort - %w[vendor/deep/crc.c vendor/zip.c], LAYOUT.read(@project).map(&:first).sort
    assert_equal %w[src/more/latin.c vendor/latin.c], documented.sort
  end

  def test_what_leave_lists_is_nothing_that_the_doxyfile_leaves_out
    keep("vendor/zip.c", "src/till.c", text: "/** Pays. */\n")

    assert_equal VENDOR, left("RECURSIVE = YES\nEXCLUDE = vendor", leave: %w[vendor])
    assert_empty documented
  end

  def test_the_doxyfile_is_read_wherever_it_is
    assert_equal SHOP.sort, left("RECURSIVE = YES\nPREDEFINED = A\nEXCLUDE = ../", in_file: "docs/Doxyfile")
    assert_includes LAYOUT.read(@project).map(&:first), "docs/Doxyfile"
  end

  def test_knows_which_of_them_have_a_doc_comment
    { "/** Zips. */" => true, "int a; ///< Counts.\r\n" => true, "/*! \\file */" => true, "/*** Zips. */" => false, "/* Zips. */" => false, 'char *a = "/** a */";' => false }.each do |text, has|
      keep("vendor/zip.c", text:)
      left("RECURSIVE = YES\nEXCLUDE = vendor")

      assert_equal has ? %w[vendor/zip.c] : [], documented, text
    end
    left("RECURSIVE = YES\nEXCLUDE = vendor\nJAVADOC_BANNER = YES")
    keep("vendor/zip.c", text: "/*** Zips. */")

    assert_equal %w[vendor/zip.c], documented
    File.delete(File.join(@root, "vendor/zip.c"))

    assert_empty documented
  end
end
