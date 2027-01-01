# frozen_string_literal: true

require 'test_helper'

class ApplicationHelperTest < ActionView::TestCase
  test 'a link saved with an unsafe scheme is rendered without it' do
    assert_equal '#', rendered_link('javascript://x/%0aalert(1)')['href']
  end

  test 'a web link keeps its url' do
    assert_equal 'https://example.com', rendered_link('https://example.com')['href']
  end

  private

  def rendered_link(url)
    link = Link.new(linkable: questions(:rails), name: 'x', url: url)
    link.save!(validate: false)
    Nokogiri::HTML.fragment(render(partial: 'links/link', locals: { link: link })).at_css('a')
  end
end
