# frozen_string_literal: true

module Spree
  module Api
    module V3
      module Store
        class GoogleAddressAutocompleteController < Spree::Api::V3::Store::BaseController
          def show
            integration = SpreeGoogleAddressAutocomplete::Integration.find_by(store_id: current_store.id)

            if integration&.enabled_for_storefront?
              render json: {
                enabled:     true,
                api_key:     integration.preferred_browser_api_key,
                place_type:  integration.preferred_place_type,
                language:    integration.preferred_language,
                countries:   integration.country_list
              }
            else
              render json: { enabled: false }
            end
          end
        end
      end
    end
  end
end
