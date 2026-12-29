# frozen_string_literal: true

module Conveyance
  class ProjectFile < Location
    def read_into(texts)
      texts[file] = text
    rescue FileError => error
      # An empty file declares nothing, and what belongs to it still does.
      texts[file] = ""
      texts.miss(error, raw)
    end

    def text
      text = bytes
      raise FileError.about(file, "not valid UTF-8. Save it as UTF-8") unless text.valid_encoding?

      text
    end

    def glimpse
      bytes.scrub.encode(universal_newline: true)
    rescue FileError
      ""
    end

    private def bytes = explaining { File.binread(path) }.force_encoding(Encoding::UTF_8)

    private def raw
      bytes
    rescue FileError
      nil
    end

    private def path = confined("a file")
  end
end
