# frozen_string_literal: true

module Conveyance
  class SettingsStray < Data.define(:rule, :word)
    PLACES = {
      "rdoc" => "move { rdoc as=markdown } or move { rdoc as=written }",
      "jsdoc" => "move { jsdoc }",
      "doxygen" => "move { doxygen }",
      "from" => "it in braces after rdoc's as, such as { from \"app\" \"lib\" }",
      "to" => "it in braces after rdoc's as, such as { to \"sig\" }",
      "leave" => "it outside move, on a line of its own, such as leave \"lib/vendor\"",
    }.freeze

    private_constant :PLACES

    def to_s = "#{rule} can't have #{word}#{remedy if rule.parts.any?}"

    private def remedy
      place = PLACES[word.name]
      place ? ". Write #{place}" : ", only #{Series.new(items: rule.parts, word: 'or').to_a.join}"
    end
  end
end
