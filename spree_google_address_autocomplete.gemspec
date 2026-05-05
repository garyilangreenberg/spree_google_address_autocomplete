# frozen_string_literal: true

require_relative 'lib/spree_google_address_autocomplete/version'

Gem::Specification.new do |s|
  s.name        = 'spree_google_address_autocomplete'
  s.version     = SpreeGoogleAddressAutocomplete::VERSION
  s.summary     = 'Google Places address autocomplete for Spree Commerce'
  s.description = 'Adds a Google Places integration in Spree admin and a ' \
                  'public Store API endpoint so storefronts can fetch the ' \
                  'browser API key and country/type filters at runtime.'
  s.license     = 'BSD-3-Clause'

  s.author      = 'Uni-Tech Holdings'
  s.email       = 'dev@uth.co.za'
  s.homepage    = 'https://github.com/uth/spree_google_address_autocomplete'

  s.required_ruby_version = '>= 3.2.0'

  s.files       = Dir['{app,config,db,lib}/**/*', 'LICENSE', 'README.md']
  s.require_paths = ['lib']

  s.add_dependency 'spree_core',  '>= 5.4.0', '< 6.0'
  s.add_dependency 'spree_admin', '>= 5.4.0', '< 6.0'
end
