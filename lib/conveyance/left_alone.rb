# frozen_string_literal: true

module Conveyance
  class LeftAlone
    attr_reader :left_out

    def initialize(paths, root:, left_out: [])
      @root = root
      @paths = paths
      @left_out = left_out
    end

    def locations = @paths.map { |file| LeftPath.new(root: @root, file:) }

    def include?(file) = listed?(file) || left_out.any? { |one| one.include?(file) }

    private def listed?(file)
      # Without this, every file would be looked at on disk for nothing.
      return false if @paths.empty?

      named.reach?(Pathname(@root).join(file))
    end

    private def named
      @named ||= PathSet.new(@paths.filter_map { |path| FileIdentity.there(File.join(@root, path)) })
    end
  end
end
