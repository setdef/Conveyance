# frozen_string_literal: true

require "json"
require_relative "licensed_work"

# The Rust extension of a gem, and the libraries that are compiled into it.
class RustExtension
  # What Fledge compiles the gems for, by the name of each platform in
  # fledge.kdl.
  TARGETS = {
    "arm64-darwin" => "aarch64-apple-darwin",
    "x86_64-linux" => "x86_64-unknown-linux-gnu",
    "x86_64-linux-musl" => "x86_64-unknown-linux-musl",
    "x64-mingw-ucrt" => "x86_64-pc-windows-gnullvm",
  }.freeze

  # The texts of libraries whose packages have none. usage's is the LICENSE
  # file of https://github.com/jdx/usage at v7.6.0.
  SUPPLIED = { "usage-argv" => "LICENSE-usage.txt", "usage-lib" => "LICENSE-usage.txt" }.freeze

  # Runs Cargo and returns what it prints. Its messages go to standard error, as
  # when it downloads a library that only another platform's build has.
  CARGO = lambda do |*words|
    IO.popen(["cargo", *words], &:read).tap { $?.success? || raise("cargo #{words.join(' ')} failed") }
  end

  def initialize(manifest, cargo: CARGO)
    @manifest = manifest
    @cargo = cargo
  end

  # The libraries that the extension links on any platform, by name. A
  # procedural macro and what only a build script uses run in the compiler, so
  # the extension has no copy of them.
  def libraries
    TARGETS.values.flat_map { |target| linked(target) }.uniq(&:to_s).sort_by(&:to_s)
  end

  private def linked(target)
    metadata = JSON.parse(cargo("metadata", target, "--filter-platform", "--format-version", "1"))
    own = metadata.fetch("resolve").fetch("root")
    packages = metadata.fetch("packages").to_h { |package| [package.values_at("name", "version"), package] }
    tree = cargo("tree", target, "--target", "--edges", "normal,no-proc-macro", "--prefix", "none", "--format", "{p}")
    packages.values_at(*tree.scan(/^(\S+) v(\S+)/).uniq).reject { |package| package.fetch("id") == own }.map { |package| work(package) }
  end

  private def cargo(command, target, flag, *words) = @cargo.call(command, "--locked", "--manifest-path", @manifest, flag, target, *words)

  private def work(package)
    name, version, license, authors, manifest = package.values_at("name", "version", "license", "authors", "manifest_path")
    LicensedWork.new(name:, version:, license:, authors:, folder: File.dirname(manifest), supplied: supplied(name))
  end

  private def supplied(name)
    file = SUPPLIED[name]
    file ? { file => File.read(File.join(__dir__, "notices", file), encoding: Encoding::UTF_8) } : {}
  end
end
