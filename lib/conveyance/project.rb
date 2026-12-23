# frozen_string_literal: true

module Conveyance
  class Project
    def initialize(root)
      @root = root
    end

    def read(*patterns)
      files = patterns.flat_map { |pattern| Dir.glob(pattern, base: @root) }.reject { |file| File.directory?(File.join(@root, file)) }
      texts = files.to_h { |file| [file, text_or_error(file)] }
      errors = texts.values.grep(FileError) #: Array[FileError]
      problems = errors.flat_map(&:problems)
      raise FileError.new(problems) if problems.any?

      # Each value is a text, since there is no error.
      read = texts #: Hash[String, String]
      Sources.new(read)
    end

    private def text_or_error(file)
      file_at(file).text
    rescue FileError => error
      error
    end

    # Every file is compared before the first is written, so that a change an
    # editor saved meanwhile stops the whole move.
    def write(texts, read)
      texts.each_key { |file| file_at(file).expect(read[file]) }
      texts.each do |file, text|
        replace(file_at(file), text, read[file])
        yield file
      end
    end

    # Compared again, since writing the files before it took time.
    private def replace(project_file, text, read)
      project_file.expect(read)
      project_file.replace(text)
    end

    private def file_at(file) = ProjectFile.new(root: @root, file:)
  end
end
