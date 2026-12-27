# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Launch < Data.define(:command)
      # With variables such as NODE_OPTIONS, Node.js runs other programs first, and
      # TypeScript 4.9 runs the one in TS_ETW_MODULE_PATH.
      MEDDLING = /\A(?:NODE|TS)_/i

      private_constant :MEDDLING

      def program = IO.popen(without_meddling, command, "r+", encoding: Encoding::UTF_8)

      private def without_meddling = ENV.keys.grep(MEDDLING).to_h { |name| [name, nil] }
    end
  end
end
