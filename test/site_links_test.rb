# frozen_string_literal: true

require_relative "test_helper"
require "open3"

# rake site follows the relative links of the documentation, and takes a full
# address for another site's. The README has full addresses for the files of this
# repository, since the page of the npm package shows it without them, and another
# page needs one for a file without a page on the site. This test follows those.
class SiteLinksTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  # The path of a file of this repository's, in an address of it on GitHub.
  ADDRESS = %r{https://github\.com/setdef/Conveyance/(?:(?:blob|tree|raw)/trunk/|actions/(?=workflows/))([^)\s"'<>#?]+)}

  def test_each_address_of_a_file_of_the_repository_leads_to_one
    files = tracked_files
    links = files.grep(/\.md\z/).flat_map { |file| linked_files(file).map { [file, it] } }

    refute_empty links
    assert_empty links.reject { |_, path| files.any? { it == path || it.start_with?("#{path}/") } }
  end

  # The files of the repository that +file+ links to by address. A workflow's
  # page is under actions/workflows/, and its file under .github/.
  private def linked_files(file)
    File.read(File.join(ROOT, file), encoding: Encoding::UTF_8).scan(ADDRESS).map do |(path)|
      path.sub(%r{\Aworkflows/}, ".github/workflows/")
    end
  end

  private def tracked_files
    out, err, status = Open3.capture3("git", "-C", ROOT, "ls-files", "-z")
    assert_predicate status, :success?, err
    out.split("\0")
  end
end
