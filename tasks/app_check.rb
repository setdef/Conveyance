# frozen_string_literal: true

require "open3"
require "tmpdir"

# Uses an app the way a person would, on projects of its own, and raises
# Failure at the first thing that issues #2 and #5 don't ask for.
#
# tasks/check_app.rb runs this file on whichever Ruby a computer has, such
# as a CI runner's, so it keeps to Ruby 3.2 and the standard library.
class AppCheck
  class Failure < StandardError; end

  # Runs a command in a project's root. +options+ are Process.spawn's.
  class Run
    attr_reader :command

    def initialize(command, environment: {}, **options)
      @command = command
      @environment = environment
      @options = options
    end

    def call(root, *words)
      out, err, status = Open3.capture3(@environment, *@command, *words, chdir: root, **@options)
      [out, err, status.exitstatus]
    end
  end

  # Each file of a project whose comments are in RDoc's markup, as it is before
  # the move and after it.
  PROJECT = {
    "lib/shop/invoice.rb" => [<<~BEFORE, <<~AFTER],
      # frozen_string_literal: true

      module Shop
        # What a customer owes.
        class Invoice
          # The total, in +cents+:
          #
          # * each line's price
          # * less the discount
          def total
            # An empty invoice owes nothing.
            0
          end
        end
      end
    BEFORE
      # frozen_string_literal: true

      module Shop
        class Invoice
          def total
            # An empty invoice owes nothing.
            0
          end
        end
      end
    AFTER
    "sig/shop/invoice.rbs" => [<<~BEFORE, <<~AFTER],
      module Shop
        class Invoice
          def total: () -> Integer
        end
      end
    BEFORE
      module Shop
        # What a customer owes.
        class Invoice
          # The total, in `cents`:
          #
          # * each line's price
          # * less the discount
          def total: () -> Integer
        end
      end
    AFTER
  }.freeze

  MOVES = <<~LINES
    lib/shop/invoice.rb:4: Shop::Invoice -> sig/shop/invoice.rbs:2
    lib/shop/invoice.rb:6: Shop::Invoice#total -> sig/shop/invoice.rbs:3
  LINES

  WOULD_MOVE = "conveyance: 2 doc comments would move\n"

  # What each command moves, and how.
  COMMENTS = %w[rdoc --as=markdown].freeze

  # The same in a project's settings file, as `init` writes it.
  SETTINGS = { ".config/conveyance/config.kdl" => "move { rdoc as=markdown }\n" }.freeze

  WROTE = "conveyance: wrote .config/conveyance/config.kdl:\nmove { rdoc as=markdown }\n"

  UNANSWERED = "conveyance: wrote no settings file. Say what moves and how: conveyance init rdoc --as=markdown, for pages that RDoc builds, or with --as=written, for pages that YARD builds. For JSDoc comments: conveyance init jsdoc. For Doxygen comments: conveyance init doxygen. For several, such as RDoc and JSDoc: conveyance init rdoc jsdoc --as rdoc=markdown\n"

  # Words that a shell or a wrapper of a command can change on their way to the
  # app. Each is a path that isn't there, and the message about it repeats what
  # the app got.
  WORDS = ["two words", "100%", "%PATH%", "$HOME", "it's", 'a"b', "a&b", "a|b", "a^b", "<c>", "*.rb", "a;b,c=d", "(e)", "!f!", "g\\h"].freeze

  # Methods whose move lines, about 250 bytes each, fill more than any pipe
  # holds before a writer has to wait: 64 KiB on Linux and macOS.
  LONG_NAMES = (1..1000).map { |number| "total_#{number}_#{'x' * 200}" }.freeze

  # +app+ and +stop+ take a project's root and the words of a command line, and
  # return standard output, standard error, and how the app ended: its exit
  # status, or the name of the signal that ended it. +stop+ presses Ctrl-C
  # while the app is printing, and +interrupted+ is how that ends an app on
  # this system. +ruby+ is the RUBY_DESCRIPTION of the Ruby that the app has to
  # run on, +help+ what --help has to print, and +words+ those of WORDS that the
  # app has to get as they are.
  def initialize(app:, stop:, interrupted:, version:, ruby:, help:, words:)
    @help = help
    @words = words
    @app = app
    @stop = stop
    @interrupted = interrupted
    @version = version
    @ruby = ruby
  end

  def call
    reports_its_version
    prints_its_help
    lists_and_moves(*COMMENTS)
    lists_and_moves { |root| writes_the_settings(root) }
    takes_words_as_they_are
    stops_at_ctrl_c
  end

  private def reports_its_version
    in_project(before) do |root|
      expect_run("--version", root, ["--version"], ["conveyance #{@version}\n#{@ruby}\n", "", 0])
    end
  end

  private def prints_its_help
    in_project({}) { |root| expect_run("--help", root, ["--help"], [@help, "", 0]) }
  end

  private def takes_words_as_they_are
    in_project(before) do |root|
      @words.each do |word|
        refusal = "conveyance: --only can't find #{word}: No such file or directory\n"
        expect_run("the word #{word}", root, ["check", *COMMENTS, "--only", word], ["", refusal, 2])
      end
    end
  end

  private def writes_the_settings(root)
    # Nobody is there to answer, since the app's input isn't a terminal.
    expect_run("init without an answer", root, ["init"], ["", UNANSWERED, 2])
    expect_run("init", root, ["init", *COMMENTS], ["", WROTE, 0], changes: SETTINGS)
  end

  private def lists_and_moves(*words)
    in_project(before) do |root|
      yield root if block_given?
      expect_run("a check", root, ["check", *words], [MOVES, WOULD_MOVE, 1])
      lists_one_file(root, *words)
      moved = PROJECT.transform_values(&:last)
      expect_run("a move", root, ["move", *words], [MOVES, "conveyance: moved 2 doc comments\n", 0], changes: moved)
    end
  end

  # As a commit hook does, with the names of the files.
  private def lists_one_file(root, *words)
    only = ["check", *words, "--only", "sig/shop/invoice.rbs"]
    expect_run("a check of one file", root, only, [MOVES, WOULD_MOVE, 1])
  end

  # With nobody reading its output, the app is still printing when Ctrl-C
  # arrives, however fast the computer is.
  private def stops_at_ctrl_c
    in_project(long_project) do |root|
      files = files_in(root)
      _out, err, ending = @stop.call(root, "check", *COMMENTS)
      expect("Ctrl-C", [err, ending], ["conveyance: stopping\n", @interrupted])
      expect_files("Ctrl-C", root, files)
    end
  end

  private def before = PROJECT.transform_values(&:first)

  private def long_project
    methods = LONG_NAMES.map { |name| "  # Adds up.\n  def #{name} = 0\n" }.join
    signatures = LONG_NAMES.map { |name| "  def #{name}: () -> Integer\n" }.join
    { "lib/ledger.rb" => "class Ledger\n#{methods}end\n", "sig/ledger.rbs" => "class Ledger\n#{signatures}end\n" }
  end

  private def in_project(files)
    Dir.mktmpdir do |root|
      files.each do |path, text|
        folders = File.dirname(path).split("/")
        folders.each_index do |index|
          folder = File.join(root, *folders[0..index])
          Dir.mkdir(folder) unless File.directory?(folder)
        end
        File.binwrite(File.join(root, path), text)
      end
      yield root
    end
  end

  private def expect(what, actual, expected)
    return if actual == expected

    raise Failure, "#{what}: expected\n#{expected.inspect}\nbut got\n#{actual.inspect}"
  end

  # Runs the app in the project at +root+, and holds it to its +answer+ and to
  # +changes+, the files that the command writes. A file that it writes beside
  # them fails it too.
  private def expect_run(what, root, words, answer, changes: {})
    files = files_in(root).merge(changes.transform_values(&:b))
    expect(what, @app.call(root, *words), answer)
    expect_files(what, root, files)
  end

  # The names are compared apart from the texts, so that a failure doesn't
  # print every file of a large project.
  private def expect_files(what, root, files)
    actual = files_in(root)
    expect("#{what}: the project's files", actual.keys.sort, files.keys.sort)
    files.each { |path, text| expect("#{what}: #{path}", actual[path], text) }
  end

  # Hidden files too, which an app's scratch file is likely to be.
  private def files_in(root)
    paths = Dir.glob("**/*", File::FNM_DOTMATCH, base: root).reject { |path| File.directory?(File.join(root, path)) }
    paths.to_h { |path| [path, File.binread(File.join(root, path))] }
  end
end
