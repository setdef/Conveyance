# frozen_string_literal: true

module Conveyance
  class Ruby
    class Namespace < Subject
      def name = @object.full_name

      def file = @object.in_files.last&.relative_name.to_s

      def comments = @object.comment_location.values.flatten

      def subjects
        [self, *@object.constants.filter_map { |constant| Constant.new(constant) if constant.display? }, *(@object.method_list + @object.attributes).map { |method| Method.new(method) }]
      end
    end
  end
end
