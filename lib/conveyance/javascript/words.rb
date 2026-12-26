# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Words < Data.define(:text)
      MARKS = /^[ \t]*(?:\*[ \t]?)?|[ \t]+$/

      # What is about the file, whatever TypeScript finds below it. JSDoc's tags can have
      # any capitals, and `@fileOverview` is a common one.
      FILE = /^@(?:module|packageDocumentation|file|fileoverview|overview)\b/i

      NOTICE = /#{Copyright::NOTICE}|^@(?:licen[sc]e|copyright|preserve)\b|\bSPDX-/

      DIRECTIVE = /^(?:
        @(?:ts|jest|vitest|swc|babel)-\w.*
        | @(?:jsx\w*|flow|noflow|format|noformat|prettier)\b.*
        | [@\#]__\w+__
        | [\w-]+-(?:ignore|disable|enable)[\w-]*(?:$|[:\[(].*)
        | eslint-(?:disable|enable|env)\b.*
        | biome-ignore[\w-]*[ ].*
        | (?:istanbul|c8|v8)[ ]ignore\b.*
        | (?:tslint|jshint|jslint|node:coverage|webpack\w+)(?::|[ ]).*
      )$/x

      private_constant :MARKS, :FILE, :NOTICE, :DIRECTIVE

      def self.in(comment) = new(text: comment.delete_prefix("/**").delete_suffix("*/").gsub(MARKS, "").strip)

      def documentation? = text.gsub(DIRECTIVE, "").match?(/\S/) && !text.match?(FILE)

      def to_s = text

      def notice? = text.match?(NOTICE)

      def directive? = text.match?(DIRECTIVE)
    end
  end
end
