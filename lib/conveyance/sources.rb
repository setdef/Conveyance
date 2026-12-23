# frozen_string_literal: true

module Conveyance
  class Sources
    include Enumerable

    def initialize(texts)
      @texts = texts.dup.freeze
    end

    def [](file) = @texts.fetch(file)

    def each
      @texts.each { |file, text| yield [file, SourceText.new(text:).normalized] }
    end

    def revise(edits)
      revised = edits.uniq.group_by { |edit| edit.place.file }.to_h { |file, changes| [file, SourceText.new(text: self[file]).revise(changes)] }
      Sources.new(@texts.merge(revised))
    end

    def changes_since(other) = @texts.reject { |file, text| text == other[file] }
  end
end
