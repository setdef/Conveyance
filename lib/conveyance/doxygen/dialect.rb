# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Dialect
      SWITCHES = %w[CPP_CLI_SUPPORT TYPEDEF_HIDES_STRUCT].freeze

      # What compilers know without a header. Doxygen would take each for a function, or
      # for part of a type.
      COMPILERS = %w[__attribute__(x)= __declspec(x)= __extension__=].freeze

      ALIAS = /([\w-]+)(?:\{.*?\})?=(.*)/m

      private_constant :SWITCHES, :COMPILERS, :ALIAS

      attr_reader :vocabulary

      def initialize(doxyfile)
        @doxyfile = doxyfile
        @vocabulary = Vocabulary.new(aliases: doxyfile["ALIASES"].filter_map { |value| value.match(ALIAS)&.captures }.to_h, banner: doxyfile.on?("JAVADOC_BANNER"))
      end

      def settings = switches.merge(lists)

      private def switches = SWITCHES.to_h { |name| [name, @doxyfile.on?(name) ? "YES" : "NO"] }

      private def lists
        { "PREDEFINED" => COMPILERS + macros, "ENABLED_SECTIONS" => @doxyfile["ENABLED_SECTIONS"] }.transform_values { |values| SafeValues.new(values:).to_s }
      end

      # The project's macros stand for something in its pages only with this setting.
      private def macros = @doxyfile.on?("MACRO_EXPANSION") ? @doxyfile["PREDEFINED"] : []
    end
  end
end
