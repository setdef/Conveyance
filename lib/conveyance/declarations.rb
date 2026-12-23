# frozen_string_literal: true

module Conveyance
  class Declarations
    def initialize(declarations)
      @by_name = {}
      declarations.each { |declaration| add(declaration) }
    end

    def placements(comment)
      comment.names.map { |name| Placement.new(comment:, name:, declarations: @by_name.fetch(name, [])) }
    end

    private def add(declaration)
      declaration.names.each { |name| (@by_name[name] ||= []) << declaration }
    end
  end
end
