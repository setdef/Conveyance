# frozen_string_literal: true

require_relative "../test_helper"
require "fileutils"
require "tmpdir"
require_relative "../../tasks/licensed_work"

class LicensedWorkTest < Minitest::Test
  def test_has_the_text_of_each_license_and_notice_in_its_folder
    files = { "LICENSE-MIT" => "a", "NOTICE.md" => "b", "COPYING" => "c", "LICENSES/ISC.txt" => "d", "src/tables/LICENSE-UNICODE" => "e" }
    others = { "README.md" => "x", "src/license.rs" => "x", "tests/LICENSE" => "x", "target/release/LICENSE" => "x" }

    work(files: files.merge(others)) { |work| assert_equal files, work.texts }
  end

  def test_reads_lines_that_end_as_on_windows
    work(files: { "LICENSE" => "a\r\nb\r\n" }) { |work| assert_equal({ "LICENSE" => "a\nb\n" }, work.texts) }
  end

  def test_takes_a_license_with_a_choice_that_the_project_can_pass_on
    ["MIT", "Unlicense OR MIT", "GPL-3.0/MIT", "(MIT OR ISC) AND Apache-2.0", "MIT, Apache-2.0"].each do |license|
      work(license:) { |work| assert_empty work.problems, license }
    end
  end

  def test_leaves_every_other_license_to_the_maintainer
    ["GPL-3.0", "MPL-2.0 OR GPL-3.0", "MIT AND MPL-2.0", "MIT OR (Apache-2.0 AND GPL-3.0)", "MIT, GPL-2.0-only", "", nil].each do |license|
      work(license:) do |work|
        assert_equal ["x 1.0.0 has the license #{license.inspect}, which isn't one that this project is known to be able to pass on. Ask the maintainer."], work.problems
      end
    end
  end

  def test_a_work_with_a_notice_alone_lacks_its_license_until_someone_supplies_it
    notice = { "NOTICE" => "a" }
    work(files: notice) { |work| assert_match(/\Ax 1\.0\.0 has no license text in its package\./, work.problems.fetch(0)) }

    work(files: notice, supplied: { "LICENSE-x.txt" => "b" }) do |work|
      assert_empty work.problems
      assert_equal({ "NOTICE" => "a", "LICENSE-x.txt" => "b" }, work.texts)
    end
  end

  def test_the_license_of_what_a_work_copied_is_not_its_own
    work(files: { "third-party/LICENSE" => "a" }) { |work| assert_match(/ has no license text in its package\./, work.problems.fetch(0)) }
  end

  def test_a_supplied_license_gives_way_to_the_one_in_the_package
    work(supplied: { "LICENSE-x.txt" => "b" }) { |work| assert_equal({ "LICENSE" => "a" }, work.texts) }
  end

  private def work(license: "MIT", files: { "LICENSE" => "a" }, supplied: {})
    Dir.mktmpdir do |folder|
      files.each do |path, text|
        FileUtils.mkdir_p(File.dirname(File.join(folder, path)))
        File.binwrite(File.join(folder, path), text)
      end
      yield LicensedWork.new(name: "x", version: "1.0.0", license:, authors: ["Ann"], folder:, supplied:)
    end
  end
end
