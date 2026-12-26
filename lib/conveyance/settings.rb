# frozen_string_literal: true

module Conveyance
  class Settings < Data.define(:forms)
    FILE = ".config/conveyance/config.kdl"

    EXAMPLE = "move { rdoc as=markdown }"

    EXAMPLES = "#{EXAMPLE} or move { jsdoc }".freeze

    RULE = SettingsRule.new(name: "the file", parts: [
      SettingsRule.new(name: "move", parts: [
        SettingsRule.new(name: "rdoc", parts: [SettingsProperty.new(name: "as", values: %w[markdown written])]),
        SettingsName.new(name: "jsdoc"),
      ]),
    ])

    def self.parse(text)
      nodes = SettingsText.new(text:).nodes
      mistake = RULE.mistakes(nodes).first
      raise FileError.about(FILE, mistake) if mistake

      # RULE lets only kinds be in `move`, each with its form, if it has forms.
      new(forms: nodes.flat_map(&:nodes).to_h(&:setting))
    end

    def kinds = forms.keys

    def to_s = "move { #{forms.map { |kind_and_form| kind_and_form.compact.join(' as=') }.join('; ')} }"

    def form(kind, move)
      listed = forms.fetch(kind.label) { raise FileError.about(FILE, "nothing in it says to move #{kind.label}, such as #{kind.example}") }
      move.form || listed
    end
  end
end
