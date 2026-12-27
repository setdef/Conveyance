# frozen_string_literal: true

require_relative "../test_helper"
require "fileutils"
require "tmpdir"
require_relative "../../tasks/rust_library"

class RustLibraryTest < Minitest::Test
  def test_is_the_one_of_the_compiler_with_its_notices
    Dir.mktmpdir do |root|
      docs = File.join(root, "share", "doc", "rust")
      FileUtils.mkdir_p(docs)
      File.write(File.join(docs, "COPYRIGHT-library.html"), "<html>")
      about = "rustc 1.2.3 (abc 2026-01-01)\ncommit-hash: abcdef\nrelease: 1.2.3\n"
      library = RustLibrary.new(rustc: -> (*words) { (words == %w[--print sysroot]) ? "#{root}\n" : about })

      assert_equal ["1.2.3", "Rust's standard library, commit abcdef", "<html>"], [library.version, library.to_s, library.notices]
    end
  end
end
