# frozen_string_literal: true

module Conveyance
  class Declarations
    def initialize(declarations)
      @by_name = {}
      declarations.each { |declaration| add(declaration) }
    end

    def placement(comment) = Placement.new(comment:, candidates: Candidates.new(declarations: @by_name.fetch(comment.name, []), homes: comment.homes))

    def has?(name) = @by_name.key?(name)

    private def add(declaration)
      declaration.names.each { |name| (@by_name[name] ||= []) << declaration }
    end
  end
end
