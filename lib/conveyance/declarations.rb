# frozen_string_literal: true

module Conveyance
  class Declarations
    def initialize(declarations)
      @by_name = Hash.new { |_by_name, _name| [] }
      declarations.each { |declaration| add(declaration) }
    end

    def claims(comment)
      comment.names.map { |name| Claim.new(comment:, name:, declarations: @by_name[name]) }
    end

    private def add(declaration)
      declaration.names.each { |name| @by_name[name] += [declaration] }
    end
  end
end
