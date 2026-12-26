# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/system_code"

class SystemCodeTest < Minitest::Test
  # A line of each kind that can have another result on another system.
  DIFFERING = [
    "trap('INT') { stop }",
    "Process.kill(:INT, pid)",
    "begin; work; rescue Interrupt; end",
    "raise SignalException, 'TERM'",
    "begin; work; rescue Errno::EPIPE; end",
    "paths.map(&:realpath)",
    "Signal.signame(2)",
    "Open3.capture3('git')",
    "`uname`",
    "`echo \#{name}`",
    "Gem.win_platform?",
    "RUBY_PLATFORM.include?('darwin')",
    "RbConfig::CONFIG['host_os']",
    "File::ALT_SEPARATOR",
    "::File::NULL",
    "File.symlink?(path)",
    "path.realpath",
    "File.identical?(a, b)",
    "File.chmod(0o755, path)",
    "File.stat(path)",
    "File.rename(draft, path)",
    "file.fsync",
    "file.flock(File::LOCK_EX)",
    "Tempfile.create('draft')",
    "Dir.glob('lib/**/*.rb')",
    "Dir['lib/*']",
    "Dir.children(root)",
    "Dir.each_child(root) { }",
    "Pathname(root).entries",
    "Find.find(root) { }",
    "File.fnmatch?(pattern, path, File::FNM_CASEFOLD)",
    "a.casecmp?(b)",
    "File.expand_path(path)",
    "path.relative_path_from(root)",
    "Dir.pwd",
    "Dir.mktmpdir { }",
    "Encoding.default_external",
    "ENV['LANG']",
    "text.force_encoding('UTF-8')",
    "name.encoding",
    "Fiddle.dlopen(name)",
  ].freeze

  def test_finds_each_construct_that_can_differ
    DIFFERING.each { |line| refute_empty SystemCode.uses("def work(path) = #{line}\n"), line }
  end

  def test_names_each_construct_once_and_says_why
    uses = SystemCode.uses("trap('INT') { }\ntrap('TERM') { }\n")

    assert_equal ["trap (signals and processes are each system's own)"], uses
    assert_match(/\ADir\.\[\] \(a folder lists/, SystemCode.uses("Dir['*']").first)
  end

  def test_finds_nothing_in_code_that_is_the_same_everywhere
    ["rows.each { |row| row }", "words.join(' ')", "entries = []", "# Signal, Dir.glob\n'Process.kill'", "names[0]", "stack.pwd"].each do |line|
      assert_empty SystemCode.uses(line), line
    end
  end

  def test_reads_a_constant_of_something_that_only_the_running_code_knows
    assert_empty SystemCode.uses("self.class::LIMIT\nshop::Invoice.new\n")
    assert_match(/\AENV /, SystemCode.uses("shop(ENV)::LIMIT.size\n").first)
  end

  def test_tells_nothing_of_a_file_that_doesnt_parse
    assert_nil SystemCode.uses("def broken(")
  end
end
