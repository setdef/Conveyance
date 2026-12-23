# frozen_string_literal: true

module Conveyance
  class Ruby
    class FileChoice < Data.define(:texts, :exclusion)
      def include?(file) = reach?("", [*Pathname(file).dirname.descend.map { |folder| "#{folder}/" }, file])

      private def reach?(folder, below)
        below.empty? || steps(folder, below).any? { |step| reach?(step, (below - [step]).select { |path| path.start_with?(step) }) }
      end

      # RDoc goes from a folder to what its list has, which can be further down.
      private def steps(folder, below) = list_in(folder).select(below).reject { |step| exclusion.cover?(step) }

      # RDoc reads all of a folder that has no list.
      private def list_in(folder) = DocumentList.new(folder:, text: texts.fetch("#{folder}.document", "*"))
    end
  end
end
