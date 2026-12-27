# frozen_string_literal: true

module Conveyance
  class LeftPath < GivenFolder
    def expect_inside
      super
    rescue FileError => error
      raise FileError.new(error.problems.map { |problem| problem.told_by(file => "leave") })
    end

    private def noun = "file or folder"

    private def there? = File.exist?(full)
  end
end
