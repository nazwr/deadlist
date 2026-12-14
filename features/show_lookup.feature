Feature: Show lookup
  Looking up a show should return its tracks as plain data, with a
  streamable URL on each track, without downloading anything.
  This is what the Dead Thing API will serve.

  Scenario: Lookup gives each track a streamable URL
    Given a show with properly formatted track data
    When the show is initialized with format "mp3"
    Then each track should have a URL
    And track 1 should have the URL "https://archive.org/download/gd1977-05-08/gd77-05-08d1t01.mp3"

  Scenario: Lookup downloads nothing
    Given a show with properly formatted track data
    And I am watching for downloads
    When the show is initialized with format "mp3"
    Then no downloader should be created
    And no files should be written

  Scenario: A track converts to a hash
    Given a show with properly formatted track data
    When the show is initialized with format "mp3"
    Then track 1 as a hash should have these keys: position, title, filename, url

  Scenario: A show converts to a hash with its tracks
    Given a show with properly formatted track data
    When the show is initialized with format "mp3"
    Then the show as a hash should have these keys: identifier, date, venue, location, transferred_by, duration, format, tracks
    And the hash's tracks should be a list of 2 track hashes
    And the hash should contain only plain data

  Scenario: Lookup in an unavailable format lists what is available
    Given a show with ogg and mp3 files
    When the show is initialized with format "flac"
    Then the show should have an empty tracks list
    And the available formats should be "mp3, ogg"
