# frozen_string_literal: true

module Conveyance
  class Ruby
    class RbsText < Data.define(:file, :text)
      include RdocSource

      def parser = ::RDoc::Parser::RBS

      def loaded = LoadedText.new(text:)

      def readable = loaded.gap + loaded.below

      def declarations = Signature.new(file).tap { |signature| signature.visit_all(nodes) }.declarations

      private def nodes
        ::RBS::Parser.parse_signature(text).last
      rescue ::RBS::ParsingError => error
        raise FileError.about("#{file}:#{error.location.start_line}", "not valid RBS (#{error.error_message}). Correct it")
      end
    end
  end
end
