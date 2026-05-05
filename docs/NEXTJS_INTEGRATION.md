# Google Address Autocomplete — Next.js storefront integration

The gem exposes one public API endpoint:

```
GET /api/v3/store/google_address_autocomplete
→ { "enabled": true,
    "api_key": "AIza...",
    "place_type": "address",
    "language": "en",
    "countries": ["ZA"] }
```

Storefront fetches this, loads the Google Maps JS, and wires up the address inputs.

## 1. Fetch config (server component)

```ts
// apps/storefront/src/lib/data/google-autocomplete.ts
import "server-only";

export interface GoogleAutocompleteConfig {
  enabled: boolean;
  api_key?: string;
  place_type?: string;
  language?: string;
  countries?: string[];
}

export async function getAutocompleteConfig(): Promise<GoogleAutocompleteConfig> {
  const res = await fetch(
    `${process.env.SPREE_API_URL}/api/v3/store/google_address_autocomplete`,
    {
      headers: { "X-Spree-Api-Key": process.env.SPREE_PUBLISHABLE_KEY! },
      next: { revalidate: 300 }
    }
  );
  if (!res.ok) return { enabled: false };
  return res.json();
}
```

## 2. Loader hook (client component)

```tsx
// apps/storefront/src/components/AddressAutocomplete.tsx
"use client";
import Script from "next/script";
import { useEffect, useRef } from "react";

interface ParsedAddress {
  address1: string;
  address2: string;
  city: string;
  state: string;       // long form, e.g. "Gauteng"
  state_code: string;  // short form, e.g. "GP"
  country: string;     // ISO-2
  zipcode: string;
}

interface Props {
  config: { api_key: string; place_type: string; language: string; countries: string[] };
  onSelect: (a: ParsedAddress) => void;
  defaultValue?: string;
}

declare global {
  interface Window { google?: any; }
}

export function AddressAutocomplete({ config, onSelect, defaultValue }: Props) {
  const inputRef = useRef<HTMLInputElement>(null);
  const initialized = useRef(false);

  useEffect(() => {
    if (initialized.current || !window.google?.maps?.places || !inputRef.current) return;
    initialized.current = true;

    const opts: google.maps.places.AutocompleteOptions = {
      types: [config.place_type || "address"],
      fields: ["address_components", "formatted_address"]
    };
    if (config.countries?.length) {
      opts.componentRestrictions = { country: config.countries.map(c => c.toLowerCase()) };
    }

    const ac = new window.google.maps.places.Autocomplete(inputRef.current, opts);
    ac.addListener("place_changed", () => onSelect(parsePlace(ac.getPlace())));
  }, [config, onSelect]);

  return (
    <>
      <Script
        src={`https://maps.googleapis.com/maps/api/js?key=${config.api_key}&libraries=places&language=${config.language}`}
        strategy="afterInteractive"
      />
      <input ref={inputRef} defaultValue={defaultValue} placeholder="Start typing your address" />
    </>
  );
}

function parsePlace(place: google.maps.places.PlaceResult): ParsedAddress {
  const get = (type: string, short = false) =>
    place.address_components?.find(c => c.types.includes(type))?.[short ? "short_name" : "long_name"] ?? "";

  const street_number = get("street_number");
  const route = get("route");
  return {
    address1: [street_number, route].filter(Boolean).join(" "),
    address2: get("subpremise") || get("sublocality") || "",
    city:       get("locality") || get("postal_town"),
    state:      get("administrative_area_level_1"),
    state_code: get("administrative_area_level_1", true),
    country:    get("country", true),
    zipcode:    get("postal_code")
  };
}
```

## 3. Wire it into your address form

In your address form server component:

```tsx
import { getAutocompleteConfig } from "@/lib/data/google-autocomplete";
import { AddressAutocomplete } from "@/components/AddressAutocomplete";
import { AddressFormFields } from "./AddressFormFields";  // your existing form

export default async function AddressFormPage() {
  const config = await getAutocompleteConfig();
  return (
    <form>
      {config.enabled && (
        <AddressAutocomplete
          config={config as any}
          onSelect={(a) => {
            // populate the form fields — depends on your state library
            // e.g. with react-hook-form: setValue("address1", a.address1) etc.
          }}
        />
      )}
      <AddressFormFields />
    </form>
  );
}
```

## Security notes

- The browser API key is **public** — restrict it in Google Cloud Console:
  - **HTTP referrers** → your storefront domains
  - **API restrictions** → Maps JavaScript API + Places API only
- This gem never returns the key to anyone without a valid Spree publishable token, but anyone who hits your storefront sees it (that's how all browser keys work).
- For server-side geocoding (if you add it later), use a **separate** server-only key with no referrer restriction.
