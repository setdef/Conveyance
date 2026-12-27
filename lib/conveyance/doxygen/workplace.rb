# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Workplace
      SETTINGS = "settings"

      private_constant :SETTINGS

      def initialize(folder)
        @folder = folder
      end

      def write(texts, settings)
        put(SETTINGS, Configuration.new(names: texts.keys, settings:).to_s)
        texts.each { |name, text| put(name, text) }
      end

      def work?(program)
        # It says nothing, so reading waits for its end, also when a signal comes. The folder
        # is removed after that.
        IO.popen([program, SETTINGS], chdir: @folder, err: File::NULL, &:read)
        $?.to_i.zero?
      end

      def output = Output.new(folder: File.join(@folder, "xml"))

      private def put(name, text) = File.binwrite(File.join(@folder, name), text)
    end
  end
end
