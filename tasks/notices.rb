# frozen_string_literal: true

# The files in notices/, which Fledge puts in every app with the rest of the
# repository: the notices of what the app has besides its Ruby. The app's Ruby
# comes with its own.
class Notices
  DEPENDENCIES = "LICENSE-DEPENDENCIES.txt"
  RUST = "LICENSE-RUST.html"

  # +gems+ has each LicensedWork that is a gem, +libraries+ those compiled into
  # each gem that has a Rust extension, by the gem's name, and +rust+ is the
  # RustLibrary.
  def initialize(gems:, libraries:, rust:)
    @gems = gems
    @libraries = libraries
    @rust = rust
  end

  # What a person has to settle before the app can have the notices.
  def problems = works.flat_map(&:problems)

  # The text of each file by its name.
  def files = { DEPENDENCIES => dependencies, RUST => @rust.notices }

  # The names of the files in +folder+ that differ from these.
  def stale(folder)
    files.reject { |name, text| File.file?(File.join(folder, name)) && File.binread(File.join(folder, name)) == text.b }.keys
  end

  def write(folder) = files.each { |name, text| File.binwrite(File.join(folder, name), text) }

  private def works = [*@gems, *@libraries.values.flatten].uniq(&:to_s)

  private def dependencies = [introduction, gems, *libraries, texts].join("\n")

  private def introduction
    <<~TEXT
      THE WORK OF OTHERS IN CONVEYANCE'S APP

      The app that people install has a copy of each work below. Conveyance's own
      code and documentation are setdef's, and their licenses are in ../LICENSES.

      - Gems, and the Rust libraries that are compiled into them: this file, with
        the notices and the license of each.
      - The standard library of Rust #{@rust.version}, which is compiled into them too:
        #{RUST}, beside this file, which has Rust's own notices for it.
        #{@rust}
      - Ruby, the gems and libraries that come with it, and the program that starts
        the app: ../../notices/NOTICES.txt and ../../notices/outfit/NOTICES.txt, in
        an app that you installed. They also have the licenses of what a compiler
        adds to the files it compiles: GCC's runtime library on Linux and Windows,
        and LLVM's and MinGW-w64's on Windows.

      `bundle exec rake notices:write` writes this file.

    TEXT
  end

  private def gems = section("GEMS", @gems)

  private def libraries = @libraries.map { |gem, works| section("RUST LIBRARIES COMPILED INTO #{gem}", works) }

  private def section(title, works) = "#{title}\n\n#{works.map { |work| entry(work) }.join("\n")}\n"

  private def entry(work)
    lines = ["License: #{work.license}"]
    lines << "Authors: #{work.authors.join(', ')}" unless work.authors.empty?
    lines += work.texts.values.map { |text| "Text: #{first_places.fetch(text)}" }
    "#{work}\n#{lines.map { |line| "  #{line}\n" }.join}"
  end

  # Many works have the same text of a license, so each text is here once, under
  # the first work that has it.
  private def first_places
    @first_places ||= works.flat_map { |work| work.texts.map { |path, text| [text, "#{path} of #{work}"] } }.reverse.to_h
  end

  private def texts = "TEXTS\n#{first_places.sort_by(&:last).map { |text, place| "\n=== #{place}\n\n#{text.strip}\n" }.join}"
end
