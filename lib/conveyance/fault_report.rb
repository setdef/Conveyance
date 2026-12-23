# frozen_string_literal: true

module Conveyance
  class FaultReport < Data.define(:fault)
    def lines
      [
        *fault.backtrace,
        "conveyance: a fault in Conveyance: #{fault.class}: #{fault.message}",
        *VersionReport.new.lines,
        "conveyance: report it at https://forum.setdef.com/c/conveyance",
      ]
    end
  end
end
