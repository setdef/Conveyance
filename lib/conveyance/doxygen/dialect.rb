# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Dialect
      SWITCHES = %w[CPP_CLI_SUPPORT TYPEDEF_HIDES_STRUCT].freeze

      # What compilers know without a header. Doxygen would take each for a function, or
      # for part of a type.
      COMPILERS = %w[__attribute__(x)= __declspec(x)= __extension__=].freeze

      # What could start a comment, a command, or another setting, or take the place of a
      # variable or of a word that a build fills in.
      UNSAFE = %r{[\\@"\n]|/[/*]|\$\(}

      ALIAS = /\A([\w-]+)(?:\{\d+\})?=(.*)\z/m

      private_constant :SWITCHES, :COMPILERS, :UNSAFE, :ALIAS

      attr_reader :vocabulary

      def initialize(doxyfile)
        @doxyfile = doxyfile
        @vocabulary = Vocabulary.new(aliases: doxyfile["ALIASES"].filter_map { |value| value.match(ALIAS)&.captures }.to_h)
      end

      def settings = switches.merge(lists)

      private def switches = SWITCHES.to_h { |name| [name, @doxyfile.on?(name) ? "YES" : "NO"] }

      private def lists
        { "PREDEFINED" => COMPILERS + macros, "ENABLED_SECTIONS" => @doxyfile["ENABLED_SECTIONS"] }
          .transform_values { |values| values.grep_v(UNSAFE).map { |value| %("#{value}") }.join(" ") }
      end

      # The project's macros stand for something in its pages only with this setting.
      private def macros = @doxyfile.on?("MACRO_EXPANSION") ? @doxyfile["PREDEFINED"] : []
    end
  end
end
