# frozen_string_literal: true

require "fileutils"
require "json"
require "tmpdir"

# A version of TypeScript that mise.toml lists, as the packages that npm installs
# for it. Since version 7, the program is a package by itself, one for each system.
class TypeScriptPackages
  CACHE = File.expand_path("../tmp/typescript", __dir__)

  # Each version, the oldest first.
  def self.pinned
    [%w[http:typescript], %w[http:typescript-7 http:typescript-7-program]].map do |tools|
      new(tools.map { |tool| IO.popen(["mise", "where", tool], &:read).chomp })
    end
  end

  # +folders+ are those of the packages, TypeScript's own first.
  def initialize(folders, cache: CACHE)
    @folders = folders
    @cache = cache
  end

  def version = manifest(@folders.first).fetch("version")

  # Copies the packages into the node_modules folder of the project at +root+, as
  # npm does. Conveyance refuses a link that leads out of the project.
  def install(root)
    @folders.each do |folder|
      target = File.join(root, "node_modules", manifest(folder).fetch("name"))
      FileUtils.mkdir_p(File.dirname(target))
      FileUtils.cp_r(folder, target)
    end
  end

  # The folder of TypeScript in a project that has it installed, for tests.
  def folder = File.join(home, "node_modules", "typescript")

  # That project, whose name is the version. It stays there for the next run, since the
  # copy takes longer than a test.
  def home
    project = File.join(@cache, version)
    prepare(project) unless File.directory?(project)
    project
  end

  # Another process can do the same at the same time, so the project appears at
  # once and whole.
  private def prepare(project)
    FileUtils.mkdir_p(@cache)
    Dir.mktmpdir(nil, @cache) do |folder|
      copy = File.join(folder, "copy")
      install(copy)
      File.rename(copy, project)
    rescue SystemCallError
      raise unless File.directory?(project)
    end
  end

  private def manifest(folder) = JSON.parse(File.read(File.join(folder, "package.json")))
end
