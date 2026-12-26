# frozen_string_literal: true

module Conveyance
  class Ruby
    class RbsText < Data.define(:file, :text)
      include RdocSource

      def parser = ::RDoc::Parser::RBS

      def loaded = LoadedText.new(text:)

      def readable = loaded.gap + loaded.below

      def read_into(declarations)
        declarations.concat(self.declarations)
      end

      def declarations = Signature.new(file).tap { |signature| signature.visit_all(nodes) }.declarations

      def words(comment, _manner) = comment.text

      private def nodes
        ::RBS::Parser.parse_signature(text).last
      rescue ::RBS::ParsingError => error
        refuse(error.location, "RBS (#{error.error_message}). Correct it")
      end
    end
  end
end
