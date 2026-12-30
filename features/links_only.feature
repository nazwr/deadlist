Feature: Links-only mode
  The CLI can print a show's track links instead of downloading them.
  The directory option is ignored, so nothing is written to disk.

  Scenario: Links-only prints each track's URL
    Given I have valid arguments "--id gd1977-05-08 --format mp3 --links-only"
    When I run the DeadList CLI
    Then it should display "https://archive.org/download/gd1977-05-08/track01.mp3" message
    And it should display "https://archive.org/download/gd1977-05-08/track02.mp3" message
    And no downloads should be attempted

  Scenario: Links-only with a directory leaves the directory alone
    Given I have valid arguments "--id gd1977-05-08 --format mp3 --links-only --directory tmp/links-only-test"
    When I run the DeadList CLI
    Then no downloads should be attempted
    And the directory "tmp/links-only-test" should not exist

  Scenario: Links-only accepts a full archive.org URL
    Given I have valid arguments "--id https://archive.org/details/gd1977-05-08 --format mp3 --links-only"
    When I run the DeadList CLI
    Then it should display "https://archive.org/download/gd1977-05-08/track01.mp3" message

  Scenario: Links-only with an unknown show ID reports an error
    Given I have arguments with invalid show ID "--id invalid-123 --format mp3 --links-only"
    When I run the DeadList CLI
    Then it should display a scraping error message
    And no downloads should be attempted
    And the process should not crash

  Scenario: Without links-only the show still downloads
    Given I have valid arguments "--id gd1977-05-08 --format mp3"
    When I run the DeadList CLI
    Then it should initiate the download process
    And it should display "Downloaded 2/2 tracks successfully!" message

  Scenario: Links are still printed in quiet mode
    Given I have valid arguments "--id gd1977-05-08 --format mp3 --links-only --quiet"
    When I run the DeadList CLI
    Then it should display "https://archive.org/download/gd1977-05-08/track01.mp3" message
