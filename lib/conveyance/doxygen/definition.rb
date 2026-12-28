# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Definition
      attr_reader :location

      def initialize(attributes)
        @attributes = attributes
        @path = []
        # The texts of the elements with one name, and the marks in them.
        @texts = Hash.new { |texts, tag| texts[tag] = [] }
        @marks = Hash.new { |marks, tag| marks[tag] = [] }
        @location = {}
      end

      def enter(tag, attributes)
        @path << tag
        @location = attributes if tag == "location"
        # The parameters of a template are in one element.
        @texts[@path.first] << +"" if [[tag], %w[templateparamlist param]].include?(@path)
      end

      def leave = @path.pop

      def say(text)
        part, inner = @path
        @marks[part].concat(Mark.in(text))
        # A parameter has a name and a comment too, which don't tell functions apart.
        @texts[part].last&.concat(text) if part != "param" || inner == "type"
      end

      def marks = MarkPair.agreeing(@marks.values.flatten(1))

      def parameter_marks = @marks["param"]

      def namespaces = @texts["innernamespace"]

      def types = Template.new(parameters: @texts["templateparamlist"]).numbered(@texts["param"])

      def [](part) = @texts[part].first.to_s

      def kind = @attributes["kind"]

      def on?(trait) = @attributes[trait] == "yes"

      def qualifiers = @attributes.values_at("const", "refqual")
    end
  end
end
