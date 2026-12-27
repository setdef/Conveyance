# frozen_string_literal: true

module Conveyance
  class Declarations
    def initialize(declarations)
      @by_name = {}
      declarations.each { |declaration| add(declaration) }
    end

    def named(name) = @by_name.fetch(name, [])

    def has?(name) = @by_name.key?(name)

    private def add(declaration)
      declaration.names.each { |name| (@by_name[name] ||= []) << declaration }
    end
  end
end
