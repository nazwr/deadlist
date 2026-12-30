# Reuses from track_filtering_steps.rb:
#   'the show is initialized with format {string}'
#   'only mp3 tracks should be included', 'only flac tracks should be included'
# Reuses from show_metadata_steps.rb:
#   'the show should have an empty tracks list'
# Reuses from show_lookup_steps.rb:
#   'the available formats should be {string}'

# archive.org sends private as the text "true", not a JSON boolean.
# Shaped like gd1977-05-08.111493.mtx.seamons.sbeok.flac16 on archive.org:
# the FLAC originals are locked, the MP3 derivatives are open.
def barton_hall_files(flac_private:, mp3_private: nil)
  flac = [
    {"name" => "gd77-05-08d1t01.flac", "title" => "New Minglewood Blues", "track" => "1"},
    {"name" => "gd77-05-08d1t02.flac", "title" => "Loser", "track" => "2"}
  ]
  mp3 = [
    {"name" => "gd77-05-08d1t01.mp3", "title" => "New Minglewood Blues", "track" => "1"},
    {"name" => "gd77-05-08d1t02.mp3", "title" => "Loser", "track" => "2"}
  ]
  flac.each { |file| file["private"] = flac_private } unless flac_private.nil?
  mp3.each { |file| file["private"] = mp3_private } unless mp3_private.nil?

  flac + mp3 + [{"name" => "gd77-05-08.txt"}]
end

Given('a show whose flac files are private') do
  @files = barton_hall_files(flac_private: "true")
end

Given('a show whose files are all marked private {string}') do |value|
  @files = barton_hall_files(flac_private: value, mp3_private: value)
end

Given('a show where every audio file is private') do
  @files = barton_hall_files(flac_private: "true", mp3_private: "true")
end

# Like a locked FLAC on disc 2: the rest of the flac set is open.
Given('a show where one flac file is private') do
  @files = barton_hall_files(flac_private: "false")
  @files.find { |file| file["name"].end_with?(".flac") }["private"] = "true"
end