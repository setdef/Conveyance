# frozen_string_literal: true

require_relative "../test_helper"
require "open3"
require "tmpdir"

# Runs exe/conveyance in a process of its own, as a person does.
class ExecutableTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  # RDoc warns about a `:call-seq:` without a blank line after it.
  PROJECT = {
    "lib/a.rb" => "class Till\n  # :call-seq:\n  #   pay(sum)\n  # Pays.\n  def pay = 0\nend\n",
    "sig/a.rbs" => "class Till\n  def pay: () -> Integer\nend\n",
  }.freeze

  def test_standard_error_has_no_warning_of_rdocs
    Dir.mktmpdir do |project|
      PROJECT.each do |file, text|
        FileUtils.mkdir_p(File.join(project, File.dirname(file)))
        File.binwrite(File.join(project, file), text)
      end
      out, err, status = Open3.capture3(RbConfig.ruby, "-I", File.join(ROOT, "lib"), File.join(ROOT, "exe/conveyance"), "check", "rdoc", "--as=markdown", chdir: project)

      assert_equal ["lib/a.rb:2: Till#pay -> sig/a.rbs:2\n", 1], [out, status.exitstatus]
      assert_equal "conveyance: 1 doc comment would move. To move them, run conveyance move rdoc --as=markdown\n", err
    end
  end
end
