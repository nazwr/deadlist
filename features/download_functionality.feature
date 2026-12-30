Feature: Download functionality
  The Downloader should correctly download tracks and handle errors
  Files should be saved with proper naming conventions

  Scenario: File naming convention
    Given a downloader with path "/tmp/shows/barton-hall" and format "mp3"
    And a track with position "1", title "New Minglewood Blues", and filename "track01.mp3"
    When the file is downloaded
    Then the file should be saved as "1 -- New Minglewood Blues.mp3"

  Scenario: File naming with special characters in title
    Given a downloader with path "/tmp/shows/test" and format "flac"
    And a track with position "5", title "Me & My Uncle > Big River", and filename "track05.flac"
    When the file is downloaded
    Then the file should be saved as "5 -- Me & My Uncle > Big River.flac"

  Scenario: Downloader fetches from the track's own URL
    Given a downloader with path "/tmp/shows/test" and format "mp3"
    And a track with URL "https://archive.org/download/gd1977-05-08/gd77-05-08d1t01.mp3"
    When the track is downloaded
    Then the downloader should request "https://archive.org/download/gd1977-05-08/gd77-05-08d1t01.mp3"
    And it should not build the URL itself

  Scenario: Downloader initialized with correct attributes
    Given a downloader with path "/tmp/test" and format "ogg"
    Then the downloader should have path "/tmp/test"
    And the downloader should have format "ogg"

  Scenario Outline: Only HTTPS URLs are downloaded
    Given a downloader with a track URL "<url>"
    When attempting to download
    Then the track should not be downloaded
    And it should display an error message about HTTPS URLs

    Examples:
      | url                                        |
      | ftp://archive.org/download/show/track.mp3  |
      | http://archive.org/download/show/track.mp3 |

  Scenario: Handle download errors gracefully
    Given a downloader with an invalid track URL
    When attempting to download
    Then it should catch the error
    And it should display an error message with track title

  Scenario: Multiple tracks download to same directory
    Given a downloader with path "/tmp/shows/test-show" and format "mp3"
    And multiple tracks to download
    When all tracks are downloaded
    Then all files should be in the same directory
    And each file should have a unique name based on position

  Scenario: File naming with slash in title
    Given a downloader with path "/tmp/shows/test" and format "mp3"
    And a track with position "3", title "Me & My Uncle / Big River", and filename "track03.mp3"
    When the file is downloaded
    Then the file should be saved as "3 -- Me & My Uncle - Big River.mp3"
  
  Scenario: File naming with disc 1 track
    Given a downloader with path "/tmp/shows/test" and format "mp3"
    And a track with position "1", title "Bertha", and filename "gd76-09-25d1t01.mp3"
    When the file is downloaded
    Then the file should be saved as "1-01 -- Bertha.mp3"

  Scenario: File naming with disc 2 track
    Given a downloader with path "/tmp/shows/test" and format "mp3"
    And a track with position "1", title "Let It Grow", and filename "gd76-09-25d2t01.mp3"
    When the file is downloaded
    Then the file should be saved as "2-01 -- Let It Grow.mp3"


  Scenario: Multi-disc track with no track number still downloads
    Given a downloader with path "/tmp/shows/test" and format "mp3"
    And a multi-disc track with no track number at list position 3 and filename "gd76-09-25d2t01.mp3"
    When the track is downloaded
    Then the download should succeed
    And it should be written to "/tmp/shows/test/2-03 -- Dark Star.mp3"
