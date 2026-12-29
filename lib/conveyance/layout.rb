# frozen_string_literal: true

module Conveyance
  class Layout < Data.define(:folders, :patterns, :given, :declaring)
    def root?(path) = folders.all? { |folder| File.directory?(File.join(path, folder)) }

    def narrow(project) = project

    def read(project, &)
      project.read(*patterns, folders:, declaring:, &).told_by(given)
    rescue FileError => error
      raise SettingsError, error.problems.map { |problem| problem.told_by(given) }
    end

    def to_s = folders.map { |folder| "#{folder}/" }.join(" and ")
  end
end
