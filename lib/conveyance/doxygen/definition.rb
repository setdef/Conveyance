# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Definition
      attr_reader :traits, :types, :location, :namespaces, :marks

      def initialize(attributes)
        @traits = Traits.new(attributes:)
        @path = []
        @texts = {}
        @types = []
        @namespaces = []
        @marks = []
        @inside = []
        @location = {}
      end

      def every_mark = (@marks + @inside).map(&:first)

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
        # What is inside a function's braces is about how it works.
        in ["inbodydescription", *] then @inside.concat(Mark.in(text))
        else @marks.concat(Mark.in(text))
        end
      end

      def [](part) = @texts.fetch(part, "")
    end
  end
end
