# frozen_string_literal: true

require "tmpdir"

module Conveyance
  class ProjectFile < Data.define(:root, :file)
    def text
      text = explain_failure { File.binread(path) }.force_encoding(Encoding::UTF_8)
      raise Error, "#{file}: not valid UTF-8" unless text.valid_encoding?

      text
    end

    # The dot keeps the drafts of a killed run out of the project's patterns.
    def replace(text)
      explain_failure do
        Dir.mktmpdir(".conveyance", File.dirname(path)) do |folder|
          draft = File.join(folder, "draft")
          File.binwrite(draft, text)
          File.chmod(File.stat(path).mode, draft)
          File.rename(draft, path)
        end
      end
    end

    private def path
      path = File.realpath(file, root)
      raise Error, "#{file}: a link to a file outside the project" unless path.start_with?("#{File.realpath(root)}/")

      path
    end

    private def explain_failure
      yield
    rescue SystemCallError => error
      raise Error, "#{file}: #{SystemCallError.new(nil, error.errno).message}"
    end
  end
end
