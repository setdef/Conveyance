# frozen_string_literal: true

module Conveyance
  class ProjectFolder < Data.define(:path, :layout)
    def self.at(given, from:, layout:) = new(path: GivenPath.new(given:, from:).followed, layout:)

    def project = Project.new(path)

    def read = project.read(*layout.patterns, folders: layout.folders)

    def exist? = File.directory?(path)

    def root? = layout.folders.all? { |folder| File.directory?(File.join(path, folder)) }

    def enclosing_root = GitRepository.folders_above(path).map { |above| with(path: above) }.find(&:root?)

    def path_from(current)
      # Across two drives, Windows has no relative path.
      Pathname(path).relative_path_from(current).to_s
    rescue ArgumentError
      path
    end
  end
end
