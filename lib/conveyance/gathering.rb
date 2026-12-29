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

    def miss(error, text = nil)
      error.problems.each { |problem| @unread << UnreadFile.new(file: problem.file, text:, problem:) }
    end

    def found
      # Folders of the settings can be inside one another.
      ProjectText.new(sources: Sources.new(@texts), unread: @unread.uniq)
    end
  end
end
