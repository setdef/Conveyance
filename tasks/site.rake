# frozen_string_literal: true

require "tmpdir"

# RDoculous reads the files of HEAD, and the commit hook runs before there is a
# commit of the staged files, so the task makes that commit, on no branch, and
# builds it in a clone. A build of HEAD itself would pass a commit that breaks
# the site, and fail the commit that repairs it.
desc "Fail when RDoculous can't build the documentation site from the staged files"
task :site do
  git = -> (*arguments) { IO.popen(["git", *arguments], &:read).tap { $?.success? || abort("rake site: git #{arguments.first} failed") }.chomp }
  commit = git.call("-c", "user.name=rake site", "-c", "user.email=rake-site@example.invalid",
    "commit-tree", "--no-gpg-sign", "-p", "HEAD", "-m", "Staged files", git.call("write-tree"))
  # A commit hook's git variables would point the clone's commands back here.
  environment = git.call("rev-parse", "--local-env-vars").split.filter_map { [it, nil] if ENV.key?(it) }.to_h
  Dir.mktmpdir("conveyance-site-") do |folder|
    checkout = File.join(folder, "checkout")
    sh environment, "git", "clone", "--quiet", "--shared", "--no-checkout", ".", checkout
    sh environment, "git", "-C", checkout, "checkout", "--quiet", "--detach", commit
    pages = File.join(folder, "site")
    sh environment, "rdoculous", "build", "--output", pages, chdir: checkout
    abort "rake site: RDoculous wrote no page" if Dir.empty?(pages)
    puts "The site was built"
  end
end
