# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Inquiry
      def initialize(census, names, files)
        @homes = Homes.new(files.headers)
        @marks = MarkIndex.new(census.members)
        @members = MemberAims.new(names, census.macros, files)
        @others = OtherAims.new(Namespaces.new(census.compounds), StrayAims.new(census.marks, files), files)
      end

      def finding(comment)
        homes = @homes.of(comment.place.file)
        aim = aim(comment, homes)
        Finding.new(comment, homes, aim) if aim
      end

      private def aim(comment, homes)
        member = @marks.member(comment)
        return @others.of(comment, homes) unless member

        @members.of(member, comment) unless member.linkage.local?
      end
    end
  end
end
