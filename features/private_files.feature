Feature: Private archive.org files
  archive.org can lock some files in a show by marking them private.
  Downloading a locked file fails with a 401, so locked files should
  never become tracks or count as an available format.

  Scenario: Locked files are left out of the tracks
    Given a show whose flac files are private
    When the show is initialized with format "flac"
    Then the show should have an empty tracks list

  Scenario: Open files in the same show still come through
    Given a show whose flac files are private
    When the show is initialized with format "mp3"
    Then only mp3 tracks should be included

  Scenario: A locked format is not listed as available
    Given a show whose flac files are private
    When the show is initialized with format "flac"
    Then the available formats should be "mp3"

  Scenario: Files marked as not private are kept
    Given a show whose files are all marked private "false"
    When the show is initialized with format "flac"
    Then only flac tracks should be included
    And the available formats should be "flac, mp3"

  Scenario: A show with every file locked has nothing available
    Given a show where every audio file is private
    When the show is initialized with format "mp3"
    Then the show should have an empty tracks list
    And the available formats should be ""

  Scenario: A format with any locked file is dropped entirely
    Given a show where one flac file is private
    When the show is initialized with format "flac"
    Then the show should have an empty tracks list
    And the available formats should be "mp3"

  Scenario: One locked flac file leaves the mp3s alone
    Given a show where one flac file is private
    When the show is initialized with format "mp3"
    Then only mp3 tracks should be included