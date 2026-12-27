# frozen_string_literal: true

require_relative "made_up_comment"
require_relative "project"
require_relative "ruby_comments"

module Moves
  # Projects of Ruby files with a MadeUpComment on each thing in them.
  class MadeUpRuby
    MARKUPS = %w[rdoc markdown tomdoc rd].freeze

    # What can have a comment, in Ruby and in RBS, where %s is its name. The comment
    # goes in place of the line that is only a #.
    HOSTS = [
      ["#\nclass %s\nend\n", "class %s\nend\n"],
      ["#\nmodule %s\nend\n", "module %s\nend\n"],
      ["class %s\n  #\n  def pay(sum) = sum\nend\n", "class %s\n  def pay: (Integer sum) -> Integer\nend\n"],
      ["class %s\n  #\n  def self.open = new\nend\n", "class %s\n  def self.open: () -> instance\nend\n"],
      ["module %s\n  #\n  RATE = 5\nend\n", "module %s\n  RATE: Integer\nend\n"],
      ["class %s\n  #\n  attr_reader :sum\nend\n", "class %s\n  attr_reader sum: Integer\nend\n"],
    ].freeze

    # +files+ is how many files a project has, each with +comments+ comments.
    def initialize(seed:, files:, comments:)
      @seed = seed
      @files = files
      @comments = comments
    end

    def projects
      MARKUPS.flat_map do |markup|
        files = made(markup)
        %w[written markdown].map { |form| Project.new(name: "made-up #{markup}, seed #{@seed}", files:, kind: ["rdoc", "--as=#{form}"], language: RubyComments) }
      end
    end

    private def made(markup)
      comment = MadeUpComment.new(Random.new(@seed + MARKUPS.index(markup)))
      pairs = Array.new(@files) { |file| ["file#{file}", Array.new(@comments) { |number| hosted(comment, "In#{file}Number#{number}") }] }
      texts = pairs.flat_map { |name, hosted| [["lib/#{name}.rb", "require \"set\"\n\n#{hosted.map(&:first).join("\n")}"], ["sig/#{name}.rbs", hosted.map(&:last).join("\n")]] }
      { ".rdoc_options" => "markup: #{markup}\n", **texts.to_h }
    end

    private def hosted(comment, name)
      code, signature = HOSTS.fetch(name.sum % HOSTS.size).map { |host| format(host, name) }
      [code.sub(/^( *)#\n/) { comment.lines($1).join }, signature]
    end
  end
end
