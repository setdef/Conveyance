# frozen_string_literal: true

module Conveyance
  class Project < Data.define(:root)
    class NotFound < Error
    end

    def self.find(start)
      folder = File.expand_path(start)
      raise NotFound, "#{folder} is not a folder" unless File.directory?(folder)

      from = folder
      loop do
        return new(folder) if project?(folder)
        # Conveyance writes files, so it never searches past the Git repository it started in.
        raise NotFound, "no folder from #{from} up to #{folder} holds both lib/ and sig/" if top?(folder)

        folder = File.dirname(folder)
      end
    end

    def self.project?(folder) = %w[lib sig].all? { |name| File.directory?(File.join(folder, name)) }

    def self.top?(folder) = File.exist?(File.join(folder, ".git")) || File.dirname(folder) == folder

    private_class_method :project?, :top?
  end
end
