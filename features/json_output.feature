Feature: JSON output
  The CLI can print a show as JSON instead of downloading it.
  The JSON has the same shape the Deadlist API returns from
  GET /shows/{identifier}/tracks, so the CLI doubles as a local
  check on what the API will serve. It always prints a list of
  shows, even for one ID, so scripts only handle one shape.

  Scenario: --json flag is parsed
    Given valid arguments with id "gd1977-05-08" and format "mp3" and --json flag
    When the arguments are parsed
    Then the parsed parameters should include json as true

  Scenario: One show ID still prints a list
    Given I have valid arguments "--id gd1977-05-08 --format mp3 --json"
    When I run the DeadList CLI for JSON
    Then the output should be a JSON list of 1 show

  Scenario: JSON output describes the show
    Given I have valid arguments "--id gd1977-05-08 --format mp3 --json"
    When I run the DeadList CLI for JSON
    Then the output should be a JSON list of 1 show
    And the JSON should have these keys: identifier, date, venue, location, transferred_by, duration, format, tracks
    And the JSON "venue" should be "Barton Hall, Cornell University"

  Scenario: JSON output lists each track with its URL
    Given I have valid arguments "--id gd1977-05-08 --format mp3 --json"
    When I run the DeadList CLI for JSON
    Then the output should be a JSON list of 1 show
    And the JSON should have 2 tracks
    And each JSON track should have these keys: position, title, length, filename, url
    And JSON track 1 should have the url "https://archive.org/download/gd1977-05-08/track01.mp3"

  Scenario: A track with no length from archive.org shows a null length
    Given I have valid arguments "--id gd1977-05-08 --format mp3 --json"
    When I run the DeadList CLI for JSON
    Then the output should be a JSON list of 1 show
    And JSON track 1 should have a null length

  Scenario: JSON output prints nothing but JSON
    Given I have valid arguments "--id gd1977-05-08 --format mp3 --json"
    When I run the DeadList CLI for JSON
    Then the output should be a JSON list of 1 show
    And it should not display the startup banner
    And it should not display info messages

  Scenario: JSON output downloads nothing
    Given I have valid arguments "--id gd1977-05-08 --format mp3 --json --directory tmp/json-test"
    When I run the DeadList CLI for JSON
    Then no downloads should be attempted
    And the directory "tmp/json-test" should not exist

  Scenario: Several show IDs print a list of shows
    Given I have valid arguments "--id gd1977-05-08,gd1978-05-05 --format mp3 --json"
    When I run the DeadList CLI for JSON
    Then the output should be a JSON list of 2 shows

  Scenario: An unknown show among several is skipped and the list stays valid
    Given I have valid arguments "--id gd1977-05-08,invalid-123 --format mp3 --json" where show "invalid-123" is unknown
    When I run the DeadList CLI for JSON
    Then the output should be a JSON list of 1 show
    And the error output should mention "Scraping failed"

  Scenario: An unknown show ID prints an empty list
    Given I have arguments with invalid show ID "--id invalid-123 --format mp3 --json"
    When I run the DeadList CLI for JSON
    Then the output should be a JSON list of 0 shows
    And the error output should mention "Scraping failed"

  Scenario: --json and --links-only cannot be used together
    Given valid arguments with id "gd1977-05-08" and format "mp3" and --json and --links-only flags
    When the arguments are parsed with error handling
    Then it should exit with an error about using --json with --links-only

  Scenario: A show with nothing in the requested format is skipped
    Given I have valid arguments "--id gd1977-05-08 --format flac --json"
    When I run the DeadList CLI for JSON
    Then the output should be a JSON list of 0 shows
    And the error output should mention "not available in flac format"

  Scenario: --quiet still prints the JSON
    Given I have valid arguments "--id gd1977-05-08 --format mp3 --json --quiet"
    When I run the DeadList CLI for JSON
    Then the output should be a JSON list of 1 show
