Feature: Track length edge cases
  archive.org reports length as seconds ("396.78") on some files and
  clock time ("06:36") on others, often for the same track in two
  formats. The gem hands back seconds either way (see show_lookup.feature).
  These scenarios pin down what reaches --json, and leave a length
  empty when it isn't a real clock time instead of guessing.

  Scenario: A clock-time length reaches --json as seconds
    Given I have valid arguments "--id gd1977-05-08 --format mp3 --json" where track 1 has length "06:36"
    When I run the DeadList CLI for JSON
    Then the output should be a JSON list of 1 show
    And JSON track 1 should have a length of 396 seconds

  Scenario: Minutes can run past 59 when there is no hours part
    Given a show with a track of length "75:00"
    When the show is initialized with format "mp3"
    Then track 1 should have a length of 4500 seconds

  Scenario Outline: A length that isn't a real clock time is left empty
    Given a show with a track of length "<reported>"
    When the show is initialized with format "mp3"
    Then track 1 should have no length

    Examples:
      | reported | why                          |
      | -5       | negative                     |
      | 06:75    | seconds past 59              |
      | 1:75:00  | minutes past 59              |
      | 1:2:3:4  | more than hours:mins:secs    |
      | 0x1A     | hex, not a number of seconds |
