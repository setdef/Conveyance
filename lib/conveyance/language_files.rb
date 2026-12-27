# frozen_string_literal: true

module Conveyance
  class LanguageFiles < Data.define(:language, :sources)
    def self.in(project, language) = new(language:, sources: language.layout.read(project))

    def plan(selection) = Plan.new(language, sources, selection:)
  end
end
