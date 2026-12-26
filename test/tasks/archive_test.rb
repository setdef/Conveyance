# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/archive"

class ArchiveTest < Minitest::Test
  LINUX = "tmp/dist/Conveyance-x86_64-linux.tar.gz"
  WINDOWS = "tmp/dist/Conveyance-x64-mingw-ucrt.zip"

  def test_an_archive_for_linux_has_its_ruby_and_program_in_a_folder_of_its_name
    archive = Archive.at(LINUX)

    assert_equal "x86_64-linux", archive.platform
    assert_equal ["tar", "-xf", LINUX, "-C", "out"], archive.unpack("out")
    assert_equal "out/Conveyance-x86_64-linux/bin/ruby", archive.ruby("out")
    assert_equal "out/Conveyance-x86_64-linux/conveyance", archive.program("out")
  end

  def test_an_archive_for_windows_has_windows_programs
    archive = Archive.at(WINDOWS)

    assert_equal "x64-mingw-ucrt", archive.platform
    assert_equal "out/Conveyance-x64-mingw-ucrt/ruby/bin/ruby.exe", archive.ruby("out")
    assert_equal "out/Conveyance-x64-mingw-ucrt/conveyance.exe", archive.program("out")
  end

  # Git for Windows puts its own tar first on the PATH of its shell, and that
  # one can't read a zip file.
  def test_an_archive_for_windows_is_unpacked_with_windows_own_tar
    command = Archive::Windows.new(WINDOWS, system_root: "C:/Windows").unpack("out")

    assert_equal ["C:/Windows/System32/tar.exe", "-xf", WINDOWS, "-C", "out"], command
  end

  def test_ctrl_c_ends_a_linux_app_by_the_signal
    archive = Archive.at(LINUX)

    assert_equal "SIGINT", archive.interrupted
    assert_instance_of CtrlC, archive.ctrl_c("out")
  end

  def test_ctrl_c_makes_a_windows_app_exit_with_130_and_is_pressed_from_a_process_of_its_own
    archive = Archive.at(WINDOWS)
    program = File.expand_path("../../tasks/press_ctrl_c.rb", __dir__)

    assert_equal 130, archive.interrupted
    assert_equal [RbConfig.ruby, program, "out/Conveyance-x64-mingw-ucrt/conveyance.exe"], archive.ctrl_c("out").command
  end
end
