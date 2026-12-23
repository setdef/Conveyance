# frozen_string_literal: true

module Conveyance
  class ProjectFile < Data.define(:root, :file)
    def text
      text = explain_failure { File.binread(path) }.force_encoding(Encoding::UTF_8)
      raise Error, "#{file}: not valid UTF-8" unless text.valid_encoding?

      text
    end

    def replace(text) = explain_failure { Draft.new(path:, text:).replace_original }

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
