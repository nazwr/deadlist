# Object to handle Show data and the array of Track objects to be used in downloading.
class Show
    AUDIO_FORMATS = %w[mp3 flac ogg m4a].freeze

    attr_reader :name, :venue, :date, :location, :duration, :transferred_by, :tracks, :available_formats

    def initialize(show_id, format, logger: Logger.new($stdout))
        @logger = logger
        @show_id = show_id
        @format = format
        @name = nil
        @date = nil
        @location = nil
        @venue = nil
        @duration = nil
        @transferred_by = nil
        @url = nil
        @tracks = nil
        @available_formats = []

        set_show_info
    end

    # Initializes a Downloader and passes track details
    def download_tracks(path)
        dl = Downloader.new(path, @format, logger: @logger)
        succesful_downloads = 0

        @tracks.each do |track|
            @logger.info "⬇️ Downloading #{track.pos} - #{track.title}..."

            if dl.get(track)
                succesful_downloads += 1
            end

            @logger.info "⚡️ #{track.pos} - #{track.title} downloaded successfully"
        end

        @logger.info "✅ Downloaded #{succesful_downloads}/#{@tracks.length} tracks successfully!"
    end

    # Plain-data version of the show, for callers that serialize it
    def to_h
        {
            identifier: @show_id,
            date: @date,
            venue: @venue,
            location: @location,
            transferred_by: @transferred_by,
            duration: @duration,
            format: @format,
            tracks: @tracks.map(&:to_h)
        }
    end

    private

    # On initialization, show variables are extracted from the HTML data scraped by the Client.
    def set_show_info
        show_data = Client.new.query_show_info(@show_id)

        @date = show_data[:date]
        @location = show_data[:location]
        @venue = show_data[:venue]
        @duration = show_data[:duration]
        @transferred_by = show_data[:transferred_by]
        @name = "#{show_data[:date]} - #{show_data[:venue]} - #{show_data[:location]}"
        @tracks = set_tracks(show_data[:files])
        @url = "https://archive.org/metadata/#{show_data[:dir]}/"

        @logger.info "🌹💀 Show #{name} found!"
    end
    
    # Converts track lists to Track objects
    def set_tracks(files)
        all_audio = files.select { |file| audio_file?(file) }
        # A format with any locked file would download incomplete, so drop all of it
        locked_formats = all_audio.select { |file| private_file?(file) }.map { |file| extension(file) }
        open_audio = all_audio.reject { |file| locked_formats.include?(extension(file)) }

        @available_formats = open_audio.map { |file| extension(file) }.uniq.sort
        audio_files = open_audio.select { |file| matches_format?(file, @format) }

        if audio_files.empty?
            @logger.error "❌ No #{@format} files found"
            return []
        end
  
        @tracks = audio_files.map.with_index(1) { |track, index| Track.new(track, index, @show_id) }
    end

    def audio_file?(file)
        AUDIO_FORMATS.include?(extension(file))
    end

    def matches_format?(file, format)
        extension(file) == format
    end

    # archive.org marks locked files with the text "true"
    def private_file?(file)
        file["private"].to_s == "true"
    end

    def extension(file)
        File.extname(file["name"]).delete('.').downcase
    end
end