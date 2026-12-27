# frozen_string_literal: true

require "fileutils"
require "tmpdir"

# Uses an app on a JavaScript project of its own, the way a person would, and
# raises Failure when a file isn't what it should be after that.
#
# tasks/check_app.rb runs this file too, so it keeps to Ruby 3.2 and the
# standard library.
class JsdocCheck
  class Failure < StandardError; end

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
    Dir.mktmpdir do |root|
      set_up(root)
      out, err, status = @app.call(root, "move", "jsdoc")
      raise Failure, "move jsdoc with TypeScript #{@typescript.version} exited with #{status}:\n#{out}#{err}" unless status == 0

      expect("The project's files", files(root), PROJECT.keys.sort)
      PROJECT.each { |path, (_before, after)| expect(path, File.binread(File.join(root, path)), after.b) }
    end
  end

  # All but what npm installed, hidden files too.
  private def files(root)
    paths = Dir.glob("**/*", File::FNM_DOTMATCH, base: root).reject { |path| path.start_with?("node_modules/") }
    paths.reject { |path| File.directory?(File.join(root, path)) }.sort
  end

  private def set_up(root)
    PROJECT.each do |path, (before, _after)|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      File.binwrite(File.join(root, path), before)
    end
    @typescript.install(root)
  end

  private def expect(what, actual, expected)
    raise Failure, "#{what}: expected\n#{expected}\nbut got\n#{actual}" unless actual == expected
  end
end
