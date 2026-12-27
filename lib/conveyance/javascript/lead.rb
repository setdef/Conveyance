# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Lead < Data.define(:subject, :named, :guessed)
      def self.from(file, entry, home:)
        entry => { named:, guessed: }
        named, guessed = [named, guessed].map { |texts| texts.map { |text| Name.new(file: home, text:) } }
        new(subject: Subject.from(file, entry, home:), named:, guessed:)
      end

      def follow(home, scope)
        found = [subject, subject.with(names: named)].find { |one| home.declares?(one.names) } || guess(home, scope) || subject
        found if found.names.any?
      end

      # The name has to be the same when the comments have left, and the guess with them.
      private def guess(home, scope)
        found = subject.with(names: home.titles(guessed))
        found if found.names.any? && found.free?(home, scope)
      end
    end
  end
end
