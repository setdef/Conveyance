# frozen_string_literal: true

require_relative "../test_helper"

# rake site follows the relative links of the documentation, and takes a full
# address for another site's. The README has full addresses for the files of
# this repository, since a package's page shows it without them, so this test
# follows those.
class SiteLinksTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  # The path of a file of this repository's, in an address of it on GitHub.
  ADDRESS = %r{https://github\.com/setdef/Conveyance/(?:(?:blob|tree|raw)/trunk/|actions/(?=workflows/))([^)\s"'<>#?]+)}

  def test_each_address_of_a_file_of_the_repository_leads_to_one
    files = tracked_files
    links = files.grep(/\.md\z/).flat_map { |file| linked_files(file).map { [file, it] } }

    refute_empty links
    assert_empty links.reject { |_, path| files.any? { it == path || it.start_with?("#{path}/") } }
  end

  # The files of the repository that +file+ links to by address. A workflow's
  # page and badge are under actions/workflows/, and its file under .github/.
  private def linked_files(file)
    File.read(File.join(ROOT, file), encoding: Encoding::UTF_8).scan(ADDRESS).map do |(path)|
      path.sub(%r{\Aworkflows/}, ".github/workflows/").delete_suffix("/badge.svg")
    end
  end

  private def tracked_files
    IO.popen(["git", "-C", ROOT, "ls-files", "-z"], &:read).split("\0").tap { assert_predicate $?, :success? }
  end
end
