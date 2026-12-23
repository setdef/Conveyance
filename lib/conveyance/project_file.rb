# frozen_string_literal: true

module Conveyance
  class ProjectFile < Data.define(:root, :file)
    def text
      text = explain_failure { File.binread(path) }.force_encoding(Encoding::UTF_8)
      raise FileError.about(file, "not valid UTF-8. Save it as UTF-8") unless text.valid_encoding?

      text
    end

    def expect(read)
      raise FileError.about(file, "changed after Conveyance read it. Check the change") unless text == read
    end

    # Compared again, since writing the files before this one took time.
    def replace(text, since:)
      expect(since)
      explain_failure { Draft.new(path:, text:).replace_original }
    end

    private def path
      path = File.realpath(file, root)
      raise FileError.about(file, "a link to a file outside the project. Remove the link") unless path.start_with?("#{File.realpath(root)}/")

      path
    end

    private def explain_failure
      yield
    rescue SystemCallError => error
      raise FileError.about(file, "#{SystemCallError.new(nil, error.errno).message}. Fix that")
    end
  end
end
