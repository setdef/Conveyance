# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Macros
      # A function whose name is in what should be the parameters.
      MISREAD = /\)\s*(?!(?:const|volatile|noexcept|throw|requires|override|final)\b)[A-Za-z_][\w\s*&:<>]*\(/

      # What can be in front of such a macro, which stands for the type.
      UNTYPED = /\A(?:(?:extern|static|inline|virtual|constexpr|friend)\s*)*\z/

      private_constant :MISREAD, :UNTYPED

      def initialize(definitions)
        # In a .c file, Doxygen takes what is behind the macro for something else, and only a
        # header shows that it was one.
        @names = definitions.select { |definition| misread?(definition) }.to_set { |definition| definition["name"] }
      end

      def include?(name) = @names.include?(name.word)

      # Behind the parameters of a function with a type, there can be a macro too.
      private def misread?(definition) = definition["argsstring"].match?(MISREAD) && definition["type"].match?(UNTYPED)
    end
  end
end
