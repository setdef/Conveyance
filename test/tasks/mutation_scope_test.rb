# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/mutation_scope"
require "tmpdir"

class MutationScopeTest < Minitest::Test
  PRICE_TEST = <<~RUBY
    require "minitest/autorun"
    require "shop"

    class PriceTest < Minitest::Test
      def test_price
        assert_equal 1, Price.new.cents
        assert Price.new
      end
    end
  RUBY

  # A repository whose HEAD is trunk, which each test gets a copy of, since
  # making one takes several git processes.
  def self.shop = @shop ||= Dir.mktmpdir.tap { make_shop(it) }

  def self.make_shop(root)
    write(root, "lib/shop.rb", %(require "price"\nrequire "tax"\n))
    write(root, "lib/price.rb", "class Price\n  def cents = 1\nend\n")
    write(root, "lib/tax.rb", "class Tax\n  def rate = 2\nend\n")
    write(root, "test/price_test.rb", PRICE_TEST)
    write(root, "sig/price.rbs", "class Price\nend\n")
    git(root, "init", "--quiet", "--initial-branch=trunk")
    commit(root)
    git(root, "update-ref", "refs/remotes/origin/trunk", "HEAD")
    Minitest.after_run { FileUtils.remove_entry(root) }
  end

  def self.write(root, path, text)
    file = File.join(root, path)
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, text)
  end

  def self.commit(root)
    git(root, "add", "--all")
    git(root, "-c", "user.name=Test", "-c", "user.email=test@example.invalid", "commit", "--quiet", "--no-gpg-sign", "-m", "Shop")
  end

  def self.git(root, *arguments)
    system(MutationScope.environment, "git", *arguments, chdir: root) || raise("git #{arguments.first} failed")
  end

  def setup
    @root = Dir.mktmpdir
    FileUtils.cp_r("#{self.class.shop}/.", @root)
  end

  def teardown = FileUtils.remove_entry(@root)

  def test_a_change_to_documentation_and_signatures_needs_no_file
    write("README.md", "# Shop\n")
    write("sig/price.rbs", "")

    assert_empty scope
  end

  def test_a_changed_file_of_lib_is_in_scope_whether_committed_or_untracked
    write("lib/price.rb", "class Price\n  def cents = 3\nend\n")
    self.class.commit(@root)
    write("lib/fee.rb", "")

    assert_equal %w[lib/fee.rb lib/price.rb], scope
  end

  def test_a_deleted_file_of_lib_is_left_out
    File.delete(File.join(@root, "lib/tax.rb"))

    assert_empty scope
  end

  def test_lines_added_to_a_test_put_nothing_in_scope
    write("test/price_test.rb", "#{PRICE_TEST}# more\n")

    assert_empty scope
  end

  def test_a_test_that_lost_lines_puts_the_files_that_it_ran_in_scope
    write("test/price_test.rb", PRICE_TEST.sub("    assert Price.new\n", ""))

    assert_equal %w[lib/price.rb], scope
  end

  def test_a_deleted_test_puts_the_files_that_it_ran_in_scope
    File.delete(File.join(@root, "test/price_test.rb"))

    assert_equal %w[lib/price.rb], scope
  end

  def test_a_change_that_can_affect_every_test_is_named_and_left_to_ci
    write("Gemfile.lock", "")
    write("lib/price.rb", "class Price\n  def cents = 3\nend\n")
    write("test/test_helper.rb", "")

    assert_equal [%w[lib/price.rb], <<~TEXT], scope_and_words
      rake mutation: verifying lib/price.rb. CI verifies every other file of lib/.
      Gemfile.lock changed, which can affect every test.
      test/test_helper.rb changed, which can affect every test.
      To verify every file now, run: bundle exec rake mutation CI=true
    TEXT
  end

  def test_a_change_to_what_no_mutation_test_reads_selects_nothing
    write("tasks/quality.rake", "")
    write("test/tasks/quality_test.rb", "")

    assert_equal [[], <<~TEXT], scope_and_words
      rake mutation: skipped. Your change since origin/trunk selects no file of lib/, so CI verifies them all.
      To verify every file now, run: bundle exec rake mutation CI=true
    TEXT
  end

  def test_every_file_is_needed_when_a_test_of_the_base_no_longer_loads
    commit_to_trunk("test/price_test.rb", %(require "gone"\n#{PRICE_TEST}))
    File.delete(File.join(@root, "test/price_test.rb"))

    assert_nil scope
  end

  # A test that fails stops short of some of what it guards.
  def test_every_file_is_needed_when_a_test_of_the_base_fails
    commit_to_trunk("test/price_test.rb", PRICE_TEST.sub("assert_equal 1", "assert_equal 2"))
    File.delete(File.join(@root, "test/price_test.rb"))

    assert_nil scope
  end

  def test_an_assertion_edited_along_with_the_code_needs_only_what_it_ran
    write("lib/price.rb", "class Price\n  def cents = 3\nend\n")
    write("test/price_test.rb", PRICE_TEST.sub("assert_equal 1", "assert_equal 3"))

    assert_equal %w[lib/price.rb], scope
  end

  def test_a_weakened_test_puts_in_scope_what_it_ran_with_the_code_of_the_base
    commit_to_trunk("lib/price.rb", "class Price\n  def cents = Tax.new.rate - 1\nend\n")
    write("lib/price.rb", "class Price\n  def cents = 1\nend\n")
    write("test/price_test.rb", PRICE_TEST.sub("    assert Price.new\n", ""))

    assert_equal %w[lib/price.rb lib/tax.rb], scope
  end

  # Git sets such variables for a hook, and the gate runs in one.
  def test_git_variables_of_another_repository_are_ignored
    write("lib/fee.rb", "")
    before = ENV.fetch("GIT_DIR", nil)
    ENV["GIT_DIR"] = File.join(@root, "elsewhere")

    assert_equal %w[lib/fee.rb], scope
  ensure
    ENV["GIT_DIR"] = before
  end

  def test_every_file_is_needed_without_a_trunk_to_compare_with
    self.class.git(@root, "update-ref", "-d", "refs/remotes/origin/trunk")

    assert_nil scope
  end

  private def scope = scope_and_words.first

  # The answer, and what is said on standard error.
  private def scope_and_words
    files = nil
    _out, words = capture_subprocess_io { files = MutationScope.new(@root).files }
    [files, words]
  end

  private def write(path, text) = self.class.write(@root, path, text)

  private def commit_to_trunk(path, text)
    write(path, text)
    self.class.commit(@root)
    self.class.git(@root, "update-ref", "refs/remotes/origin/trunk", "HEAD")
  end
end
