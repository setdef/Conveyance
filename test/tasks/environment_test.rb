# frozen_string_literal: true

require_relative "../test_helper"
require "tmpdir"
require_relative "../../tasks/environment"

class EnvironmentTest < Minitest::Test
  # As ENV is on Windows, where a shell can spell a name in capitals: a lookup
  # finds it in any case, and the Hash of it has it as the shell spelled it.
  class OfWindows
    def initialize(variables) = @variables = variables

    def slice(*names) = names.to_h { |name| [name, @variables.find { |key, _| key.casecmp?(name) }&.last] }.compact

    def to_h = @variables
  end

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

  def test_adds_a_folder_to_path_and_what_the_programs_of_windows_cant_do_without
    inherited = OfWindows.new("SYSTEMROOT" => "C:/Windows", "SECRET" => "1")
    added = Environment.adding("node", { "PATH" => "app" }, inherited:)

    assert_equal({ "PATH" => ["app", "node"].join(File::PATH_SEPARATOR), "SystemRoot" => "C:/Windows" }, added)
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
