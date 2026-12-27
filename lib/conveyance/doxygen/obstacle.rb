# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Obstacle < Data.define(:message, :counted)
      def self.in_source(name, parameter:, macro:)
        return new(message: ["has a comment on one of its parameters. Write it in the comment of the function, with \\param"], counted: false) if parameter

        new(message: ["is a macro, and Doxygen takes it for the name of a function. Say in the project's Doxyfile what it stands for, such as MACRO_EXPANSION = YES and PREDEFINED = \"#{name.word}(x)=x\""], counted: false) if macro
      end

      def self.unlike(place)
        return unless place

        new(message: ["is declared at ", place, ", and Doxygen doesn't take that for the same thing. Give its parameters the same types in both, say in PREDEFINED in the project's Doxyfile what a macro in front of it stands for, or, when the declaration is in a @cond, take it out or put this comment in one too"], counted: true)
      end

      def self.unknown = new(message: ["is code that Doxygen documents nothing with. Say in PREDEFINED in the project's Doxyfile what a macro in it stands for, with MACRO_EXPANSION = YES, or start its comment with /* to keep it here"], counted: false)

      def self.call(name) = new(message: ["is used here as macros are, without a type in front. If it declares something, say what it stands for in PREDEFINED in the project's Doxyfile, as in PREDEFINED = \"#{name.word}(x)=int x\", with MACRO_EXPANSION = YES. If not, start its comment with /* to keep it here"], counted: false)

      def self.shared = new(message: ["is a namespace that several headers open. Move its comment by hand to the one that it belongs in, or start it with /* to keep it here"], counted: true)
    end
  end
end
