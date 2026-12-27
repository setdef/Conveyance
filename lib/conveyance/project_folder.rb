# frozen_string_literal: true

module Conveyance
  class ProjectFolder < Data.define(:path, :given)
    def self.at(given, from:) = new(path: GivenPath.new(given:, from:).followed, given:)

    def project(leave: []) = Project.new(path, leave:)

    def exist? = File.directory?(path)

    def confirm(choices)
      lacking = choices.find { |layouts| !layouts.root?(path) }
      raise Unready, Misplacement.new(folder: self, layouts: lacking).to_s if lacking
    end

    def path_from(current) = Route.new(from: current, to: path).to_s

    def to_s = (given == ".") ? "the current folder" : given
  end
end
