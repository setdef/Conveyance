# frozen_string_literal: true

require "json"

# A red rabbit of pym's, the code with one defect put there on purpose, as the
# log of pym's json reporter lists it.
class RedRabbit
  # How pym's reason starts when an error in Ruby stopped the project from
  # loading. A program that exits can do so with status 0, and the system can
  # cause an Errno, as when memory runs out, so neither shows a defect.
  LOAD_ERROR = /\A(?!SystemExit:|Errno::)[A-Z]\w*(?:::[A-Z]\w*)*: /

  # Every red rabbit in the log, whose text is +json+.
  def self.all(json)
    JSON.parse(json).fetch("files").flat_map { |path, file| file.fetch("mutants").map { new(path, it) } }
  end

  def initialize(path, entry)
    @path = path
    @entry = entry
  end

  # Whether pym could tell if the tests detect it. pym counts one whose tests
  # ran out of time as detected, and one whose tests ended early as neither
  # detected nor missed. Only one that stops the project from loading is sure to
  # be detected.
  def answer?
    case status
    when "Timeout" then false
    when "RuntimeError" then stops_loading?
    else true
    end
  end

  # Whether every poka-yoke that ran it accepted it. The log has this status,
  # and NoCoverage, in the words of the schema that Stryker's tools share.
  def falsely_accepted? = status == "Survived"

  # Whether no poka-yoke ran the code that it changes.
  def no_controls? = status == "NoCoverage"

  # pym's name for why it has no answer.
  def status = @entry.fetch("status")

  # Where it is, and what it changes.
  def change
    line, column = @entry.fetch("location").fetch("start").values_at("line", "column")
    "#{@path}:#{line}:#{column} #{@entry.fetch('mutatorName')}: #{@entry.fetch('replacement')}"
  end

  # The change, and pym's reason for its status.
  def to_s = "#{change}\n#{reason.gsub(/^/, '  ')}"

  private def stops_loading? = @entry.fetch("testsCompleted").zero? && LOAD_ERROR.match?(reason)

  private def reason = @entry.fetch("statusReason")
end
