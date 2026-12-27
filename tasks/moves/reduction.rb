# frozen_string_literal: true

require_relative "trial"

module Moves
  # Makes a project with a finding smaller, by files and then by lines, for as long as
  # a trial still finds the same, so that what is left can become a test. It cuts text
  # alone, and knows nothing of the language, so that it does for real files as for
  # made-up ones.
  # The gems that shrink the input of a test shrink only what they made up.
  class Reduction
    # +tries+ limits how many smaller projects are tried, since each takes a few runs
    # of Conveyance.
    def initialize(finding, tries: 150, **trial)
      @finding = finding
      @tries = tries
      @trial = trial
    end

    def project
      project = @finding.project
      project = smaller(project, project.files.slice(*paths)) || project if @finding.place
      project = with_fewer(project, project.files.keys) { |paths| project.files.slice(*paths) }
      project.files.keys.each do |path|
        project = with_fewer(project, project.files.fetch(path).lines) { |lines| project.files.merge(path => lines.join) }
      end
      project
    end

    # The files that the finding is about, and the settings.
    private def paths
      place = @finding.place
      moved = place.respond_to?(:from) ? [place.from.path, place.to.path] : [place.path]
      [*moved, *@finding.project.files.keys.grep_v(%r{/})]
    end

    # Takes half of +parts+ out where the finding stays, then a quarter, and so on down
    # to one. The block gives the files of a project that has only some of them.
    private def with_fewer(project, parts)
      size = parts.size
      while size > 1
        size = size.ceildiv(2)
        start = 0
        while start < parts.size
          left = parts.first(start) + parts.drop(start + size)
          less = smaller(project, yield(left))
          less ? (project, parts = [less, left]) : start += size
        end
      end
      project
    end

    # The project with +files+ alone, or nil when the finding isn't there any more.
    private def smaller(project, files)
      return if @tries.zero?

      @tries -= 1
      less = project.with(files:)
      less if Trial.new(less, **@trial).show?(@finding.kind)
    end
  end
end
