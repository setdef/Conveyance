# frozen_string_literal: true

require_relative "js_comments"
require_relative "made_up_comment"
require_relative "origin"
require_relative "project"

module Moves
  # Projects of modules in many forms, with a made-up comment on each thing in them
  # that another file can use, and on some that none can.
  class MadeUpJavaScript
    # Each form is a .js file and the .d.ts file beside it, or a .cjs file and a .d.cts
    # file. A line of only //+ is a comment that has to go to the same such line of the
    # declaration file, in their order, and one of only //- a comment that has to stay.
    # NAME is a name, and EXPRESSION any expression.
    FORMS = File.join(__dir__, "forms")

    # What an expression can be, where % is another.
    EXPRESSIONS = <<~EXPRESSIONS.lines(chomp: true).push(*["this[%]"] * 4).freeze
      one
      two
      this
      5
      `${%}`
      [%, %]
      %[%]
      ({ [%]: % })
      show(%)
      (%, %)
      new Map([[%, %]])
      (() => %)()
      typeof %
      %?.sum
      (% ? % : %)
      ({ pay() { return %; }, toString() { return %; } })
    EXPRESSIONS

    # How deep an expression can be in others.
    DEPTH = 3

    # What a tool reads as being about the next line, above a declaration.
    DIRECTIVES = ["// @ts-ignore", "// @ts-expect-error: later", "// eslint-disable-next-line max-len", "/* oxlint-disable-next-line */"].freeze

    def initialize(seed:, files:, homes:)
      @seed = seed
      @files = files
      @homes = homes
      @modules = forms("js", "d.ts")
      @scripts = forms("cjs", "d.cts")
    end

    # A project whose .js files TypeScript doesn't check, for each folder in +homes+,
    # and one whose files it checks, where a run stops at a comment that the check uses.
    def projects
      files, comments = made
      @homes.flat_map do |home|
        name = "made-up JavaScript with TypeScript #{File.basename(home)}, seed #{@seed}"
        settings = { "jsconfig.json" => %({ "compilerOptions": { "checkJs": true } }\n) }
        [
          Project.new(name:, files:, kind: ["jsdoc"], language: JsComments, home:, origin: Origin.new(comments:, stopped: 0, away: 0)),
          Project.new(name: "checked #{name}", files: { **files, **settings }, kind: ["jsdoc"], language: JsComments, home:),
        ]
      end
    end

    private def made
      @random = Random.new(@seed)
      @comment = MadeUpComment.new(@random)
      comments = {}
      files = Array.new(@files) { |number| module_files(number, comments) }.reduce({ "package.json" => "{}\n" }, :merge)
      [files, comments]
    end

    private def module_files(number, comments)
      forms, code, types = pick([[@modules, "js", "d.ts"], [@modules, "mjs", "d.mts"], [@scripts, "cjs", "d.cts"]])
      parts = Array.new(@random.rand(1..4)) { |part| named(pick(forms), "Made#{number}Up#{part}") }
      path = "lib/file#{number}"
      written, taken = commented(parts.map(&:first).join("\n"))
      declared = parts.map(&:last).join("\n").lines
      { "#{path}.#{code}" => written, "#{path}.#{types}" => bare(declared, taken) { |line, said| comments[Place.new(path: "#{path}.#{types}", line:)] = said } }
    end

    private def pick(list) = list.fetch(@random.rand(list.size))

    private def forms(code, types) = Dir[File.join(FORMS, "*.#{types}")].map { |file| [File.read(file.sub(/#{types}\z/, code)), File.read(file)] }

    private def named(form, name) = form.map { |text| text.gsub("NAME", name).gsub("EXPRESSION") { expression } }

    private def expression(depth = 0)
      pick((depth < DEPTH) ? EXPRESSIONS : EXPRESSIONS.first(3)).gsub("%") { expression(depth + 1) }
    end

    # The code with a comment in each place for one, and what those that move say.
    private def commented(code)
      taken = []
      written = code.gsub(%r{^( *)//([+-])\n}) do
        margin, sign = [$1, $2]
        lines = made_up(margin)
        taken << JsComments.said(lines) if sign == "+"
        lines.join
      end
      [written, taken]
    end

    private def made_up(margin)
      said = [*@comment.texts, *(["@param one #{@comment.text}"] if @random.rand(2).zero?)].map { |line| line.gsub("*/", "* /") }
      return ["#{margin}/** #{said.first} */\n"] if said.one?

      ["#{margin}/**\n", *said.map { |line| "#{margin} * #{line}".rstrip.concat("\n") }, "#{margin} */\n"]
    end

    # The declarations without the places for a comment, and with a directive now and
    # then. Yields the line of each place, with what its comment says.
    private def bare(declared, taken)
      number = 0
      declared.each_with_object([]) do |line, left|
        next left << line unless line.strip == "//+"

        yield left.size + 1, taken.fetch(number)
        number += 1
        left << "#{line[/\A */]}#{pick(DIRECTIVES)}\n" if @random.rand(8).zero?
      end.join
    end
  end
end
