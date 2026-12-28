# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Configuration < Data.define(:names, :settings)
      # HAVE_DOT is the one here with which Doxygen would start another program. With
      # INHERIT_DOCS, the comment on a method would be on each method that overrides it too.
      OWN = %w[GENERATE_XML EXTRACT_ALL EXTRACT_PRIVATE EXTRACT_STATIC EXTRACT_LOCAL_CLASSES EXTRACT_ANON_NSPACES JAVADOC_AUTOBRIEF MACRO_EXPANSION EXPAND_ONLY_PREDEF].product(["YES"]).to_h
        .merge(%w[GENERATE_HTML GENERATE_LATEX XML_PROGRAMLISTING HAVE_DOT FULL_PATH_NAMES INHERIT_DOCS].product(["NO"]).to_h).freeze

      private_constant :OWN

      def to_s = settings.merge(OWN, "INPUT" => names.join(" ")).map { |name, value| "#{name} = #{value}\n" }.join
    end
  end
end
