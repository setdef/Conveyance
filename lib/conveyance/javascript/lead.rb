# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Lead < Data.define(:subject, :named, :guessed)
      def self.from(file, entry, home:)
        entry => { named:, guessed:, within: }
        new(subject: Subject.from(file, entry, home:), named: Name.all(named, file: home, within:), guessed: Name.all(guessed, file: home, within:))
      end

      def follow(home, scope)
        direct = under(subject.names, home)
        found = [direct, under(named, home)].find { |one| home.declares?(one.names) } || guess(home, scope) || direct
        found if found.names.any?
      end

      private def under(names, home) = subject.with(names: home.called(names))

      # The name has to be the same when the comments have left, and the guess with them.
      private def guess(home, scope)
        found = subject.with(names: home.titles(home.called(guessed)))
        found if found.names.any? && found.free?(home, scope)
      end
    end
  end
end
