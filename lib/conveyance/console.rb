# frozen_string_literal: true

module Conveyance
  class Console
    def initialize(out:, err:)
      @out = out
      @err = err
      [out, err].each { |stream| stream.sync = true }
    end

    def page(text) = write(@out, text)

    def line(text) = write(@out, "#{escape(text)}\n")

    def say(text) = write(@err, "#{escape(text)}\n")

    def note(text)
      say(text) if tty?
    end

    def prompt(question) = write(@err, "#{question} ")

    def tty? = @err.tty?

    # A file's name is bytes from outside, which can hold terminal codes.
    private def escape(text) = text.scrub.gsub(/[[:cntrl:]]/) { |control| control.dump[1...-1] }

    # A reader such as `head` can stop before the last line.
    private def write(stream, text)
      stream.write(text)
    rescue Errno::EPIPE
      nil
    end
  end
end
