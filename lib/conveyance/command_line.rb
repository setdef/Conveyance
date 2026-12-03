# frozen_string_literal: true

module Conveyance
  class CommandLine
    MISTAKE = 2
    INTERRUPTED = 130

    def initialize(argv, out:, err:, directory: Dir.pwd, mover: UnbuiltMover.new(err:), usage: Usage.load)
      @argv = argv
      @out = out
      @err = err
      @directory = directory
      @mover = mover
      @usage = usage
    end

    def run
      case (parsed = @usage.parse(@argv))
      in Usage::Page then print_page(parsed)
      in Options then move(parsed)
      end
    rescue Usage::Mistake => e
      @err.puts e.message, "conveyance: run conveyance --help for the flags"
      MISTAKE
    rescue Project::NotFound => e
      @err.puts "conveyance: #{e.message}"
      MISTAKE
    rescue Interrupt
      INTERRUPTED
    end

    private

    def print_page(page)
      @out.puts page.text
      0
    end

    def move(options)
      start = options.project ? File.expand_path(options.project, @directory) : @directory
      @mover.call(Project.find(start), options)
    end
  end
end
