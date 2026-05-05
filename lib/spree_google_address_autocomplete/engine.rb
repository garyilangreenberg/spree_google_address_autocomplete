# frozen_string_literal: true

module SpreeGoogleAddressAutocomplete
  class Engine < Rails::Engine
    engine_name 'spree_google_address_autocomplete'

    config.autoload_paths += %W[#{config.root}/lib]

    initializer 'spree_google_address_autocomplete.add_routes', after: :add_routing_paths do |app|
      app.routes.append do
        # Public read-only endpoint so the Next.js storefront can fetch the
        # browser API key and config at runtime. The server-only key is
        # NEVER returned by this endpoint.
        get '/api/v3/store/google_address_autocomplete',
            to: 'spree/api/v3/store/google_address_autocomplete#show',
            defaults: { format: :json }
      end
    end

    config.after_initialize do
      Rails.application.config.spree.integrations ||= []
      unless Rails.application.config.spree.integrations.include?(SpreeGoogleAddressAutocomplete::Integration)
        Rails.application.config.spree.integrations << SpreeGoogleAddressAutocomplete::Integration
      end
    end

    config.to_prepare do
      Dir.glob(SpreeGoogleAddressAutocomplete::Engine.root.join('app/**/*_decorator*.rb')).each do |c|
        Rails.configuration.cache_classes ? require(c) : load(c)
      end
    end
  end
end
