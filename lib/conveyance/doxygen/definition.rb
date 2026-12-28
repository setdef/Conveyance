# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Definition
      attr_reader :location, :marks

      def initialize(attributes)
        @attributes = attributes
        @path = []
        @texts = {}
        # The texts of each element that can be there more than once, under its name.
        @lists = Hash.new { |lists, tag| lists[tag] = [] }
        @marks = []
        @location = {}
      end

      def enter(tag, attributes)
        @path << tag
        case @path
        when ["location"] then @location = attributes
        when ["param"], ["templateparamlist", "param"] then @lists[@path.first] << +""
        end
      end

      def leave = @path.pop

      def say(text)
        case @path
        in ["param", "type", *] then @lists["param"].last << text
        in ["templateparamlist", "param", *] then @lists["templateparamlist"].last << " #{text}"
        in ["innernamespace"] then @lists["innernamespace"] << text
        in ["name" | "argsstring" | "type" | "compoundname" => part, *] then (@texts[part] ||= +"") << text
        else @marks.concat(Mark.in(text))
        end
      end

      def namespaces = @lists["innernamespace"]

      def types = Template.new(parameters: @lists["templateparamlist"]).numbered(@lists["param"])

      def [](part) = @texts.fetch(part, "")

      def kind = @attributes["kind"]

      def on?(trait) = @attributes[trait] == "yes"

      def qualifiers = @attributes.values_at("const", "refqual")
    end
  end
end
