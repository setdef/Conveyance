# frozen_string_literal: true

require "erb"

# A page of Markdown that is written from a specification and a template beside
# this file, which calls the methods of the page.
class ReferencePage
  # The text of the page. The template of CommandPage is command.md.erb.
  def to_s
    file = File.join(__dir__, "#{self.class.name.delete_suffix('Page').downcase}.md.erb")
    ERB.new(File.read(file, encoding: Encoding::UTF_8), trim_mode: "-").tap { it.filename = file }.result(binding)
  end
end
