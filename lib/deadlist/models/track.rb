require 'erb'

class Track
  BASE_DOWNLOAD_URL = 'https://archive.org/download'

  attr_reader :pos, :title, :filename, :url, :length

  def initialize(track_data, index, show_id)
    @pos = track_data["track"] || index
    @title = track_data["title"]
    @filename = track_data["name"]
    @url = "#{BASE_DOWNLOAD_URL}/#{encode_path(show_id)}/#{encode_path(@filename)}"
    @length = parse_length(track_data["length"])
  end

  def to_h
    { position: pos.to_i, title: title, filename: filename, url: url, length: length }
  end

  private

  # Percent-encodes each part of a path, keeping the slashes between them
  def encode_path(path)
    path.split('/', -1).map { |part| ERB::Util.url_encode(part) }.join('/')
  end

  # archive.org reports seconds ("305.12") or clock time ("05:05", "1:02:03")
  def parse_length(value)
    parts = value.to_s.split(':', -1).map { |part| Float(part, exception: false) }
    return nil if parts.empty? || parts.include?(nil)

    parts.reduce(0) { |total, part| total * 60 + part }.to_f
  end
end
