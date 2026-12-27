# frozen_string_literal: true

module Conveyance
  class KindSettings < Data.define(:form, :folders)
    def initialize(form: nil, folders: Folders.new) = super
  end
end
