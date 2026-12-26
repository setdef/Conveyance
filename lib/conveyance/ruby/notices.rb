# frozen_string_literal: true

module Conveyance
  class Ruby
    module Notices
      SPLIT = /^[^\w\n]*(?!SPDX-)\w.*\n(?:.*\n)*?[^\w\n]*SPDX-Snippet(?:Begin|End)\b/
    end
  end
end
