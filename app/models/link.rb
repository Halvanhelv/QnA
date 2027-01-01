# frozen_string_literal: true

class Link < ApplicationRecord
  belongs_to :linkable, polymorphic: true

  validates :name, :url, presence: true
  validate :url_must_be_http, if: :url?

  def gist?
    URI.parse(url).host.include?('gist')
  end

  def get_gist
    client = Octokit::Client.new
    gist_id = URI.parse(url).path.split('/').last
    client.gist(gist_id)
  end

  # Gist files for display; a GitHub outage must not break page rendering.
  def gist_files
    Rails.cache.fetch(['gist', url], expires_in: 1.hour) do
      get_gist.files.to_h.transform_values { |file| file[:content] }
    end
  rescue Octokit::Error, Faraday::Error
    {}
  end

  private

  # Rendered as an href, so schemes like javascript: must never be saved.
  def url_must_be_http
    uri = URI.parse(url)
    errors.add(:url, :invalid) unless uri.is_a?(URI::HTTP) && uri.host.present?
  rescue URI::InvalidURIError
    errors.add(:url, :invalid)
  end
end
