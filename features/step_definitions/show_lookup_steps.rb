require './lib/deadlist/models/show'
require './lib/deadlist/models/track'
require './lib/deadlist/cli/client'
require './lib/deadlist/cli/downloader'

# Reuses from track_filtering_steps.rb:
#   'a show with properly formatted track data'
#   'a show with ogg and mp3 files'
#   'the show is initialized with format {string}'
# Reuses from show_metadata_steps.rb:
#   'the show should have an empty tracks list'

PLAIN_DATA_CLASSES = [String, Integer, Float, Symbol, TrueClass, FalseClass, NilClass].freeze

# True when a value is only hashes, arrays and primitives — no Show or Track objects.
def plain_data?(value)
  case value
  when Hash then value.all? { |k, v| plain_data?(k) && plain_data?(v) }
  when Array then value.all? { |v| plain_data?(v) }
  else PLAIN_DATA_CLASSES.any? { |klass| value.is_a?(klass) }
  end
end

def parse_key_list(list)
  list.split(',').map { |key| key.strip.to_sym }
end

# URLs on tracks
Then('each track should have a URL') do
  expect(@show.tracks).not_to be_empty
  expect(@show.tracks).to all(satisfy { |track| track.url.is_a?(String) && !track.url.empty? })
end

Then('track {int} should have the URL {string}') do |number, expected_url|
  expect(@show.tracks[number - 1].url).to eq(expected_url)
end

# Lookup downloads nothing
Given('I am watching for downloads') do
  allow(Downloader).to receive(:new).and_call_original
  allow(IO).to receive(:copy_stream).and_call_original
end

Then('no downloader should be created') do
  expect(Downloader).not_to have_received(:new)
end

Then('no files should be written') do
  expect(IO).not_to have_received(:copy_stream)
end

# Hashes
Then('track {int} as a hash should have these keys: {}') do |number, key_list|
  track_hash = @show.tracks[number - 1].to_h

  expect(track_hash).to be_a(Hash)
  expect(track_hash.keys).to contain_exactly(*parse_key_list(key_list))
end

Then('the show as a hash should have these keys: {}') do |key_list|
  @show_hash = @show.to_h

  expect(@show_hash).to be_a(Hash)
  expect(@show_hash.keys).to contain_exactly(*parse_key_list(key_list))
end

Then("the hash's tracks should be a list of {int} track hashes") do |count|
  expect(@show_hash[:tracks]).to be_an(Array)
  expect(@show_hash[:tracks].length).to eq(count)
  expect(@show_hash[:tracks]).to all(be_a(Hash))
end

Then('the hash should contain only plain data') do
  expect(plain_data?(@show_hash)).to be(true), "expected only hashes, arrays and primitives, got: #{@show_hash.inspect}"
end

# Available formats
Then('the available formats should be {string}') do |expected|
  expect(@show.available_formats).not_to be_nil
  expect(@show.available_formats.sort.join(', ')).to eq(expected)
end

# Position and length
Then('track {int} as a hash should have the integer position {int}') do |number, position|
  expect(@show.tracks[number - 1].to_h[:position]).to eql(position)
end

Given('a show with a track of length {string}') do |length|
  @files = [{"name" => "track01.mp3", "title" => "Dark Star", "track" => "1", "length" => length}]
end

Then('track {int} should have a length of {float} seconds') do |number, seconds|
  expect(@show.tracks[number - 1].to_h[:length]).to eq(seconds)
end

Then('track {int} should have no length') do |number|
  expect(@show.tracks[number - 1].to_h.fetch(:length)).to be_nil
end

# Encoding
Given('a show with a track named {string}') do |filename|
  @files = [{"name" => filename, "title" => "Jam", "track" => "1"}]
end

Then('track {int} should have the filename {string}') do |number, filename|
  expect(@show.tracks[number - 1].filename).to eq(filename)
end

# Telling a bad show ID apart from archive.org failing (API: 404 vs 502)
Given('archive.org responds with status {int}') do |status|
  @show_id = "gd1977-05-08"

  response_double = double('response')
  allow(response_double).to receive(:success?).and_return(false)
  allow(response_double).to receive(:code).and_return(status)
  allow(HTTParty).to receive(:get).and_return(response_double)
end

Then('it should raise a show not found error') do
  expect(@error).to be_a(DeadList::ShowNotFoundError)
end

Then('it should raise an upstream error') do
  expect(@error).to be_a(DeadList::UpstreamError)
end
