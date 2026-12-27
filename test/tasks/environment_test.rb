# frozen_string_literal: true

require_relative "../test_helper"
require "tmpdir"
require_relative "../../tasks/environment"

class EnvironmentTest < Minitest::Test
  def test_has_nothing_of_the_computers_but_the_folders_given
    cleared = Environment.cleared(home: "/home/a", path: ["/opt/a", "/opt/b"], inherited: { "PATH" => "/usr/bin", "SECRET" => "1" })

    assert_equal({ "PATH" => "/opt/a:/opt/b", "HOME" => "/home/a", "USERPROFILE" => "/home/a" }, cleared)
  end

  def test_keeps_what_the_programs_of_windows_cant_do_without
    inherited = { "SystemRoot" => "C:/Windows", "ComSpec" => "cmd.exe", "PATH" => "C:/tools" }
    cleared = Environment.cleared(home: "h", path: ["C:/node"], inherited:)

    assert_equal "C:/node;C:/Windows/System32", cleared["PATH"]
    assert_equal %w[C:/Windows cmd.exe], cleared.values_at("SystemRoot", "ComSpec")
  end

  def test_finds_the_file_that_a_shell_would_run
    Dir.mktmpdir do |folder|
      File.write(File.join(folder, "gem.cmd"), "")
      path = ["nowhere", folder].join(File::PATH_SEPARATOR)

      assert_equal File.join(folder, "gem.cmd"), Environment.program("gem", path:)
      assert_raises(KeyError) { Environment.program("gem", path:, extensions: [".exe"]) }
    end
  end
end
