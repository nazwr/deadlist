require_relative '../errors'

# The Client class manages HTML scraping and parsing for the CLI and other classes above it. Any HTML work should be handled here.
class Client
    def query_show_info(show_id)
        url = "https://archive.org/metadata/#{show_id}"
        response = HTTParty.get(url)

        unless response.success?
            raise DeadList::UpstreamError, "API request failed: #{response.code}"
        end

        unless response["metadata"]
            raise DeadList::ShowNotFoundError, "Invalid show ID: #{show_id}"
        end

        show_data = {
            date: response["metadata"]["date"],
            location: response["metadata"]["coverage"],
            venue: response["metadata"]["venue"],
            transferred_by: response["metadata"]["transferer"],
            duration: response["metadata"]["runtime"],
            dir: response["metadata"]["identifier"],
            files: response["files"]
        }

        show_data
    rescue DeadList::Error
        raise
    rescue StandardError => e
        raise DeadList::UpstreamError, "Failed to fetch show data: #{e.message}"
    end
end