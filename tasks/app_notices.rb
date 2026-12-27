# frozen_string_literal: true

require "bundler"
require_relative "app_check"
require_relative "runtime_notices"

# The notices in an app that a person installed, held against what the app's
# files say is in it: the gems in its folders, and what compilers left in the
# files that they compiled. That needs neither Cargo nor the repository's word.
#
# tasks/check_app.rb runs this file too, so it keeps to Ruby 3.2 and the
# standard library.
class AppNotices
  # The folder of Cargo's that a Rust library was compiled in.
  LIBRARY = %r{[\\/]registry[\\/]src[\\/][^\\/\0]+[\\/]([\w-]+?)-(\d+\.\d+\.\d+[\w.+-]*)[\\/]}n

  # The compiler whose standard library the file has.
  RUST = %r{[\\/]rustc[\\/](\h{40})[\\/]}n

  # What code that a compiler adds leaves in a file, and the heading that its
  # license has in the notices of the app's Ruby.
  COMPILERS = {
    "GCC: (" => ["GCC's runtime library", "=== licenses/GCC-exception-3.1.txt"],
    "libunwind: " => ["LLVM's libunwind", "=== llvm/LICENSE.TXT"],
    "Mingw-w64 runtime failure" => ["MinGW-w64's runtime", "=== mingw-w64/COPYING.MinGW-w64-runtime.txt"],
  }.freeze

  # +app+ is the folder that has the app's program.
  def initialize(app)
    @app = app
  end

  # Raises AppCheck::Failure, which names each work whose notices the app lacks.
  def check
    raise AppCheck::Failure, "no Rust library left its name in the app's files, so nothing shows whether its notices are complete" if libraries.empty?
    return if missing.empty?

    raise AppCheck::Failure, "it lacks the notices of #{missing.join('; ')}. For a gem or a Rust library, run bundle exec rake notices:write, and commit what it writes."
  end

  private def missing = @missing ||= [*gems, *libraries, *rust].reject { |work| listed.include?(work) } + compilers

  # The gems that the app's Ruby doesn't come with.
  private def gems
    installed = files("specifications/*.gemspec").map { |path| File.basename(path, ".gemspec")[/\A(.+?)-(\d[^-]*)/] && [$1, $2] }
    (installed + git_gems).uniq.reject { |name, version| runtime.gem?(name, version) }.map { |gem| gem.join(" ") }
  end

  # Bundler gives a gem from Git no specification in the app's folders.
  private def git_gems
    lock = Bundler::LockfileParser.new(File.read(File.join(@app, "app", "Gemfile.lock"), encoding: Encoding::UTF_8))
    lock.specs.select { |spec| spec.source.is_a?(Bundler::Source::Git) }.map { |spec| [spec.name, spec.version.to_s] }
  end

  private def libraries = @libraries ||= left(LIBRARY).map { |library| library.join(" ") }

  private def rust = left(RUST).map { |(commit)| "Rust's standard library, commit #{commit}" }

  private def compilers
    texts = %w[NOTICES.txt outfit/NOTICES.txt].flat_map { |name| lines(File.join(@app, "notices", name)) }
    COMPILERS.filter_map { |mark, (name, heading)| name if compiled.any? { |bytes| bytes.include?(mark) } && !texts.include?(heading) }
  end

  # What +pattern+ finds in the compiled files.
  private def left(pattern) = compiled.flat_map { |bytes| bytes.scan(pattern) }.uniq.sort

  private def compiled = @compiled ||= files("**/*.{so,bundle}").map { |path| File.binread(path) }

  private def files(pattern) = Dir[File.join(@app, "{,ruby/}lib/ruby/gems/*", pattern)]

  private def runtime = @runtime ||= RuntimeNotices.new(File.join(@app, "notices", "outfit"))

  # What the notices that this project adds are for. Those of Rust's library are
  # a file of their own.
  private def listed
    @listed ||= begin
      folder = File.join(@app, "app", "notices")
      works = lines(File.join(folder, "LICENSE-DEPENDENCIES.txt")).map(&:strip)
      File.file?(File.join(folder, "LICENSE-RUST.html")) ? works : works - rust
    end
  end

  private def lines(path) = File.file?(path) ? File.readlines(path, chomp: true, encoding: Encoding::UTF_8) : []
end
