# frozen_string_literal: true

module Conveyance
  class LeftAlone
    def initialize(paths = [], root: ".")
      @root = root
      # Pathname makes `.` of an empty string.
      @paths = paths.map { |path| path.empty? ? path : Pathname(path).cleanpath.to_s }.uniq
    end

    def locations = @paths.map { |file| LeftPath.new(root: @root, file:) }

    def include?(file)
      # Without this, every file would be looked at on disk for nothing.
      return false if @paths.empty?

      named.reach?(Pathname(@root).join(file))
    end

    private def named
      @named ||= PathSet.new(@paths.filter_map { |path| FileIdentity.there(File.join(@root, path)) })
    end
  end
end
