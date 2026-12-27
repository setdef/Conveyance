# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../../tasks/moves/answer"

# What stands in for Conveyance in the tests of the check, where a run of it would
# take longer than the test.
module MovesStandIn
  FILES = {
    "lib/till.rb" => "# Sells.\nclass Till\n  # Pays it back.\n  def pay = 1\nend\n",
    "sig/till.rbs" => "class Till\n  def pay: () -> void\nend\n",
  }.freeze

  MOVED = {
    "lib/till.rb" => "class Till\n  def pay = 1\nend\n",
    "sig/till.rbs" => "# Sells.\nclass Till\n  # Pays it back.\n  def pay: () -> void\nend\n",
  }.freeze

  LISTED = "lib/till.rb:1: Till -> sig/till.rbs:1\nlib/till.rb:3: Till#pay -> sig/till.rbs:2\n"

  # Stands in for Conveyance. A run leaves the files that +moved+ has, and a run
  # that is stopped the signature files of them.
  class StandIn
    def initialize(moved: MOVED, out: LISTED, err: "", status: 0, again: "", cut: moved.slice("sig/till.rbs"), cut_status: 137)
      @moved, @out, @err, @status, @again, @cut, @cut_status = [moved, out, err, status, again, cut, cut_status]
    end

    def call(folder, command, *)
      return Moves::Answer.new(out: @again, err: "", status: @again.empty? ? 0 : 1) if command == "check"

      put(folder, @moved)
      Moves::Answer.new(out: @out, err: @err, status: @status)
    end

    def stop_after(_files, folder, *)
      put(folder, @cut)
      Moves::Answer.new(out: "", err: "", status: @cut_status)
    end

    private def put(folder, files) = files.each { |path, text| File.binwrite(File.join(folder, path), text) }
  end

  # A Conveyance that loses the word "back" wherever it is.
  class Forgetful
    def call(folder, command, *)
      return Moves::Answer.new(out: "", err: "", status: 0) if command == "check"

      lib, sig = %w[lib/till.rb sig/till.rbs].map { |path| File.join(folder, path) }
      return Moves::Answer.new(out: "", err: "", status: 0) unless [lib, sig].all? { |file| File.file?(file) }

      comment = File.binread(lib)[/^ *#.*\n/].to_s
      out = (File.binread(sig).include?("def pay") && comment.include?("back")) ? move(lib, sig, comment) : ""
      Moves::Answer.new(out:, err: "", status: 0)
    end

    def stop_after(_files, folder, command, *) = call(folder, command)

    private def move(lib, sig, comment)
      from, to = [File.binread(lib).lines.index(comment), File.binread(sig).lines.index { |line| line.include?("def pay") }].map(&:succ)
      File.binwrite(lib, File.binread(lib).sub(comment, ""))
      File.binwrite(sig, File.binread(sig).sub(/^.*def pay/) { |line| comment.sub("back", "") + line })
      "lib/till.rb:#{from}: Till#pay -> sig/till.rbs:#{to}\n"
    end
  end
end
