require 'erb'

class Track
  BASE_DOWNLOAD_URL = 'https://archive.org/download'
  # Plain seconds, mm:ss or h:mm:ss, with parts after the first no higher than 59
  CLOCK_TIME = /\A\d+(:[0-5]?\d){0,2}(\.\d+)?\z/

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

  # archive.org reports seconds ("305.12") or clock time ("05:05", "1:02:03").
  # The first part can be any size, so "75:00" is 75 minutes.
  def parse_length(value)
    match = CLOCK_TIME.match(value.to_s)
    return nil unless match

    match[0].split(':').reduce(0) { |total, part| total * 60 + part.to_f }.to_f
  end
end
