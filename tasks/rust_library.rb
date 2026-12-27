# frozen_string_literal: true

# Rust's standard library, which every Rust extension has code of, as the
# toolchain that compiles the gems has it.
class RustLibrary
  # Runs rustc and returns what it prints.
  RUSTC = lambda do |*words|
    IO.popen(["rustc", *words], &:read).tap { $?.success? || raise("rustc #{words.join(' ')} failed") }
  end

  def initialize(rustc: RUSTC)
    @rustc = rustc
  end

  def version = about("release")

  # The compiler leaves its commit in each file that has code of the library.
  def to_s = "Rust's standard library, commit #{about('commit-hash')}"

  # Rust's own notices for the library, the same file on every system.
  def notices
    File.read(File.join(@rustc.call("--print", "sysroot").chomp, "share", "doc", "rust", "COPYRIGHT-library.html"), encoding: Encoding::UTF_8)
  end

  private def about(field) = (@about ||= @rustc.call("--version", "--verbose"))[/^#{field}: (.+)$/, 1]
end
