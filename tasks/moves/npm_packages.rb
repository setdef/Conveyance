# frozen_string_literal: true

require "strscan"
require_relative "js_comments"
require_relative "origin"
require_relative "project"

module Moves
  # Packages from npm that have the same comments in their .js files as in the .d.ts
  # files beside them. The check takes them off the .d.ts files, and a move has to put
  # each back where it was. No code of a package runs.
  class NpmPackages
    # A comment that has its lines to itself.
    ALONE = %r{[ \t]*/\*\*(?!/)(?:(?!\*/).)*\*/[ \t]*\n}m

    # What the Origin of each package has as +stopped+ and +away+, by the version of
    # TypeScript. Most that don't come back are on what the .js file doesn't export,
    # such as a type, or are about the file.
    NUMBERS = {
      "point-geometry" => { "6" => [1, 11], "7" => [1, 11] },
      "vfile" => { "6" => [3, 25], "7" => [3, 29] },
      "unified" => { "6" => [4, 12], "7" => [4, 12] },
      "yaml" => { "6" => [1, 5], "7" => [1, 5] },
      "noble-hashes" => { "6" => [2, 11], "7" => [2, 11] },
      "io-ts" => { "6" => [35, 232], "7" => [30, 227] },
      "lit-html" => { "6" => [44, 69], "7" => [44, 69] },
      "kysely" => { "6" => [6, 25], "7" => [6, 25] },
    }.freeze

    # The folder of each, where mise put it. mise.moves.toml has where they are from.
    def self.installed
      NUMBERS.keys.to_h do |name|
        folder = IO.popen({ "MISE_ENV" => "moves" }, ["mise", "where", "http:#{name}"], err: File::NULL, &:read).chomp
        raise ArgumentError, "#{name} isn't installed. Run MISE_ENV=moves mise install" if folder.empty?

        [name, folder]
      end
    end

    # +folders+ has the folder of each package by its name, and +home+ is a folder that
    # has a version of TypeScript in it, and its name.
    def initialize(folders, home:, numbers: NUMBERS)
      @folders = folders
      @numbers = numbers
      @home = home
    end

    def projects = @folders.map { |name, folder| project(name, folder, *@numbers.fetch(name).fetch(version[/\A\d+/])) }

    private def version = File.basename(@home)

    private def project(name, folder, stopped, away)
      files = { "package.json" => "{}\n" }
      comments = {}
      pairs(folder).each do |code, types|
        files[code], text = [code, types].map { |path| File.read(File.join(folder, path), encoding: Encoding::UTF_8) }
        files[types], taken = bare(text, files.fetch(code).scan(JsComments::COMMENT).map { |comment| JsComments.said([comment]) })
        taken.each { |line, said| comments[Place.new(path: types, line:)] = said }
      end
      Project.new(name: "#{name} with TypeScript #{version}", files:, kind: ["jsdoc"], language: JsComments, home: @home, origin: Origin.new(comments:, stopped:, away:))
    end

    private def pairs(folder)
      code = Dir.glob("**/*.{js,jsx,mjs,cjs}", base: folder).sort
      code.to_h { |path| [path, path.sub(/\.([cm]?)jsx?\z/, '.d.\1ts')] }.select { |_code, types| File.file?(File.join(folder, types)) }
    end

    # The text of a declaration file without the +known+ comments, and what each says,
    # by the number of the line that is below it then.
    private def bare(text, known)
      left = []
      taken = Hash.new { [] }
      scanner = StringScanner.new(text)
      until scanner.eos?
        said = (comment = scanner.check(ALONE)) ? JsComments.said([comment]) : nil
        if known.include?(said)
          taken[left.size + 1] += said
          scanner.skip(ALONE)
        else
          left << scanner.scan(/.*(?:\n|\z)/)
        end
      end
      [left.join, taken]
    end
  end
end
