# frozen_string_literal: true

module Conveyance
  class Ruby
    class Kind
      def label = "rdoc"

      def layout = SourceFolders.new(Folders.new).layout

      def example = "move { rdoc as=markdown }"

      def question = "Move the comments that RDoc documents, from lib/ to sig/?"

      def forms = %w[markdown written]

      def language(form, _root, folders = Folders.new)
        raise Unready, "say how rdoc comments move: --as rdoc=markdown, for pages that RDoc builds, or --as rdoc=written, for pages that YARD builds" unless form

        Ruby.new(form:, folders: SourceFolders.new(folders))
      end
    end
  end
end
