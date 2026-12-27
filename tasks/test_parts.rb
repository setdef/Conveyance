# frozen_string_literal: true

require "etc"
require "rbconfig"
require_relative "check"

# Files of tests, dealt out to processes that run at once. Most of the time goes
# to tests that wait for a program, such as Node.js or git, so more processes
# than one save most of it. Threads in one process would share its environment,
# its folder, and its standard output, which some tests change.
class TestParts
  # Each process starts Node.js with two versions of TypeScript, which takes
  # hundreds of megabytes.
  MOST = 8

  # What Minitest prints after the last test.
  PROOF = /^\d+ runs, \d+ assertions, 0 failures, 0 errors/

  # A warning of Ruby's raises, so that it fails the run. Minitest loads this
  # before any test file, and so before Ruby reads one.
  RUBY = [RbConfig.ruby, "-w", "-Ilib", "-Itest", "-rminitest/autorun", "-rminitest/error_on_warning", "-e"].freeze

  # +area+ is the name of the TestArea that has the files.
  def initialize(files, area:, count: Etc.nprocessors.clamp(1, MOST))
    @files = files
    @area = area
    @count = count
  end

  # A check for each process. Files that take long are often in one folder, so
  # those beside each other go to different processes.
  def checks
    rows = @files.sort.each_slice(@count).to_a
    parts = rows.first.each_index.map { |column| rows.filter_map { |row| row[column] } }
    parts.map.with_index(1) { |files, number| Check.new(name: "tests of #{@area}, part #{number} of #{parts.size}", command: command(files, number), proof: PROOF) }
  end

  private def command(files, number) = [{ "TEST_PART" => "#{@area}/#{number}" }, *RUBY, files.map { "require #{File.expand_path(it).dump}" }.join("; ")]
end
