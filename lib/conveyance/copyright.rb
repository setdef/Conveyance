# frozen_string_literal: true

module Conveyance
  module Copyright
    NOTICE = /^[ \t]*#*[^\w\n#©]*(?:©|\(c\) ?\d|(?i:copyright)\b[^\w\n]*(?:[A-Z\d©]|\(c\)))/
  end
end
