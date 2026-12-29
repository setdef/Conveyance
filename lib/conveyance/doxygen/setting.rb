# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Setting
      LINE = /\A[ \t]*(?<name>[A-Z_]+)[ \t]*(?<plus>\+?)=(?<text>.*)/

      private_constant :LINE

      attr_reader :name

      def self.all(text) = text.each_line.filter_map { |line| line.match(LINE)&.then { |parts| new(parts) } }

      def initialize(parts)
        @name = parts[:name].to_s
        @adds = parts[:plus] == "+"
        # A macro has commas between its parameters.
        @values = SettingValue.all(parts[:text].to_s, commas: name != "PREDEFINED")
      end

      def after(before) = @adds ? before + @values : @values
    end
  end
end
