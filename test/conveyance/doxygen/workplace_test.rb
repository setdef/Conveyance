# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"
require "tmpdir"

class DoxygenWorkplaceTest < Minitest::Test
  # What a program that is Ruby makes of its settings, which it reads as a script.
  def work?(script)
    Dir.mktmpdir do |folder|
      File.write(File.join(folder, "settings"), script)
      [Conveyance::Doxygen::Workplace.new(folder).work?(RbConfig.ruby), Dir.children(folder).sort]
    end
  end

  def test_the_program_runs_in_the_folder_and_says_nothing
    out, err = capture_subprocess_io { assert_equal [true, %w[done settings]], work?("puts 'read'; warn 'odd'; File.write('done', '')") }

    assert_equal ["", ""], [out, err]
  end

  def test_a_program_that_fails_did_not_do_its_work
    assert_equal [false, true], [work?("exit 3").first, work?("exit 0").first]
    # On Windows, a program that KILL ends has a status of 0.
    assert_equal false, work?("Process.kill(:TERM, Process.pid)").first
  end

  def test_writes_the_settings_and_the_copies
    Dir.mktmpdir do |folder|
      Conveyance::Doxygen::Workplace.new(folder).write({ "f0.c" => "int a;\n", "f1.h" => "\u00e9\n" }, { "PREDEFINED" => "\"A=\"" })

      assert_equal({ "f0.c" => "int a;\n", "f1.h" => "\u00e9\n".b }, %w[f0.c f1.h].to_h { |name| [name, File.binread(File.join(folder, name))] })
      assert_equal <<~TEXT, File.read(File.join(folder, "settings"))
        PREDEFINED = "A="
        GENERATE_XML = YES
        EXTRACT_ALL = YES
        EXTRACT_PRIVATE = YES
        EXTRACT_STATIC = YES
        EXTRACT_LOCAL_CLASSES = YES
        EXTRACT_ANON_NSPACES = YES
        JAVADOC_AUTOBRIEF = YES
        MACRO_EXPANSION = YES
        EXPAND_ONLY_PREDEF = YES
        GENERATE_HTML = NO
        GENERATE_LATEX = NO
        XML_PROGRAMLISTING = NO
        HAVE_DOT = NO
        FULL_PATH_NAMES = NO
        INHERIT_DOCS = NO
        INPUT = f0.c f1.h
      TEXT
    end
  end

  def test_a_setting_of_the_project_never_counts_in_place_of_conveyances
    settings = Conveyance::Doxygen::Configuration.new(names: [], settings: { "HAVE_DOT" => "YES" }).to_s

    assert_equal ["HAVE_DOT = NO\n"], settings.lines.grep(/HAVE_DOT/)
  end
end
