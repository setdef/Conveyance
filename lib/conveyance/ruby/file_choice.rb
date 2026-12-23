# frozen_string_literal: true

module Conveyance
  class Ruby
    class FileChoice < Data.define(:texts, :exclusion)
      def include?(file) = reach?("", [*Pathname(file).dirname.descend.map { |folder| "#{folder}/" }, file])

      # RDoc goes from a folder to what its list has, which can be further down.
      private def reach?(folder, below)
        return true if below.empty?

        steps = list_in(folder).select(below).reject { |step| exclusion.cover?(step) }
        steps.any? { |step| reach?(step, below.drop_while { |path| path != step }.drop(1)) }
      end

      # RDoc reads all of a folder that has no list.
      private def list_in(folder) = DocumentList.new(folder:, text: texts.fetch("#{folder}.document", "*"))
    end
  end
end
