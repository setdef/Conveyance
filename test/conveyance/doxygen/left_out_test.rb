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

  VENDOR = %w[vendor/deep/crc.c vendor/zip.c vendor/zip.h].freeze

  def test_what_exclude_lists_is_left_out
    ["vendor", "vendor/", "./vendor", "src/../vendor", '"vendor"', "vendor,nothing", "\\\n  vendor # ours", "@OTHER@ vendor $(MORE)"].each do |value|
      assert_equal VENDOR, left("EXCLUDE = #{value}"), value
    end
    assert_equal %w[main.c src/till.c], left("EXCLUDE = src/till.c\nEXCLUDE += main.c")
    assert_equal SHOP.sort, left("EXCLUDE = .")
    assert_equal VENDOR, left("EXCLUDE = #{File.join(@root, 'vendor')}")
  end

  def test_a_name_in_exclude_is_no_pattern_and_has_its_capitals
    assert_empty left("EXCLUDE = vend* Vendor gone ../vendor")
  end

  # Doxygen takes only the files from it that FILE_PATTERNS and RECURSIVE would let it read
  # there, and reads one of the others when INPUT lists it.
  def test_exclude_covers_what_is_in_a_folder_whatever_the_other_settings_say
    assert_equal VENDOR, left("FILE_PATTERNS = *.h\nEXCLUDE = vendor")
    assert_equal VENDOR, left("INPUT = vendor/zip.c\nFILE_PATTERNS = *.h\nEXCLUDE = vendor")
    assert_equal VENDOR, left("INPUT = vendor\nEXCLUDE_PATTERNS = vendor")
  end

  def test_only_what_is_excluded_is_left_out
    ["INPUT = src", "INPUT = src/till.h main.c", "RECURSIVE = YES\nFILE_PATTERNS = *.h", "INPUT = src\nRECURSIVE = YES\nFILE_PATTERNS = till.c"].each do |settings|
      assert_empty left(settings), settings
      assert_equal VENDOR, left("#{settings}\nEXCLUDE = vendor"), settings
    end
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
    }.each { |pattern, files| assert_equal files, left("EXCLUDE_PATTERNS = #{pattern}"), pattern }
  end

  def test_a_pattern_with_the_path_of_the_project_counts
    assert_equal VENDOR, left("EXCLUDE_PATTERNS = #{@root}/vendor/* */shop/vendor/*")
  end

  # The project is in a folder called test, as it can be on one computer alone.
  def test_a_pattern_that_fits_where_the_project_is_counts_from_its_root_on
    keep("src/test/pay.c")

    assert_equal %w[src/test/pay.c], left("EXCLUDE_PATTERNS = */test/*")
  end

  # Doxygen goes by capitals on Linux, and doesn't on macOS and Windows.
  def test_capitals_count_unless_the_doxyfile_says_that_they_never_do
    assert_equal VENDOR, left("CASE_SENSE_NAMES = NO\nEXCLUDE_PATTERNS = */Vendor/*")
    assert_empty left("CASE_SENSE_NAMES = YES\nEXCLUDE_PATTERNS = */Vendor/*")
    assert_equal %w[src/till.h vendor/zip.h], left("CASE_SENSE_NAMES = NO\nEXCLUDE_PATTERNS = *.[H]")
  end

  # A line from elsewhere can't change what a line below it gives anew.
  def test_a_setting_counts_below_what_is_from_elsewhere
    assert_equal VENDOR, left("@INCLUDE = more.cfg\nEXCLUDE = vendor")
    assert_equal VENDOR, left("EXCLUDE = vendor\n@INCLUDE_PATH = more")
    ["@INCLUDE = more.cfg\nEXCLUDE += vendor", "EXCLUDE = vendor\n@INCLUDE = more.cfg", "EXCLUDE = vendor\n  @MORE@", "EXCLUDE = vendor\n$(MORE)"].each { |settings| assert_empty left(settings), settings }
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

    assert_empty left("EXCLUDE = vendor", in_file: "docs/Doxyfile")
    # Only one of the two has what INPUT lists.
    assert_equal %w[docs/vendor/zip.c], left("INPUT = ../src\nEXCLUDE = vendor", in_file: "docs/Doxyfile")
    assert_equal VENDOR, left("INPUT = src\nEXCLUDE = vendor", in_file: "docs/Doxyfile")
    assert_equal ["docs/vendor/zip.c", *VENDOR], left("EXCLUDE_PATTERNS = */vendor/*", in_file: "docs/Doxyfile")
  end

  def link(to, from) = File.symlink(to, File.join(@root, from))

  def test_exclude_leaves_out_nothing_through_a_link
    link("vendor", "zip")
    link("vendor/zip.c", "zip.c")

    assert_empty left("EXCLUDE = zip\nEXCLUDE_SYMLINKS = YES")
    assert_equal VENDOR + %w[zip.c], left("EXCLUDE = vendor zip.c")
  end

  def test_what_cannot_be_read_stops_nothing_when_it_is_left_out
    link(@folder, "vendor/outside")
    link("gone", "vendor/gone.c")
    keep("vendor/latin.c", "src/more/latin.c", text: "/** Caf\xE9 */\n")

    assert_empty left("EXCLUDE = vendor src/more") - [*VENDOR, "vendor/latin.c", "src/more/latin.c"]
    assert_equal (SHOP + %w[Doxyfile]).sort - %w[vendor/deep/crc.c vendor/zip.c], LAYOUT.read(@project).sources.map(&:first).sort
    assert_equal %w[src/more/latin.c vendor/latin.c], documented.sort
  end

  def test_what_leave_lists_is_nothing_that_the_doxyfile_leaves_out
    keep("vendor/zip.c", "src/till.c", text: "/** Pays. */\n")

    assert_equal VENDOR, left("EXCLUDE = vendor", leave: %w[vendor])
    assert_empty documented
  end

  def test_the_doxyfile_is_read_wherever_it_is
    assert_equal SHOP.sort, left("RECURSIVE = YES\nPREDEFINED = A\nEXCLUDE = ../", in_file: "docs/Doxyfile")
    assert_includes LAYOUT.read(@project).sources.map(&:first), "docs/Doxyfile"
  end

  def test_knows_which_of_them_have_a_doc_comment
    { "/** Zips. */" => true, "int a; ///< Counts.\r\n" => true, "/*! \\file */" => true, "/*** Zips. */" => false, "/* Zips. */" => false, 'char *a = "/** a */";' => false }.each do |text, has|
      keep("vendor/zip.c", text:)
      left("EXCLUDE = vendor")

      assert_equal has ? %w[vendor/zip.c] : [], documented, text
    end
    left("EXCLUDE = vendor\nJAVADOC_BANNER = YES")
    keep("vendor/zip.c", text: "/*** Zips. */")

    assert_equal %w[vendor/zip.c], documented
    File.delete(File.join(@root, "vendor/zip.c"))

    assert_empty documented
  end
end
