# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Release < Data.define(:version)
      OLDEST = "1.9.1"

      private_constant :OLDEST

      def self.of(program) = new(version: IO.popen([program, "--version"], &:read)[/\A\d+(?:\.\d+)+/] || "0")

      def confirm(program)
        raise Unready, "#{program} is Doxygen #{version}, and Conveyance reads doxygen comments with Doxygen #{OLDEST} or later. Install a newer one" if Gem::Version.new(version) < Gem::Version.new(OLDEST)
      end
    end
  end
end
