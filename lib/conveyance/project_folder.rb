# frozen_string_literal: true

module Conveyance
  class ProjectFolder < Data.define(:path, :given)
    def self.at(given, from:) = new(path: GivenPath.new(given:, from:).followed, given:)

    def project = Project.new(path)

    def exist? = File.directory?(path)

    def confirm(layouts)
      raise Unready, Misplacement.new(folder: self, layouts:).to_s unless layouts.root?(path)
    end

    def path_from(current) = Route.new(from: current, to: path).to_s

    def to_s = (given == ".") ? "the current folder" : given
  end
end
