# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby/tools"
require "tmpdir"

# Conveyance gives RDoc's parsers the text itself, so it has to treat the top of a
# file as RDoc does before that. These compare the two.
class RdocSourceTest < Minitest::Test
  # Each is a first line that RDoc or Ruby reads, or a line that only looks like one.
  FIRST = [
    "",
    "#!/usr/bin/env ruby\n",
    "# encoding: utf-8\n",
    "# -*- frozen_string_literal: true -*-\n",
    "# -*- frozen-string-literal: true; coding: utf-8 -*-\n",
    "# -*- mode: ruby -*-\n",
    "\uFEFF# -*- mode: ruby -*-\n",
    "#!/usr/bin/env ruby\n# -*- mode: ruby -*-\n",
    "# In -*- a -*- sentence.\n",
    "require \"till\" # -*- ruby -*-\n",
  ].freeze

  SECOND = ["", "# frozen_string_literal: true\n\n", "# typed: true\n\n", "# -*- warn_indent: true -*-\n\n"].freeze

  # A markup has no effect, or is the format of the comments, or names a parser.
  MARKUP = ["", "# :markup: markdown\n\n", "# :markup: rd\n\n", "# :markup: ruby\n\n"].freeze

  # What RDoc says of Till when it reads `text` from the disk.
  def read_from_disk(name, text)
    Dir.mktmpdir do |folder|
      path = File.join(folder, name)
      File.binwrite(path, text)
      rdoc = RDoc::RDoc.new
      rdoc.options = RDoc::Options.new.tap { |options| options.root = Pathname(folder) }
      store = rdoc.instance_variable_set(:@store, RDoc::Store.new(rdoc.options))
      rdoc.instance_variable_set(:@stats, RDoc::Stats.new(store, 1, 0))
      rdoc.parse_file(path)
      described(store)
    end
  end

  def read_by_conveyance(source)
    store = RDoc::Store.new(RDoc::Options.new)
    source.document_in(store)
    described(store)
  end

  # Its description and how many comments it has, or nothing when it isn't there.
  def described(store) = [store.find_class_named("Till")].compact.flat_map { |till| [till.description, till.comment_location.values.flatten.size] }

  def test_reads_the_top_of_a_ruby_file_as_rdoc_does
    # Lines that Conveyance hides from RDoc, because RDoc would print them.
    hidden = ["# typed: true\n\n", "# -*- warn_indent: true -*-\n\n"]
    FIRST.product(SECOND, MARKUP) do |first, second, markup|
      text = "#{first}#{second}#{markup}# Pays [`it`](https://example.com) *now*.\nclass Till\nend\n"

      assert_equal read_from_disk("till.rb", text), read_by_conveyance(Conveyance::Ruby::RubyText.new("till.rb", text)), text unless hidden.include?(second) && markup.empty?
    end
  end

  def test_reads_the_top_of_a_signature_file_as_rdoc_does
    ["", "# -*- mode: rbs -*-\n", "# In -*- a -*- sentence.\n#\n", "# -*- mode: rbs -*-\n\n# frozen_string_literal: true\n#\n"].each do |top|
      text = "#{top}# Pays `it`.\nclass Till\nend\n"

      assert_equal read_from_disk("till.rbs", text), read_by_conveyance(Conveyance::Ruby::RbsText.new(file: "till.rbs", text:)), text
    end
  end

  # RDoc warns when it looks for a file that isn't there.
  def test_looks_for_no_file_that_a_comment_includes
    lines = ["# :include: gone.txt\n", "#\f:include: gone.txt\n", "##:INCLUDE: gone.txt\n", "=begin\n\v:include: gone.txt\n=end\n"]
    texts = lines.map { |line| "x = 1\n#{line}class Till\nend\n" } + ["class Till # :include: gone.txt\n  def pay = 1 # :Include: gone.txt\nend\n"]

    texts.each { |text| assert_silent { read_by_conveyance(Conveyance::Ruby::RubyText.new("till.rb", text)) } }
    assert_match(/:include: gone\.txt/, read_by_conveyance(Conveyance::Ruby::RubyText.new("till.rb", texts.fetch(1))).first)
  end

  def test_documents_nothing_in_a_signature_file_that_rdoc_reads_as_another_language
    assert_empty read_by_conveyance(Conveyance::Ruby::RbsText.new(file: "till.rbs", text: "# In markup: rd.\nclass Till\nend\n"))
  end
end
