# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"
require "tmpdir"

class ZippedInstallationTest < Minitest::Test
  INSIDE = "node_modules/typescript"

  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @archive = File.join(@folder, "typescript.zip")
  end

  def teardown = FileUtils.remove_entry(@folder)

  def installation = Conveyance::JavaScript::ZippedInstallation.new(folder: Conveyance::JavaScript::ZippedFolder.new(archive: @archive, name: INSIDE))

  def keep(version)
    FileUtils.rm_f(@archive)
    Zip::File.open(@archive, create: true) do |zip|
      { "package.json" => JSON.generate(version:), "lib/typescript.js" => "// é #{version}" }.each do |file, text|
        zip.get_output_stream("#{INSIDE}/#{file}") { |stream| stream.write(text) }
      end
    end
  end

  def test_has_the_library_for_reader_mjs
    refute_path_exists @archive
    refute_predicate installation, :exist?
    keep("6.0.3")

    assert_predicate installation, :exist?
    assert_equal({ folder: File.join(@archive, INSIDE), library: "// é 6.0.3", programs: {} }, installation.facts)
  end

  def refusal(version)
    keep(version)
    assert_raises(Conveyance::Unready) { installation.facts }.message
  end

  def test_says_what_to_do_about_a_version_that_it_cannot_start
    assert_operator refusal("4.8.4"), :start_with?, "TypeScript 4.8.4 is in #{@archive}, and Conveyance can't use that version. "
    assert_equal "Yarn keeps TypeScript 7.1.2 in #{@archive}, and it can't run from a zip file. Run yarn unplug --all typescript", refusal("7.1.2")
  end

  def test_a_path_with_a_line_end_leads_into_no_zip_file
    keep("6.0.3")

    ["gone\n#{@archive}/#{INSIDE}", "#{@archive}/#{INSIDE}\ngone"].each do |path|
      assert_nil Conveyance::JavaScript::ZippedFolder.at(path), path
    end
  end

  def test_a_path_leads_into_a_zip_file_that_is_there
    path = File.join(@archive, INSIDE)

    assert_nil Conveyance::JavaScript::ZippedFolder.at(path)
    keep("6.0.3")

    assert_equal installation.folder, Conveyance::JavaScript::ZippedFolder.at(path)
    assert_nil Conveyance::JavaScript::ZippedFolder.at(@archive)
  end
end
