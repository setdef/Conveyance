# frozen_string_literal: true

require "rexml/parsers/streamparser"
require "rexml/streamlistener"

module Conveyance
  class Doxygen
    class Pages
      include REXML::StreamListener

      attr_reader :found

      def initialize
        @found = {}
        @open = []
      end

      def read(page) = REXML::Parsers::StreamParser.new(page, self).parse

      def tag_start(tag, attributes)
        case tag
        when "compounddef" then @found[start(attributes)] = @members = []
        when "memberdef" then @members << start(attributes)
        else @open.last&.enter(tag, attributes)
        end
      end

      def tag_end(tag)
        # Each has a location at its end, so none is empty.
        %w[compounddef memberdef].include?(tag) ? @open.pop : @open.last&.leave
      end

      def text(text) = @open.last&.say(text)

      private def start(attributes) = Definition.new(attributes).tap { |definition| @open << definition }
    end
  end
end
