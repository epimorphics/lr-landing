# frozen_string_literal: true

require 'test_helper'

class LandingTest < ActionDispatch::IntegrationTest
  test 'landing page main content' do
    get('/', params: { lang: 'en' })
    assert_select 'h1', 'Open Data'
    assert_select 'main p', /HM Land Registry/
  end

  test 'landing page in Welsh' do
    get('/', params: { lang: 'cy' })

    assert_select 'h1', 'Data Agored'
    assert_select 'main p', /Mae Cofrestrfa Tir/
  end

  test 'landing page without a supported browser language falls back to English' do
    get '/'
    assert_select 'h1', 'Open Data'

    get '/', headers: { 'Accept-Language' => 'fr' }
    assert_select 'h1', 'Open Data'
  end

  test 'data enquiries go to the one contact address in both languages' do
    %w[en cy].each do |lang|
      get('/', params: { lang: })

      assert_equal ["mailto:#{Rails.application.config.contact_email_address}"],
                   css_select('a[href^="mailto:"]').pluck('href').uniq, "lang=#{lang}"
    end
  end

  test 'version number is visible' do
    get('/', params: { lang: 'en' })
    assert_select '.o-version', /#{Version::VERSION}/
  end
end
