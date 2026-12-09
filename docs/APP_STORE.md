# App Store listing ("Namaz Vakti Pano", iOS + macOS)

Settings for App Store Connect. Turkish is the primary language; the Turkish store texts are
data in `docs/app_store_listing_tr.txt`. Limits checked: subtitle ≤30, promotional ≤170,
keywords ≤100 characters. Keep in sync with the app and with `site/privacy.html`.

## App Information
- **Name**: Namaz Vakti Pano ("Namaz Vakti" was taken)
- **Subtitle**: see `docs/app_store_listing_tr.txt`
- **Category**: Lifestyle (primary), Reference (secondary)
- **Privacy Policy URL**: https://prayer-times-tv.vercel.app/privacy
- **Age rating**: answer "None" to every question → 4+
- **Content rights**: no third-party content requiring rights (Diyanet times are public; Quran
  text/meal and recordings per docs/DECISIONS.md)

## Version page
- **Promotional text**, **Keywords**, **Description**: Turkish copy in
  `docs/app_store_listing_tr.txt` (kept out of the Markdown docs, which are English).
- **Support URL**: https://prayer-times-tv.vercel.app
- **Marketing URL**: https://prayer-times-tv.vercel.app
- **Copyright**: in `docs/app_store_listing_tr.txt` (the owner's name)

## App Privacy (Data Collection) — matches site/privacy.html §4
Answer "Yes, we collect data", then:
| Data type | Use | Linked to user | Tracking |
|---|---|---|---|
| Identifiers → **Device ID** (random install id the app makes) | Analytics | No | No |
| Usage Data → **Product Interaction** (version, design, theme, font) | Analytics | No | No |
| Location → **Coarse Location** (the chosen district) | Analytics | No | No |
Nothing else (no contact info, no precise location — "use my location" stays on the device).

## Screenshots (to do after the phone layout)
Required: iPhone 6.9" (1320×2868) and iPad 13" (2064×2752); Mac 1280×800 or larger (16:10).
