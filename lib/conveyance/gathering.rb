# frozen_string_literal: true

module Conveyance
  class Gathering
    def initialize(left)
      @left = left
      @texts = {}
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

    def sources = Sources.new(@texts)
  end
end
