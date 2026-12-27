# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Setting
      LINE = /\A[ \t]*(?<name>[A-Z_]+)[ \t]*(?<plus>\+?)=(?<text>.*)/

      private_constant :LINE

      attr_reader :name

      def self.all(text) = text.gsub("\\\n", " ").each_line.filter_map { |line| line.match(LINE)&.then { |parts| new(parts) } }

      def initialize(parts)
        @name = parts[:name].to_s
        @adds = parts[:plus] == "+"
        @values = SettingValue.all(parts[:text].to_s).map(&:to_s)
      end

      def after(before) = @adds ? before + @values : @values
    end
  end
end
