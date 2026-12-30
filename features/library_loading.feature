Feature: Library loading
  Requiring the gem should only load what its gemspec declares, so a
  clean install works.

  Scenario: Requiring deadlist does not load pry
    When deadlist is required in a fresh Ruby process
    Then pry should not be loaded
