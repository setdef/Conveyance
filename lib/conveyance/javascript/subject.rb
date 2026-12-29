# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Subject < Data.define(:names, :foreign, :site, :parameter, :comments)
      def self.from(file, entry, home:)
        entry => { names:, within:, foreign:, line:, top:, before:, parameter:, comments: }
        found = comments.map { |facts| SourceComment.from(file, facts) }.select { |comment| comment.traits.documentation? }
        new(names: Name.all(names, file: home, within:), foreign:, site: Site.new(place: Place.new(file:, line:), top:, before:), parameter:, comments: found)
      end

      def declaration = Declaration.new(site:, names: names | names.map(&:plain), comments:, foreign:)

      def findings(home) = comments.select { |comment| comment.traits.says }.map { |comment| parameter ? ParameterFinding.new(name:, comment:, addresses: []) : Finding.new(name:, comment:, addresses: home.addresses(names)) }

      def free?(home, scope)
        texts = comments.map(&:to_s)
        findings(home).flat_map { |finding| finding.problems(scope) }.empty? && home.addresses(names).all? { |address| address.free?(texts) }
      end

      private def name = names.fetch(0)
    end
  end
end
