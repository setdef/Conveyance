# frozen_string_literal: true

require "etc"
require "tmpdir"
require_relative "conveyance"
require_relative "reduction"
require_relative "trial"

module Moves
  # Moves the comments of many projects, a few at once, and prints what each trial
  # found, with a project that shows it, small enough to become a test.
  class Check
    # How many findings get a smaller project. Those of one kind have one cause as a
    # rule, and each takes minutes.
    REDUCED = 3

    # How many findings of a project are printed. One fault can make hundreds.
    LISTED = 5

    # The share of the comments that runs may stop at. Above it, too few move to show
    # much.
    STOPS = 0.05

    def initialize(projects, conveyance: Conveyance.new, at_once: Etc.nprocessors, out: $stdout)
      @projects = projects
      @conveyance = conveyance
      @at_once = at_once
      @out = out
    end

    # Whether nothing was found.
    def pass?
      tried = at_once(@projects) { |project, folder| try(project, folder) }
      moved, stopped, = tried.map { |counts| counts.first(2) }.transpose.map(&:sum)
      findings = tried.flat_map(&:last)
      @out.puts "In all, #{moved} moved, #{stopped} stopped, and #{findings.size} findings."
      findings.select(&:shrinks).uniq(&:kind).first(REDUCED).each { |finding| show(finding) }
      findings.empty? && enough?(moved, stopped)
    end

    private def enough?(moved, stopped)
      return true if stopped <= STOPS * (stopped + moved)

      @out.puts "Runs stopped at too many comments. At most #{(STOPS * 100).round}% may stop one."
      false
    end

    private def try(project, folder)
      trial = Trial.new(project, conveyance: @conveyance, folder:)
      findings = trial.findings
      more = findings.size - LISTED
      @out.puts ["#{project}: #{trial.moved} moved, #{trial.project.stopped.size} stopped", *findings.first(LISTED), *("and #{more} more findings" if more.positive?)].join("\n")
      [trial.moved, trial.project.stopped.size, findings]
    end

    private def show(finding)
      small = Dir.mktmpdir(nil, finding.project.home) { |folder| Reduction.new(finding, conveyance: @conveyance, folder: File.join(folder, "project")).project }
      @out.puts "\nTo see that #{finding.kind}, move the comments of this project with conveyance move #{small.kind.join(' ')}:"
      small.files.each { |path, text| @out.puts "", "#{path}:", text.gsub(/^(?=.)/, "    ") }
    end

    # What the block gives for each of +projects+, in their order, with a folder for each.
    private def at_once(projects)
      left = projects.each_with_index.to_a
      threads = Array.new(@at_once) do
        Thread.new do
          found = []
          while (project, index = left.shift)
            Dir.mktmpdir(nil, project.home) { |folder| found << [index, yield(project, File.join(folder, "project"))] }
          end
          found
        end
      end
      threads.flat_map(&:value).sort_by(&:first).map(&:last)
    end
  end
end
