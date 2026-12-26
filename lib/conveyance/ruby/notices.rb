# frozen_string_literal: true

module Conveyance
  class Ruby
    module Notices
      COPYRIGHT = /^[ \t]*#*[^\w\n#©]*(?:©|\(c\) ?\d|(?i:copyright)\b[^\w\n]*(?:[A-Z\d©]|\(c\)))/

      SPLIT = /^[^\w\n]*(?!SPDX-)\w.*\n(?:.*\n)*?[^\w\n]*SPDX-Snippet(?:Begin|End)\b/
    end
  end
end
