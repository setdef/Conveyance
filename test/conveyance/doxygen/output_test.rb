# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"
require "tmpdir"

class DoxygenOutputTest < Minitest::Test
  def test_reads_every_page_and_passes_over_the_index
    Dir.mktmpdir do |folder|
      page = "<doxygen><compounddef kind=\"file\"><compoundname>%s</compoundname></compounddef></doxygen>"
      { "a.xml" => page % "a", "b.xml" => page % "b", "index.xml" => page % "index", "compound.xsd" => "" }.each { |name, text| File.write(File.join(folder, name), text) }

      assert_equal %w[a b], Conveyance::Doxygen::Output.new(folder:).compounds.keys.map { |compound| compound["compoundname"] }.sort
    end
  end
end
