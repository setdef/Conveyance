# frozen_string_literal: true

module Conveyance
  class Ruby
    class SeenText < Data.define(:html)
      # How RDoc's HTML differs for two comments that read the same.
      ALIKE = { " </dt>" => "</dt>", "<br> " => "<br>", "note-list" => "label-list", "\u2018" => "'", "\u2019" => "'", "\u201c" => '"', "\u201d" => '"', "\u2013" => "--", "\u2014" => "---", "\u2026" => "...", "\u00a9" => "(c)", "\u00ae" => "(r)" }.freeze

      private_constant :ALIKE

      def to_s
        # A browser shows all white space but that in code as one space.
        html.gsub(%r{(<pre.*?</pre>)|\s+}m) { $1 || " " }.gsub(Regexp.union(ALIKE.keys), ALIKE).strip
      end
    end
  end
end
