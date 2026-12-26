# frozen_string_literal: true

module Conveyance
  class Layout < Data.define(:folders, :patterns)
    def root?(path) = folders.all? { |folder| File.directory?(File.join(path, folder)) }

    def read(project) = project.read(*patterns, folders:)

    def to_s = folders.map { |folder| "#{folder}/" }.join(" and ")
  end
end
