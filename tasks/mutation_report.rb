# frozen_string_literal: true

require_relative "red_rabbit"

# The part of a GitHub issue that lists what a verification found, in the words
# of Poka-Yoke Mutation's glossary: each red rabbit that the poka-yokes falsely
# accept, each one with no controls, and each one without an answer. CI's weekly
# run prints it as:
#
#   ruby tasks/mutation_report.rb reports/mutation/mutation.json
class MutationReport
  # GitHub refuses the body of an issue past 65,536 characters. This leaves room
  # for what the workflow writes above the lists.
  LIMIT = 60_000

  # +json+ is the text of the log of pym's json reporter.
  def initialize(json, limit: LIMIT)
    @red_rabbits = RedRabbit.all(json)
    @limit = limit
  end

  # Empty when the run found nothing.
  def to_s
    room = @limit
    sections.filter_map do |title, entries|
      fitting = entries.take_while { |entry| (room -= entry.length + 1) >= 0 }
      section(title, fitting, entries.size - fitting.size) unless entries.empty?
    end.join("\n")
  end

  private def sections
    {
      "Falsely accepted" => @red_rabbits.select(&:falsely_accepted?).map(&:change),
      "No controls" => @red_rabbits.select(&:no_controls?).map(&:change),
      "Without an answer" => @red_rabbits.reject(&:answer?).map { "[#{it.status}] #{it}" },
    }
  end

  private def section(title, entries, left_out)
    # A code block keeps GitHub from taking `@name` for a person, and ends only
    # at a fence as long as its own.
    fence = "`" * [3, *entries.join.scan(/`+/).map { it.length + 1 }].max
    more = "\n#{left_out} more are in the run's log.\n" if left_out.positive?
    "## #{title}\n\n#{fence}\n#{entries.map { "#{it}\n" }.join}#{fence}\n#{more}"
  end
end

if $PROGRAM_NAME == __FILE__
  print MutationReport.new(File.read(ARGV.fetch(0), encoding: Encoding::UTF_8))
end
