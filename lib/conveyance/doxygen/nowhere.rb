# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Nowhere < Data.define(:name, :reason)
      def self.parameter(name) = new(name: name.to_s, reason: ["has a comment on one of its parameters. Write it in the comment of the function, with \\param"])

      def self.macro(name) = new(name:, reason: ["is a macro, and Doxygen takes it for the name of a function. Say in the project's Doxyfile what it stands for, such as MACRO_EXPANSION = YES and PREDEFINED = \"#{name.word}(x)=x\""])

      def self.unlike(name, place, home) = new(name:, reason: ["is declared at ", place, ", and Doxygen doesn't take that for the same thing. If it's another one, such as an overload, declare this one too, ", *home, ". If not, write the types of the parameters the same way in both, or take the declaration out of its @cond"])

      def self.between(name, place, macro) = new(name:, reason: ["is declared at ", place, ", but #{macro.chop} is only in one of the two, so Doxygen takes them for different ones. Say in the project's Doxyfile what that macro stands for, such as MACRO_EXPANSION = YES and PREDEFINED = \"#{macro.sub(/.\z/, '(' => '(x)=x', ' ' => '=')}\""])

      def self.homeless(name, home) = new(name:, reason: ["has no declaration. Declare it ", *home])

      def self.unknown(name) = new(name:, reason: ["is code that Doxygen documents nothing with. Say in PREDEFINED in the project's Doxyfile what a macro in it stands for, with MACRO_EXPANSION = YES, or start its comment with /* to keep it here"])

      def self.call(call) = new(name: call.name, reason: ["is used like a macro here. Say in the project's Doxyfile what it makes, with MACRO_EXPANSION = YES and PREDEFINED = \"#{call.shared}\", or \"#{call.kept}\" if only this file uses that. If it makes nothing, start its comment with /* to keep it here"])

      def self.shared(name) = new(name:, reason: ["is a namespace that several headers open. Move its comment by hand to the one that it belongs in, or start it with /* to keep it here"])

      def self.below_call(call) = new(name: "This comment", reason: ["is below ", call.place, ", where the call of #{call.callee} has no semicolon, so Doxygen takes what follows for a part of it. Put a semicolon behind the call, or write MACRO_EXPANSION = YES and PREDEFINED = \"#{call.callee}(...)=;\" in the project's Doxyfile"])

      def self.unread = new(name: "This comment", reason: ["is in a branch of an #if that is another way to write part of a declaration, and Conveyance reads the first of them alone. Write the whole declaration in each branch, or start the comment with /* to keep it here"])

      def statements = []

      def explained(comment) = [comment]

      def objections(_comment, _home, _declarations) = [reason]
    end
  end
end
