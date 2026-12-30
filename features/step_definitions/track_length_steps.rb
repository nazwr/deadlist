# Reuses from cli_integration_steps.rb:   'I have valid arguments {string}'
# Reuses from json_output_steps.rb:       'I run the DeadList CLI for JSON',
#                                         'the output should be a JSON list of {int} show(s)'
# Reuses from show_lookup_steps.rb:       'a show with a track of length {string}',
#                                         'track {int} should have no length'

Given('I have valid arguments {string} where track {int} has length {string}') do |args, number, length|
  step %(I have valid arguments "#{args}")

  files = [
    {"name" => "track01.mp3", "title" => "New Minglewood Blues", "track" => "1"},
    {"name" => "track02.mp3", "title" => "Loser", "track" => "2"}
  ]
  files[number - 1]["length"] = length

  client_double = double('client')
  allow(client_double).to receive(:query_show_info).and_return(
    date: "1977-05-08",
    location: "Ithaca, NY",
    venue: "Barton Hall, Cornell University",
    transferred_by: "John Doe",
    duration: "3:05:00",
    dir: "gd1977-05-08",
    files: files
  )
  allow(Client).to receive(:new).and_return(client_double)
end

Then('JSON track {int} should have a length of {float} seconds') do |number, seconds|
  length = @json["tracks"][number - 1]["length"]
  expect(length).to be_a(Numeric)
  expect(length).to eq(seconds)
end
