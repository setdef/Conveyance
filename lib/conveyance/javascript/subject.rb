# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Subject < Data.define(:names, :site, :parameter, :comments)
      def self.from(file, entry, home:)
        entry => { names:, parameter:, comments: }
        found = comments.map { |facts| SourceComment.from(file, facts) }.select { |comment| comment.traits.documentation? }
        new(names: names.map { |text| Name.new(file: home, text:) }, site: Site.from(file, entry), parameter:, comments: found)
      end

      def declaration = Declaration.new(site:, names:, comments:)

      def findings(home) = comments.select { |comment| comment.traits.says }.map { |comment| parameter ? ParameterFinding.new(name:, comment:) : Finding.new(name:, comment:, addresses: home.addresses(names)) }

      def free?(home, scope)
        text = comments.map(&:to_s).join("\n")
        findings(home).flat_map { |finding| finding.problems(scope) }.empty? && home.addresses(names).all? { |address| address.free?(text) }
      end

      private def name = names.fetch(0)
    end
  end
end
