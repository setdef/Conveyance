# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby/tools"
require "tmpdir"

class FileChoiceTest < Minitest::Test
  FILES = %w[lib/a.rb lib/sub/b.rb lib/sub/deep/c.rb lib/sub/spec/d.rb lib/test/e.rb lib/test.rb lib/vendor/f.rb sig/a.rbs sig/sub/b.rbs].freeze

  # What Conveyance takes RDoc to read, with `lists` in `.document` files.
  def chosen(lists, options)
    choice = Conveyance::Ruby::FileChoice.new(texts: FILES.to_h { |file| [file, ""] }.merge(lists), exclusion: Conveyance::Ruby::Exclusion.new(pattern: options.exclude))
    FILES.select { |file| choice.include?(file) }
  end

  # What RDoc reads of the same files on disk.
  def read_by_rdoc(lists, options)
    Dir.mktmpdir do |folder|
      FILES.to_h { |file| [file, ""] }.merge(lists).each do |file, text|
        path = File.join(folder, file)
        FileUtils.mkdir_p(File.dirname(path))
        File.write(path, text)
      end
      rdoc = RDoc::RDoc.new
      rdoc.options = options
      read = rdoc.normalized_file_list([folder], true, options.exclude).keys
      # Windows can give the folder a short name, such as RUNNER~1, and
      # Dir.glob, which RDoc calls, puts the long one in its place.
      FILES.select { |file| read.any? { |path| File.identical?(path, File.join(folder, file)) } }
    end
  end

  def assert_chooses(files, lists, **settings)
    options = RDoc::Options.new(settings.transform_keys(&:to_s))

    assert_equal [files.sort] * 2, [chosen(lists, options), read_by_rdoc(lists, options).sort], [lists, settings]
  end

  def test_leaves_out_folders_of_tests
    assert_chooses FILES - ["lib/sub/spec/d.rb", "lib/test/e.rb"], {}
  end

  def test_leaves_out_what_the_settings_exclude
    rest = FILES - ["lib/sub/spec/d.rb", "lib/test/e.rb"]

    assert_chooses rest - ["lib/vendor/f.rb"], {}, exclude: ["lib/v"]
    assert_chooses rest - ["lib/sub/b.rb", "lib/sub/deep/c.rb", "sig/sub/b.rbs"], {}, exclude: ["/sub\\z"]
    assert_chooses ["sig/a.rbs", "sig/sub/b.rbs"], {}, exclude: ["/lib", "\\.md\\z"]
    assert_chooses rest, {}, exclude: [], apply_default_exclude: false
  end

  def test_leaves_out_what_is_excluded_from_the_root_of_the_project
    refute_includes chosen({}, RDoc::Options.new("exclude" => ["\\Alib/a"])), "lib/a.rb"
  end

  def test_leaves_out_what_a_list_does_not_have
    sig = ["sig/a.rbs", "sig/sub/b.rbs"]

    assert_chooses ["lib/a.rb", *sig], { "lib/.document" => "a.rb # and not test.rb\n# sub\n" }
    assert_chooses ["lib/sub/b.rb", "lib/sub/deep/c.rb", *sig], { "lib/.document" => "sub" }
    assert_chooses ["lib/sub/b.rb", "lib/sub/deep/c.rb", "lib/vendor/f.rb", *sig], { "lib/.document" => "*/" }
    assert_chooses ["lib/sub/deep/c.rb", "lib/test/e.rb", *sig], { "lib/.document" => "sub/*/c.rb ./test/e.rb" }
    assert_chooses ["lib/sub/b.rb", "lib/sub/deep/c.rb", *sig], { "lib/.document" => "sub/**/{b,c}.rb" }
    assert_chooses sig, { "lib/.document" => "" }
  end

  def test_reads_the_list_of_every_folder_on_the_way
    assert_chooses ["lib/sub/deep/c.rb"], { ".document" => "lib/sub", "lib/.document" => "a.rb", "lib/sub/.document" => "deep" }
    assert_chooses ["lib/a.rb", "lib/sub/b.rb"], { ".document" => "lib", "lib/.document" => "a.rb sub/b.rb", "lib/sub/.document" => "deep" }
  end

  def test_takes_two_stars_that_end_a_pattern_for_one
    rest = FILES - ["lib/sub/spec/d.rb", "lib/test/e.rb"]

    assert_chooses rest.grep(/^lib/), { ".document" => "lib/**" }
    assert_chooses rest, { "lib/.document" => "**" }
    assert_chooses ["lib/sub/b.rb", "sig/a.rbs"], { ".document" => "**", "lib/.document" => "sub/*.rb", "sig/.document" => "a.rbs" }
    assert_chooses rest - ["lib/sub/b.rb", "lib/sub/deep/c.rb"], { "lib/.document" => "{**.rb,v**}" }
    assert_chooses ["lib/a.rb"], { ".document" => "{**.md,**}", "lib/.document" => "a.rb", "sig/.document" => "" }
    assert_chooses ["lib/sub/b.rb", "sig/a.rbs", "sig/sub/b.rbs"], { "lib/.document" => "sub/**.rb" }
  end

  def test_takes_two_stars_and_a_slash_that_end_a_pattern_for_a_folder_and_those_in_it
    assert_chooses ["lib/sub/b.rb", "lib/sub/deep/c.rb", "sig/a.rbs", "sig/sub/b.rbs"], { "lib/.document" => "sub/**/" }
    assert_chooses ["lib/a.rb", "lib/sub/b.rb", "lib/vendor/f.rb"], { ".document" => "lib/**/", "lib/.document" => "a.rb", "lib/sub/.document" => "b.rb", "lib/sub/deep/.document" => "" }
  end

  def test_reads_what_a_list_has_by_a_path_that_is_not_the_shortest
    assert_chooses ["lib/a.rb", "sig/a.rbs"], { ".document" => "/lib//a.rb /sig//./a.rbs" }
    assert_chooses ["lib/sub/b.rb", "lib/sub/deep/c.rb"], { ".document" => "/lib", "lib/.document" => "//sub//" }
    assert_chooses ["lib/a.rb", "lib/test.rb"], { ".document" => "lib/sub/../a.rb lib/sub", "lib/sub/.document" => "../../lib/test.rb" }
    assert_chooses ["lib/a.rb", "sig/a.rbs", "sig/sub/b.rbs"], { ".document" => "lib", "lib/.document" => "../sig a.rb" }
  end

  def test_leaves_out_what_a_list_has_outside_the_project
    assert_equal ["lib/a.rb"], chosen({ ".document" => "lib/a.rb ../lib/test.rb ../../sig" }, RDoc::Options.new)
  end

  # RDoc itself goes round here until its stack is full.
  def test_reads_a_folder_that_a_list_below_it_has_once
    assert_equal ["lib/a.rb", "sig/a.rbs"], chosen({ "lib/.document" => "a.rb ../sig .", "sig/.document" => "a.rbs ../lib .." }, RDoc::Options.new)
  end

  def test_reads_a_test_that_a_list_has_by_its_own_path
    assert_chooses ["lib/sub/spec/d.rb"], { ".document" => "lib/sub/spec/*.rb lib/test" }
  end

  def test_leaves_out_what_a_list_has_and_the_settings_exclude
    assert_chooses ["lib/sub/b.rb"], { ".document" => "lib/sub/**/*.rb" }, exclude: ["deep", "spec"]
  end
end
