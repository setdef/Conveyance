# frozen_string_literal: true

require "fileutils"
require "tmpdir"

module Conveyance
  class Draft
    def initialize(path:)
      @path = path
    end

    def fill(text)
      # The dot keeps the drafts of a killed run out of the project's patterns.
      @folder = Dir.mktmpdir(".conveyance", File.dirname(@path))
      File.binwrite(file, text)
      File.chmod(File.stat(@path).mode, file)
    end

    def replace_original = File.rename(file, @path)

    def discard = FileUtils.rm_rf([@folder].compact)

    private def file = File.join(@folder.to_s, "draft")
  end
end
