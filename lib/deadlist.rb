require 'httparty'
require 'json'
require 'open-uri'
require 'logger'

require_relative 'deadlist/version'
require_relative 'deadlist/cli'

# Main DeadList class.
class DeadList
    attr_reader :current_version

    def initialize(logger: Logger.new($stdout))
      @logger = logger
      @logger.level = Logger::INFO  # Default level
      @logger.formatter = proc do |severity, datetime, progname, msg|
          "#{msg}\n"
      end
      @current_version = VERSION
    end

    def run(argv = ARGV)
      # Parse arguments to get show IDs and options
      parsed_args = ArgumentParser.parse(argv, @current_version)
      show_ids = parsed_args[:ids]

      # Check for --quiet flag and adjust logger level
      if parsed_args[:quiet]
          @logger.level = Logger::ERROR
      end

      # Standard output carries only the JSON, so just errors are logged, to standard error
      if parsed_args[:json]
          @logger.reopen($stderr)
          @logger.level = Logger::ERROR
      end

      shows = []

      # Process each show
      show_ids.each_with_index do |show_id, index|
        @logger.info "📻 Processing show #{index + 1}/#{show_ids.count}: #{show_id}"

        # Build arguments for this specific show
        show_argv = ['--id', show_id, '--format', parsed_args[:format]]
        show_argv += ['--directory', parsed_args[:directory]] if parsed_args[:directory]
        show_argv += ['--quiet'] if parsed_args[:quiet]
        show_argv += ['--links-only'] if parsed_args[:links_only]

        # Create CLI session for this show
        session = CLI.new(@current_version, show_argv, logger: @logger)

        # Scrape links and metadata for given show
        session.create_show

        # The lookup failed and has already been reported
        next unless session.show

        # Check if show has tracks in requested format
        if session.show.tracks.empty?
          @logger.error "❌ #{show_id} not available in #{parsed_args[:format]} format"
          if session.show.available_formats && !session.show.available_formats.empty?
            @logger.error "   Available formats: #{session.show.available_formats.join(', ')}"
          end
          @logger.error "   Skipping..."
          next  # Skip to next show
        end

        if parsed_args[:json]
          shows << session.show.to_h
        else
          # Create folder and begin track downloads
          session.download_show
        end
      end

      puts JSON.pretty_generate(shows) if parsed_args[:json]
    end
end

# Run DeadList
if __FILE__ == $0
  DeadList.new.run
  puts "\n"
end
