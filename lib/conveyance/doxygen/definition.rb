# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Definition
      attr_reader :types, :location, :namespaces, :marks

      def initialize(attributes)
        @attributes = attributes
        @path = []
        @texts = {}
        @types = []
        @namespaces = []
        @marks = []
        @location = {}
      end

      def enter(tag, attributes)
        @path << tag
        case @path
        when ["location"] then @location = attributes
        when ["param"] then @types << +""
        end
      end

      def leave = @path.pop

      def say(text)
        case @path
        in ["param", "type", *] then @types.last << text
        in ["innernamespace"] then @namespaces << text
        in ["name" | "argsstring" | "type" | "compoundname" => part, *] then (@texts[part] ||= +"") << text
        else @marks.concat(Mark.in(text))
        end
      end

      def [](part) = @texts.fetch(part, "")

      def kind = @attributes["kind"]

      def on?(trait) = @attributes[trait] == "yes"

      def qualifiers = @attributes.values_at("const", "refqual")
    end
  end
end
