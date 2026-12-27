# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../new_texts"
require "conveyance/ruby/tools"

# The notices below are examples. REUSE-IgnoreStart
class TextAboveTest < Minitest::Test
  include NewTexts

  SIG = "class Till\n  def pay: () -> Integer\nend\n"

  # The Ruby file once the comment below `above` has moved.
  def moved(above)
    sources = Conveyance::Sources.new("lib/shop.rb" => "#{above}# Pays.\nclass Till\nend\n", "sig/shop.rbs" => SIG)
    new_texts(Conveyance::Plan.new(Conveyance::Ruby::Kind.new.language("markdown", nil), sources, left: NOTHING_LEFT)).fetch("lib/shop.rb").delete_prefix(above)
  end

  # What RDoc says the class is, when it reads the file as it is on disk.
  def documentation(lib)
    options = RDoc::Options.new
    store = RDoc::Store.new(options)
    RDoc::Parser::Ruby.new(store.add_file("lib/shop.rb"), lib, options, RDoc::Stats.new(store, 1)).scan
    store.find_class_named("Till").description
  end

  def assert_separated(above)
    assert_equal "#--\nclass Till\nend\n", moved(above)
    refute_empty documentation("#{above}class Till\nend\n")
    assert_empty documentation(above + moved(above))
  end

  def assert_nothing_left(above)
    assert_equal "class Till\nend\n", moved(above)
    assert_empty documentation(above + moved(above))
  end

  def test_leaves_an_empty_comment_below_one_that_rdoc_would_take_for_the_documentation
    assert_separated "# SPDX-License-Identifier: MIT\n\n"
    assert_separated "# Copyright 2026 A\n#\n# MIT licensed.\n\n\n"
    assert_separated "# typed: true\n\n"
    assert_separated "# Money.\n#\n\n"
    assert_separated "LIMIT = 5\n\n#--\n# Money.\n#++\n# Tills.\n \n"
    assert_separated "  #--\n  # Money.\n  #++\n  # Tills.\n\n"
    assert_separated "# ... #--\n# Tills.\n\n"
    assert_separated "=begin\nTills.\n=end\n\n"
  end

  def test_leaves_nothing_below_a_comment_that_rdoc_does_not_print
    assert_nothing_left "# frozen_string_literal: true\n\n"
    assert_nothing_left "#!/usr/bin/env ruby\n# -*- coding: utf-8 -*-\n# frozen_string_literal: true\n\n"
    assert_nothing_left "#--\n# SPDX-License-Identifier: MIT\n#++\n#--\n# SPDX-FileCopyrightText: 2026 A\n#++\n\n"
    assert_nothing_left "# :markup: markdown\n\n"
    assert_nothing_left "#\n\n"
  end

  def test_leaves_nothing_below_code
    assert_nothing_left "# Most.\nopen(5)\n\n"
    assert_nothing_left "LIMIT = 5 # Most.\n\n"
    assert_nothing_left "=begin\nTills.\n=end\nopen(5)\n"
    assert_nothing_left ""
  end

  def test_keeps_a_directive_above_from_being_about_the_code_below
    lib = "class Till\n  ##\n  # :singleton-method: open\n\n  # Takes it.\n  def pay = 1\nend\n"
    changes = new_texts(Conveyance::Plan.new(Conveyance::Ruby::Kind.new.language("markdown", nil), Conveyance::Sources.new("lib/shop.rb" => lib, "sig/shop.rbs" => SIG), left: NOTHING_LEFT))

    assert_equal lib.sub("# Takes it.", "#--"), changes.fetch("lib/shop.rb")
  end
end
# REUSE-IgnoreEnd
