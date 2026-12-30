require 'json'
require 'stringio'

# Reuses from cli_integration_steps.rb:
#   'I have valid arguments {string}'
#   'I have arguments with invalid show ID {string}'
#   'it should not display the startup banner'
#   'it should not display info messages'
# Reuses from argument_parsing_steps.rb:
#   'the arguments are parsed'
#   'the arguments are parsed with error handling'
# Reuses from links_only_steps.rb:
#   'no downloads should be attempted'
#   'the directory {string} should not exist'
# Reuses from show_lookup_steps.rb:
#   parse_key_list

# --json flag
Given('valid arguments with id {string} and format {string} and --json flag') do |id, format|
  @args = ['--id', id, '--format', format, '--json']
end

Then('the parsed parameters should include json as true') do
  expect(@parsed_params[:json]).to be true
end

Given('valid arguments with id {string} and format {string} and --json and --links-only flags') do |id, format|
  @args = ['--id', id, '--format', format, '--json', '--links-only']
end

# Errors print in the same "Error: ..." form as the other argument errors
Then('it should exit with an error about using --json with --links-only') do
  expect(@exit_called).to be true
  expect(@error_message).to match(/--json/)
  expect(@error_message).to match(/--links-only/)
end

# Several shows where one ID is unknown to archive.org
Given('I have valid arguments {string} where show {string} is unknown') do |args, unknown_id|
  step %(I have valid arguments "#{args}")

  known_show = {
    date: "1977-05-08",
    location: "Ithaca, NY",
    venue: "Barton Hall, Cornell University",
    transferred_by: "John Doe",
    duration: "3:05:00",
    dir: "gd1977-05-08",
    files: [
      {"name" => "track01.mp3", "title" => "New Minglewood Blues", "track" => "1"},
      {"name" => "track02.mp3", "title" => "Loser", "track" => "2"}
    ]
  }

  client_double = double('client')
  allow(client_double).to receive(:query_show_info) do |show_id|
    raise StandardError, "Invalid show ID: #{show_id}" if show_id == unknown_id
    known_show
  end
  allow(Client).to receive(:new).and_return(client_double)
end

# Runs the CLI and keeps standard output and standard error apart,
# because a script reading the JSON only sees standard output.
When('I run the DeadList CLI for JSON') do
  original_stdout = $stdout
  original_stderr = $stderr
  $stdout = StringIO.new
  $stderr = StringIO.new

  begin
    with_argv(@args) { DeadList.new.run }
    @output = $stdout.string
    @error_output = $stderr.string
  ensure
    $stdout = original_stdout
    $stderr = original_stderr
  end
end

Then('the JSON should have these keys: {}') do |key_list|
  expect(@json.keys).to contain_exactly(*parse_key_list(key_list).map(&:to_s))
end

Then('the JSON {string} should be {string}') do |key, expected|
  expect(@json[key]).to eq(expected)
end

Then('the JSON should have {int} tracks') do |count|
  expect(@json["tracks"]).to be_an(Array)
  expect(@json["tracks"].length).to eq(count)
end

Then('each JSON track should have these keys: {}') do |key_list|
  expected = parse_key_list(key_list).map(&:to_s)
  expect(@json["tracks"]).to all(satisfy { |track| track.keys.sort == expected.sort })
end

# Checks the output is a JSON list, and keeps its first show in @json
# for the steps that look inside a show.
Then('the output should be a JSON list of {int} show(s)') do |count|
  begin
    @shows = JSON.parse(@output)
  rescue JSON::ParserError
    raise "expected standard output to be only JSON, got:\n#{@output}"
  end

  expect(@shows).to be_an(Array)
  expect(@shows.length).to eq(count)
  expect(@shows).to all(be_a(Hash))
  @json = @shows.first
end

Then('JSON track {int} should have a null length') do |number|
  track = @json["tracks"][number - 1]
  expect(track).to have_key("length")
  expect(track["length"]).to be_nil
end

Then('JSON track {int} should have the url {string}') do |number, expected_url|
  expect(@json["tracks"][number - 1]["url"]).to eq(expected_url)
end

# Show errors keep their usual "❌ Scraping failed: ..." text but go to
# standard error, so a script reading a list of shows still gets valid JSON.
Then('the error output should mention {string}') do |text|
  expect(@error_output).to include(text)
end