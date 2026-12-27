# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require_relative "app_check"

# Moves the comments of a project of its own with an app, the way a person
# would, and raises AppCheck::Failure when a file isn't what it should be after
# that.
#
# tasks/check_app.rb runs this file too, so it keeps to Ruby 3.2 and the
# standard library.
class MoveCheck
  # +app+ is an AppCheck::Run that finds what the move takes. +kind+ is what
  # moves, +project+ has each file as it is before the move and after it, and
  # +label+ is what a failure calls the move.
  def initialize(app:, kind:, project:, label: "move #{kind}")
    @app = app
    @kind = kind
    @project = project
    @label = label
  end

  # Yields the project's root before the move, for what the files alone lack.
  def call
    Dir.mktmpdir do |root|
      write(root)
      yield root if block_given?
      out, err, status = @app.call(root, "move", @kind)
      raise AppCheck::Failure, "#{@label} exited with #{status}:\n#{out}#{err}" unless status == 0

      expect("The project's files", files(root), @project.keys.sort)
      @project.each { |path, (_before, after)| expect(path, File.binread(File.join(root, path)), after.b) }
    end
  end

  private def write(root)
    @project.each do |path, (before, _after)|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      File.binwrite(File.join(root, path), before)
    end
  end

  # All but what npm installed, hidden files too.
  private def files(root)
    paths = Dir.glob("**/*", File::FNM_DOTMATCH, base: root).reject { |path| path.start_with?("node_modules/") }
    paths.reject { |path| File.directory?(File.join(root, path)) }.sort
  end

  private def expect(what, actual, expected)
    raise AppCheck::Failure, "#{what}: expected\n#{expected}\nbut got\n#{actual}" unless actual == expected
  end
end
