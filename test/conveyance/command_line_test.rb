# frozen_string_literal: true

require_relative "../test_helper"
require "stringio"
require "tmpdir"
require "fileutils"

module Conveyance
  class CommandLineTest < Minitest::Test
    HINT = "conveyance: run conveyance --help for the flags\n"

    # A mover that records what it was called with, and answers a status.
    class Recorder
      attr_reader :calls

      def initialize(status = 0, &block)
        @status = status
        @block = block
        @calls = []
      end

      def call(project, options)
        @calls << [project, options]
        @block&.call
        @status
      end
    end

    def setup
      @base = Dir.mktmpdir
      @repository = File.join(@base, "shop")
      FileUtils.mkdir_p([File.join(@repository, ".git"), File.join(@repository, "lib", "shop"), File.join(@repository, "sig")])
      @out = StringIO.new
      @err = StringIO.new
    end

    def teardown
      FileUtils.remove_entry(@base)
    end

    def test_help_prints_the_long_page_on_standard_output_and_exits_0
      assert_equal 0, run_command_line(%w[--help])
      assert_includes @out.string, "Exit status:"
      assert_equal "", @err.string
    end

    def test_dash_h_prints_the_short_page_and_exits_0
      assert_equal 0, run_command_line(%w[-h])
      refute_includes @out.string, "Exit status:"
      assert_equal "", @err.string
    end

    def test_dash_capital_v_prints_the_bare_version
      assert_equal 0, run_command_line(%w[-V])
      assert_equal "#{VERSION}\n", @out.string
    end

    def test_version_prints_the_name_and_the_version
      assert_equal 0, run_command_line(%w[--version])
      assert_equal "conveyance #{VERSION}\n", @out.string
    end

    def test_help_and_version_look_for_no_project
      mover = Recorder.new

      run_command_line(%w[--help], mover:, directory: @base)

      assert_empty mover.calls
    end

    def test_an_unknown_flag_is_a_mistake_that_exits_2_and_points_to_help
      mover = Recorder.new

      assert_equal 2, run_command_line(%w[--chek], mover:)
      assert_equal "Invalid flag `--chek`: no such flag\n#{HINT}", @err.string
      assert_equal "", @out.string
      assert_empty mover.calls
    end

    def test_a_stray_word_is_a_mistake_that_exits_2
      assert_equal 2, run_command_line(%w[lib/foo.rb])
      assert_equal "unexpected word: lib/foo.rb\n#{HINT}", @err.string
    end

    def test_hands_the_options_and_the_project_to_the_mover
      mover = Recorder.new(1)

      assert_equal 1, run_command_line(%w[--check -q], mover:, directory: File.join(@repository, "lib", "shop"))
      assert_equal [[Project.new(@repository), Options.new(check: true, quiet: true, project: nil)]], mover.calls
    end

    def test_starts_the_search_at_the_folder_project_names
      mover = Recorder.new

      run_command_line(%w[-C shop/lib/shop], mover:, directory: @base)

      assert_equal [Project.new(@repository)], mover.calls.map(&:first)
      assert_equal "shop/lib/shop", mover.calls.first.last.project
    end

    def test_an_absolute_project_folder_ignores_the_current_folder
      mover = Recorder.new

      run_command_line(["-C", @repository], mover:, directory: File.join(@base, "elsewhere"))

      assert_equal [Project.new(@repository)], mover.calls.map(&:first)
    end

    def test_says_where_it_looked_when_no_project_is_found_and_exits_2
      mover = Recorder.new
      FileUtils.rm_rf(File.join(@repository, "sig"))
      folder = File.join(@repository, "lib", "shop")

      assert_equal 2, run_command_line([], mover:, directory: folder)
      assert_equal "conveyance: no folder from #{folder} up to #{@repository} holds both lib/ and sig/\n", @err.string
      assert_empty mover.calls
    end

    def test_a_folder_project_names_that_is_missing_exits_2
      assert_equal 2, run_command_line(%w[-C missing], directory: @base)
      assert_equal "conveyance: #{File.join(@base, 'missing')} is not a folder\n", @err.string
    end

    def test_ctrl_c_exits_130
      mover = Recorder.new { raise Interrupt }

      assert_equal 130, run_command_line([], mover:)
    end

    def test_a_run_with_the_unbuilt_mover_says_moving_is_not_built_yet_and_exits_2
      assert_equal 2, CommandLine.new([], out: @out, err: @err, directory: @repository).run
      assert_equal "conveyance: moving doc comments is not built yet\n", @err.string
    end

    def test_the_default_start_folder_is_the_current_folder
      Dir.chdir(@repository) do
        assert_equal 2, CommandLine.new(["--check"], out: @out, err: @err).run
      end
      assert_equal "conveyance: moving doc comments is not built yet\n", @err.string
    end

    private

    def run_command_line(argv, mover: Recorder.new, directory: @repository)
      CommandLine.new(argv, out: @out, err: @err, directory:, mover:).run
    end
  end
end
