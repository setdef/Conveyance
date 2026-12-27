# frozen_string_literal: true

module Conveyance
  class LanguageFiles < Data.define(:language, :sources, :left)
    def self.in(project, language)
      sources = language.layout.read(project) { |alone| language.read(alone) }
      new(language:, sources:, left: project.left)
    end

    def plan(selection) = Plan.new(language, sources, selection:, left:)
  end
end
