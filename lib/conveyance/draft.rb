# frozen_string_literal: true

require "tmpdir"

module Conveyance
  class Draft < Data.define(:path, :text)
    # The dot keeps the drafts of a killed run out of the project's patterns.
    def replace_original
      Dir.mktmpdir(".conveyance", File.dirname(path)) do |folder|
        draft = File.join(folder, "draft")
        File.binwrite(draft, text)
        File.chmod(File.stat(path).mode, draft)
        File.rename(draft, path)
      end
    end
  end
end
