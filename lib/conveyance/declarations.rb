# frozen_string_literal: true

module Conveyance
  class Declarations
    def initialize(declarations)
      @by_name = {}
      declarations.each { |declaration| add(declaration) }
    end

    def placement(comment) = Placement.new(comment:, declarations: @by_name.fetch(comment.name, []))

    private def add(declaration)
      declaration.names.each { |name| (@by_name[name] ||= []) << declaration }
    end
  end
end
