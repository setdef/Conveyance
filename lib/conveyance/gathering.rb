# frozen_string_literal: true

module Conveyance
  class Gathering
    def initialize(left)
      @left = left
      @texts = {}
      @unread = []
    end

    def leaves?(file) = @left.include?(file)

    def []=(file, text)
      @texts[file] = text
    end

    def offer(location)
      text = location.text
      yield Sources.new(location.file => text) if block_given?
      self[location.file] = text
    rescue FileError
      # A file that is left alone is passed over.
    end

    def take(locations, root)
      FileError.gather(locations) { |location| location.read_into(self) }
    rescue FileError => error
      error.problems.each { |problem| miss(ProjectFile.new(root:, file: problem.file), problem) }
    end

    private def miss(location, problem)
      file = location.file
      @unread << UnreadFile.new(file:, text: location.raw, problem:)
      # An empty file declares nothing, and what belongs to it still does.
      self[file] = "" unless location.folder?
    end

    def found = ProjectText.new(sources: Sources.new(@texts), unread: @unread)
  end
end
