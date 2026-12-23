# frozen_string_literal: true

# MutationScope runs this from the project's root, with a file of tests. It
# prints each file of lib/ that those tests run, separated by NUL. It fails when
# a test does, since that test stopped short of some of what it guards.

require "coverage"
Coverage.start(lines: true, methods: true)

lib = File.join(Dir.pwd, "lib", "")
$LOAD_PATH.unshift(lib)
require "minitest"
load(File.expand_path(ARGV.fetch(0)))

# Loading a file runs some of it, so only what runs while the tests run counts.
# Line counts alone miss a call of an endless method, whose line ran when Ruby
# defined it, and method counts alone miss a block outside a method.
loaded = Coverage.peek_result
report = $stdout.dup
$stdout.reopen($stderr)
passed = Minitest.run([])
ran = Coverage.peek_result.filter_map do |file, counts|
  file.delete_prefix("#{Dir.pwd}/") if file.start_with?(lib) && counts != loaded[file]
end
report.write(ran.join("\0"))
report.close
# exit! leaves what the tests printed in the buffer.
$stdout.flush
# Skips the at_exit blocks, which would run the tests a second time.
exit!(passed)
