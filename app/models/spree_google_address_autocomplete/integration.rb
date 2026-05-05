# frozen_string_literal: true

module SpreeGoogleAddressAutocomplete
  class Integration < ::Spree::Integration
    # Public/browser key — exposed via storefront API. Restrict it to your
    # storefront's HTTP referrer + the Places & Maps JS APIs in Google Cloud.
    preference :browser_api_key, :string

    # Comma-separated ISO-2 country codes (e.g. "ZA,ZW,NA"). Empty = global.
    preference :allowed_countries, :string, default: ''

    # Place result type: 'address' (default), 'geocode', or 'establishment'.
    preference :place_type, :string, default: 'address'

    # Bias results to the storefront default-locale's language.
    preference :language, :string, default: 'en'

    # Toggle to disable autocomplete without removing the integration.
    preference :enabled_on_storefront, :boolean, default: true
    preference :enabled_on_admin,      :boolean, default: false

    def self.integration_name  = 'Google Address Autocomplete'
    def self.integration_group = 'admin.integration_groups.address'
    def self.integration_key   = 'google_address_autocomplete'
    def self.icon_path = nil

    def enabled_for_storefront?
      active? && preferred_browser_api_key.present? && preferred_enabled_on_storefront
    end

    def enabled_for_admin?
      active? && preferred_browser_api_key.present? && preferred_enabled_on_admin
    end

    def can_connect?
      return true if preferred_browser_api_key.blank?
      # Cheapest "is this a key" check — Google doesn't have a free
      # validate-key endpoint; we just sanity-check the format.
      unless preferred_browser_api_key.to_s.match?(/\AAIza[0-9A-Za-z_\-]{30,}\z/)
        self.connection_error_message = "Browser API key doesn't look like a Google API key (expected to start with 'AIza')"
        return false
      end
      true
    end

    def country_list
      preferred_allowed_countries.to_s.split(',').map(&:strip).reject(&:empty?)
    end
  end
end
