# frozen_string_literal: true

module Conveyance
  class LanguageFiles < Data.define(:language, :sources, :left)
    def self.in(project, language)
      layout = language.layout
      narrowed = layout.narrow(project)
      text = layout.read(narrowed) { |alone| language.read(alone) }
      raise FileError, text.unread.map(&:problem) if text.unread.any?

      new(language:, sources: text.sources, left: narrowed.left)
    end

    def left_out = left.left_out

    def plan(selection) = Plan.new(language, sources, selection:, left:)
  end
end
