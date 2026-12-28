# frozen_string_literal: true

module Conveyance
  class Doxygen
    class VersionAnswer < Data.define(:program, :text, :works)
      def self.of(program)
        # A shim says on standard error why it can't run the program that it stands for.
        text = IO.popen([program, "--version"], err: %i[child out], &:read).to_s
        new(program:, text:, works: $?.to_i.zero?)
      rescue SystemCallError => error
        raise Unready, "#{program} doesn't start: #{SystemCallError.new(nil, error.errno).message}. Install Doxygen again, or put the folder of another one in front of its folder on your PATH"
      end

      def version = (text[/^\d[\d.]*/] if works) || raise(Unready, "#{program} doesn't say its version of Doxygen. With --version, it prints \"#{text.lstrip.lines.first.to_s.strip}\". Make it print one here, or put the folder of another Doxygen in front of its folder on your PATH")
    end
  end
end
