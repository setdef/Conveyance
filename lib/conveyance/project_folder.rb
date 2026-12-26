# frozen_string_literal: true

module Conveyance
  class ProjectFolder < Data.define(:path)
    def self.at(given, from:) = new(path: GivenPath.new(given:, from:).followed)

    def project = Project.new(path)

    def exist? = File.directory?(path)

    def confirm(given, layouts)
      raise Unready, Misplacement.new(folder: self, given:, layouts:).to_s unless layouts.root?(path)
    end

    def path_from(current) = Route.new(from: current, to: path).to_s
  end
end
