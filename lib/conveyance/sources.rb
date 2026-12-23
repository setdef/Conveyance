# frozen_string_literal: true

module Conveyance
  class Sources
    include Enumerable

    def initialize(texts)
      @texts = texts.dup.freeze
    end

    def [](file) = @texts.fetch(file)

    def each
      @texts.each { |file, text| yield [file, text.gsub("\r\n", "\n")] }
    end

    def revise(edits)
      revised = edits.uniq.group_by(&:file).to_h { |file, changes| [file, rewrite(self[file], changes)] }
      Sources.new(@texts.merge(revised))
    end

    def changes_since(other) = @texts.reject { |file, text| text == other[file] }

    private def rewrite(text, edits)
      lines = text.lines
      ending = text.include?("\r\n") ? "\r\n" : "\n"
      edits.sort_by(&:line).reverse_each { |edit| edit.make_in(lines, ending) }
      lines.join
    end
  end
end
