# frozen_string_literal: true

module Conveyance
  class Ruby
    class SeenText < Data.define(:html)
      # How RDoc's HTML differs for two comments that read the same.
      ALIKE = { " </dt>" => "</dt>", "<br> " => "<br>", "note-list" => "label-list", "\u2018" => "'", "\u2019" => "'", "\u201c" => '"', "\u201d" => '"' }.freeze

      private_constant :ALIKE

      # A browser shows all white space but that in code as one space.
      def to_s = html.gsub(%r{(<pre.*?</pre>)|\s+}m) { $1 || " " }.gsub(Regexp.union(ALIKE.keys), ALIKE).strip
    end
  end
end
