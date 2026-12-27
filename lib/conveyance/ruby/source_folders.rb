# frozen_string_literal: true

module Conveyance
  class Ruby
    class SourceFolders
      def initialize(folders)
        @from = SourceFolder.all(folders.from, otherwise: "lib")
        @to = SourceFolder.all(folders.to, otherwise: "sig")
        @given = SourceFolder.words(folders.to, "to").merge(SourceFolder.words(folders.from, "from"))
      end

      def layout
        both = @from | @to
        signatures = @to.map { |folder| folder.pattern("**/*.rbs") }
        patterns = [*@from.map { |folder| folder.pattern("**/*.rb") }, *signatures, OPTIONS, *both.flat_map(&:lists).uniq]
        Layout.new(folders: both.map(&:path), patterns:, given: @given, declaring: signatures)
      end

      def homes(file)
        # A folder inside another one is part of it, so the longest path is the one.
        signature = "#{@from.filter_map { |folder| folder.relative(file) }.max_by(&:length)}s"
        @to.map { |folder| folder.join(signature) }
      end
    end
  end
end
