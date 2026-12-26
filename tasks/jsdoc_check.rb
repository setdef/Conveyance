# frozen_string_literal: true

require "fileutils"
require "open3"
require "tmpdir"

# Uses an app on a JavaScript project of its own, the way a person would, and
# raises Failure when a file isn't what it should be after that. The archive
# check can't do this, since it runs where there is no Node.js.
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

  # +app+ is the path of the app, +typescript+ the folder of a TypeScript, and
  # +node+ the folder that Node.js is in.
  def initialize(app:, typescript:, node:)
    @app = app
    @typescript = typescript
    @node = node
  end

  def call
    Dir.mktmpdir do |root|
      set_up(root)
      out, status = Open3.capture2e({ "PATH" => @node }, @app, "move", "jsdoc", chdir: root)
      raise Failure, "#{@app} exited with #{status.exitstatus}:\n#{out}" unless status.success?

      PROJECT.each { |path, (_before, after)| expect(path, File.binread(File.join(root, path)), after) }
    end
  end

  private def set_up(root)
    PROJECT.each do |path, (before, _after)|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      File.binwrite(File.join(root, path), before)
    end
    FileUtils.mkdir_p(File.join(root, "node_modules"))
    # Conveyance refuses a TypeScript that a link outside the project leads to.
    FileUtils.cp_r(@typescript, File.join(root, "node_modules", "typescript"))
  end

  private def expect(path, actual, expected)
    raise Failure, "#{path}: expected\n#{expected}\nbut got\n#{actual}" unless actual == expected.b
  end
end
