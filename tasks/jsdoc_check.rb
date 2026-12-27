# frozen_string_literal: true

require_relative "move_check"

# Moves the comments of a JavaScript project with MoveCheck, with one version
# of TypeScript installed in it.
#
# tasks/check_app.rb runs this file too, so it keeps to Ruby 3.2 and the
# standard library.
class JsdocCheck
  # Each file as it is before the move and after it.
  PROJECT = {
    "package.json" => ["{}\n", "{}\n"],
    "lib/till.js" => [<<~BEFORE, <<~AFTER],
      /** Where the money is. */
      export class Till {
        /**
         * Pays a customer back.
         *
         * @param cents How much.
         */
        refund(cents) {}
      }
    BEFORE
      export class Till {
        refund(cents) {}
      }
    AFTER
    "lib/till.d.ts" => [<<~BEFORE, <<~AFTER],
      export class Till {
          refund(cents: number): void;
      }
    BEFORE
      /** Where the money is. */
      export class Till {
          /**
           * Pays a customer back.
           *
           * @param cents How much.
           */
          refund(cents: number): void;
      }
    AFTER
  }.freeze

  # +app+ is an AppCheck::Run that finds Node.js, and +typescript+ the
  # TypeScriptPackages to use.
  def initialize(app:, typescript:)
    @app = app
    @typescript = typescript
  end

  def call
    label = "move jsdoc with TypeScript #{@typescript.version}"
    MoveCheck.new(app: @app, kind: "jsdoc", project: PROJECT, label:).call { |root| @typescript.install(root) }
  end
end
