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
    Then track 1 as a hash should have these keys: position, title, filename, url, length
    And track 1 as a hash should have the integer position 1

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

  Scenario Outline: Track length is given in seconds
    Given a show with a track of length "<reported>"
    When the show is initialized with format "mp3"
    Then track 1 should have a length of <seconds> seconds

    Examples:
      | reported | seconds |
      | 305.12   | 305.12  |
      | 05:05    | 305     |
      | 1:02:03  | 3723    |

  Scenario Outline: Unusable track length is left empty
    Given a show with a track of length "<reported>"
    When the show is initialized with format "mp3"
    Then track 1 should have no length

    Examples:
      | reported |
      |          |
      | unknown  |

  Scenario: Track URL is percent-encoded but the filename is not
    Given a show with a track named "disc 1/01 Jam #1.mp3"
    When the show is initialized with format "mp3"
    Then track 1 should have the URL "https://archive.org/download/gd1977-05-08/disc%201/01%20Jam%20%231.mp3"
    And track 1 should have the filename "disc 1/01 Jam #1.mp3"

  Scenario: An unknown show ID is reported as not found
    Given an invalid show ID "invalid-show-id-12345"
    When the client queries the show info with error handling
    Then it should raise a show not found error
    And the error message should mention "invalid-show-id-12345"

  Scenario Outline: archive.org failing is reported as an upstream error
    Given archive.org responds with status <status>
    When the client queries the show info with error handling
    Then it should raise an upstream error

    Examples:
      | status |
      | 500    |
      | 503    |

  Scenario: archive.org timing out is reported as an upstream error
    Given a show ID that causes network timeout
    When the client queries the show info with error handling
    Then it should raise an upstream error
