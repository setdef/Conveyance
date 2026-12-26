# frozen_string_literal: true

module Conveyance
  class JavaScript
    class PairName < Data.define(:file)
      ENDINGS = { ".js" => ".d.ts", ".jsx" => ".d.ts", ".mjs" => ".d.mts", ".cjs" => ".d.cts" }.freeze

      private_constant :ENDINGS

      def home = file.delete_suffix(ending) + ENDINGS.fetch(ending, ending)

      private def ending = File.extname(file)
    end
  end
end
