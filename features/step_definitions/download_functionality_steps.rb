require './lib/deadlist/cli/downloader'
require './lib/deadlist/models/track'
require 'tmpdir'
require 'stringio'

# Helper to create mock track
def create_mock_track(pos, title, filename, url: "https://archive.org/download/test-show/#{filename}")
  track = double('track')
  allow(track).to receive(:pos).and_return(pos)
  allow(track).to receive(:title).and_return(title)
  allow(track).to receive(:filename).and_return(filename)
  allow(track).to receive(:url).and_return(url)
  track
end

# Runs the real Downloader#get with the network and the disk stubbed out.
# Returns the path get tried to save the file to (nil if it never got that far).
def save_path_for(downloader, track)
  saved_to = nil
  allow_any_instance_of(URI::HTTP).to receive(:open).and_return(StringIO.new("audio"))
  allow(IO).to receive(:copy_stream) { |_source, destination| saved_to = destination }

  downloader.get(track)
  saved_to
end

# File naming
Given('a downloader with path {string} and format {string}') do |path, format|
  @path = path
  @format = format
  @downloader = Downloader.new(path, format)
end

Given('a track with position {string}, title {string}, and filename {string}') do |pos, title, filename|
  @track = create_mock_track(pos, title, filename)
end

When('the file is downloaded') do
  @saved_to = save_path_for(@downloader, @track)
end

Then('the file should be saved as {string}') do |expected_name|
  expect(@saved_to).to eq("#{@path}/#{expected_name}")
end


# Downloader uses the track's own URL
Given('a track with URL {string}') do |url|
  @track = create_mock_track("1", "Test Track", File.basename(url))
  allow(@track).to receive(:url).and_return(url)
end

When('the track is downloaded') do
  @requested_url = nil
  allow_any_instance_of(URI::HTTPS).to receive(:open) do |uri|
    @requested_url = uri.to_s
    StringIO.new("audio")
  end
  allow(IO).to receive(:copy_stream)

  @download_result = @downloader.get(@track)
end

Then('the downloader should request {string}') do |expected_url|
  expect(@requested_url).to eq(expected_url)
end

Then('it should not build the URL itself') do
  expect(@downloader).not_to respond_to(:download_url_for_show)
end

# Downloader attributes
Then('the downloader should have path {string}') do |expected_path|
  expect(@downloader.instance_variable_get(:@path)).to eq(expected_path)
end

Then('the downloader should have format {string}') do |expected_format|
  expect(@downloader.instance_variable_get(:@format)).to eq(expected_format)
end

# HTTPS-only URL validation
Given('a downloader with a track URL {string}') do |url|
  @output = StringIO.new
  @downloader = Downloader.new("/tmp/test", "mp3", logger: create_test_logger(@output))
  @track = create_mock_track("1", "Test", "track.mp3", url: url)

  # Should never be reached, but keeps the test off the network if it is
  allow_any_instance_of(URI::HTTP).to receive(:open).and_return(StringIO.new("audio"))
end

# Shared by the HTTPS-only and the failed-download scenarios.
# Calls the real Downloader#get and keeps any error it lets escape.
When('attempting to download') do
  @error = nil
  allow(IO).to receive(:copy_stream)

  begin
    @download_result = @downloader.get(@track)
  rescue => e
    @error = e
  end
end

Then('the track should not be downloaded') do
  expect(@error).to be_nil
  expect(@download_result).to be(false)
  expect(IO).not_to have_received(:copy_stream)
end

Then('it should display an error message about HTTPS URLs') do
  @output.rewind
  expect(@output.read).to match(/Download failed.*HTTPS/)
end

# Error handling
Given('a downloader with an invalid track URL') do
  @output = StringIO.new
  @test_logger = create_test_logger(@output)
  @downloader = Downloader.new("/tmp/test", "mp3", logger: @test_logger)
  @track = create_mock_track("1", "Test Track", "nonexistent.mp3", url: "https://archive.org/download/invalid-show/nonexistent.mp3")

  # Mock uri.open to raise an error
  allow_any_instance_of(URI::HTTP).to receive(:open).and_raise(StandardError.new("404 Not Found"))
end

Then('it should catch the error') do
  # get rescues download errors itself, so nothing should escape and it reports failure
  expect(@error).to be_nil
  expect(@download_result).to be(false)
end

Then('it should display an error message with track title') do
  @output.rewind
  captured_output = @output.read

  expect(captured_output).to match(/Download failed/)
  expect(captured_output).to match(/Test Track/)
end

# Multiple tracks
Given('multiple tracks to download') do
  @tracks = [
    create_mock_track("1", "Track One", "track01.mp3"),
    create_mock_track("2", "Track Two", "track02.mp3"),
    create_mock_track("3", "Track Three", "track03.mp3")
  ]
  @expected_filenames = []
end

When('all tracks are downloaded') do
  @expected_filenames = @tracks.map { |track| save_path_for(@downloader, track) }
end

Then('all files should be in the same directory') do
  directories = @expected_filenames.map { |f| File.dirname(f) }.uniq
  expect(directories.length).to eq(1)
  expect(directories.first).to eq(@path)
end

Then('each file should have a unique name based on position') do
  # Extract just the filenames
  filenames = @expected_filenames.map { |f| File.basename(f) }

  expect(filenames).to contain_exactly(
    "1 -- Track One.mp3",
    "2 -- Track Two.mp3",
    "3 -- Track Three.mp3"
  )

  # Check uniqueness
  expect(filenames.uniq.length).to eq(filenames.length)
end


# Track with no track number: position comes from its place in the list
Given('a multi-disc track with no track number at list position {int} and filename {string}') do |index, filename|
  @track = Track.new({"name" => filename, "title" => "Dark Star"}, index, "gd1976-09-25")
end

Then('the download should succeed') do
  expect(@download_result).to be(true)
end

Then('it should be written to {string}') do |path|
  expect(IO).to have_received(:copy_stream).with(anything, path)
end
