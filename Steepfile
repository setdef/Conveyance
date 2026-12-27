# frozen_string_literal: true

D = Steep::Diagnostic

target :lib do
  signature "sig"
  # Types of the gems whose own signatures leave out what lib/ uses.
  signature "steep"
  check "lib"

  library "ferro-kdl"
  library "ferro-usage_lib"
  library "json"
  library "pathname"
  library "fileutils"
  library "minitest"
  library "date"
  library "timeout"
  library "uri"
  library "stringio"
  library "strscan"
  library "securerandom"
  library "shellwords"
  library "tmpdir"
  library "erb"
  library "logger"
  library "optparse"
  library "prism"
  library "psych"
  library "rbs"
  library "rdoc"
  library "tsort"

  # Steep reports a crash of its own as a hint, which passes the check with
  # part of the file unread.
  configure_code_diagnostics(D::Ruby.default.merge(D::Ruby::UnexpectedError => :error))
end
