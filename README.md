# Spree Google Address Autocomplete

Google Places address-autocomplete integration for Spree Commerce 5.4+.

## Architecture

Spree 5's storefront is a separate Next.js app, so address autocomplete is fundamentally a frontend feature. This gem provides:

- **Spree admin integration** at `/admin/integrations` (under Address group): browser API key, country filter, place type, language, on/off toggles for storefront and admin
- **Public Store API** at `GET /api/v3/store/google_address_autocomplete` returning the browser key + filters
- **Next.js component snippet** in [docs/NEXTJS_INTEGRATION.md](docs/NEXTJS_INTEGRATION.md) — drop-in `<AddressAutocomplete>` that wires up Google Places to your existing address form

## Install

```ruby
gem 'spree_google_address_autocomplete', git: 'https://github.com/uth/spree_google_address_autocomplete.git'
```

No migration — uses Spree's built-in `spree_integrations` table. Just bundle and restart.

## Configure

1. **Admin → Integrations → Google Address Autocomplete**
2. Browser API Key — get from [Google Cloud Console → APIs & Services → Credentials](https://console.cloud.google.com/apis/credentials). Restrict it to:
   - **HTTP referrers**: your storefront domain(s)
   - **API restrictions**: Maps JavaScript API + Places API only
3. **Allowed countries** — comma-separated ISO-2 codes (e.g. `ZA,ZW`). Empty = global.
4. **Place type** — usually `address`. Use `establishment` for business pickers.
5. Tick **Active** + **Enabled on storefront**, save.

## Storefront wiring

See [docs/NEXTJS_INTEGRATION.md](docs/NEXTJS_INTEGRATION.md) for a copy-pasteable `<AddressAutocomplete>` component.

## License

BSD-3-Clause.
