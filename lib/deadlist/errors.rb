class DeadList
  class Error < StandardError; end

  # archive.org has no item with that identifier
  class ShowNotFoundError < Error; end

  # archive.org failed, timed out or could not be reached
  class UpstreamError < Error; end
end
