# frozen_string_literal: true

# A gem or a Rust library that the app has a copy of, and the license and
# copyright notices that its author put in its folder.
class LicensedWork
  # The licenses that this project can pass on, by their SPDX identifiers: they
  # ask only that the notices stay with the copy. Each other license is a
  # question for the maintainer, who decides what the app may contain.
  ACCEPTED = %w[Apache-2.0 BSD-2-Clause MIT].freeze

  NOTICE_FILE = %r{(?:\A|/)(?:LICENSES/[^/]+|(?:LICEN[CS]E|UNLICENSE|COPYING|COPYRIGHT|NOTICE)[^/]*)\z}i

  # A file such as license.rs is code.
  CODE = /\.(?:rs|rb|rbs|c|h|js|json|toml|ya?ml)\z/i

  # Folders with files that aren't in the app, or that a compiler wrote.
  LEFT_OUT = %w[target test tests examples benches fuzz].freeze

  attr_reader :name, :version, :license, :authors

  # +license+ is an SPDX expression, or Cargo's older form with a slash, and
  # +supplied+ has the texts to use when the folder has none, by file name.
  def initialize(name:, version:, license:, authors:, folder:, supplied: {})
    @name = name
    @version = version
    @license = license
    @authors = authors
    @folder = folder
    @supplied = supplied
  end

  def to_s = "#{name} #{version}"

  # Each text by the path of its file.
  def texts
    @texts ||= license?(own_texts) ? own_texts : own_texts.merge(@supplied)
  end

  # What keeps the app from having this work, in words that name it.
  def problems
    found = []
    found << "#{self} has the license #{license.inspect}, which isn't one that this project is known to be able to pass on. Ask the maintainer." unless accepted?
    found << "#{self} has no license text in its package. Add the text of its author's repository to tasks/notices/, and list it in tasks/rust_extension.rb." unless license?(texts)
    found
  end

  # Whether the work's own license is there. A NOTICE file can name it without
  # its text, and a file in another folder is for what the work copied.
  private def license?(texts) = texts.keys.any? { |path| path.match?(%r{\A(?:LICENSES/|(?!NOTICE)[^/]+\z)}i) }

  # Splitting at each AND reads some expressions with parentheses as stricter
  # than they are, and none as looser.
  private def accepted?
    terms = license.to_s.delete("()").split(/\s+AND\s+|,\s*/).map { |term| term.split(%r{\s+OR\s+|/}) }
    !terms.empty? && terms.all? { |choices| choices.intersect?(ACCEPTED) }
  end

  private def own_texts
    @own_texts ||= Dir.glob("**/*", base: @folder).sort.select { |path| notice?(path) }.to_h { |path| [path, read(path)] }
  end

  private def notice?(path)
    return false if path.split("/").intersect?(LEFT_OUT) || CODE.match?(path)

    NOTICE_FILE.match?(path) && File.file?(File.join(@folder, path))
  end

  private def read(path) = File.read(File.join(@folder, path), encoding: Encoding::UTF_8).scrub.gsub("\r\n", "\n")
end
