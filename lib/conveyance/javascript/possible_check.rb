# frozen_string_literal: true

module Conveyance
  class JavaScript
    class PossibleCheck < Data.define(:settings)
      def objection
        [
          "has text in its comment, and also types or tags that TypeScript needs if it checks this file. That can depend on the settings in ",
          Path.new(file: settings),
          ", and Conveyance can't read all of those, since it reads only inside the project. #{Check::REMEDY}. If TypeScript doesn't check this file, write { \"compilerOptions\": { \"checkJs\": false } } in the project's jsconfig.json or tsconfig.json instead",
        ]
      end
    end
  end
end
