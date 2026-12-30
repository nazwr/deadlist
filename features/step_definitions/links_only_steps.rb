require 'fileutils'

# Reuses from cli_integration_steps.rb:
#   'I have valid arguments {string}'
#   'I have arguments with invalid show ID {string}'
#   'I run the DeadList CLI'
#   'it should display {string} message'
#   'it should display a scraping error message'
#   'it should initiate the download process'
#   'the process should not crash'
#
# Both Given steps above spy on Downloader.new so these checks can run.

Then('no downloads should be attempted') do
  expect(Downloader).not_to have_received(:new)
end

Then('the directory {string} should not exist') do |path|
  full_path = File.expand_path(path, Dir.pwd)
  existed = Dir.exist?(full_path)

  # Clean up so a failing run doesn't leave folders behind
  FileUtils.rm_rf(full_path) if existed

  expect(existed).to be(false), "expected #{path} not to be created"
end
