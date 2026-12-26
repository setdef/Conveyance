# frozen_string_literal: true

module Conveyance
  class ProjectFolder < Data.define(:path, :layout)
    def self.at(given, from:, layout:) = new(path: GivenPath.new(given:, from:).followed, layout:)

    def project = Project.new(path)

    def read = project.read(*layout.patterns, folders: layout.folders)

    def exist? = File.directory?(path)

    def confirm(given)
      raise Unready, Misplacement.new(folder: self, given:).to_s unless root?
    end

    def path_from(current) = Route.new(from: current, to: path).to_s

    private def root? = layout.folders.all? { |folder| File.directory?(File.join(path, folder)) }
  end
end
