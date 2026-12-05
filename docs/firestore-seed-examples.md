# Firestore Seed Examples

You can seed sample providers either with the script (`scripts/seed_providers.js`,
recommended) or manually in the **Firebase Console → Firestore**, as shown below.

## Collection: `providers`

Each document is one provider. Field types matter — note that `skills` must be
an **array**, `rating` / `latitude` / `longitude` must be **numbers**.

| Field              | Type     | Example                                        |
| ------------------ | -------- | ---------------------------------------------- |
| `name`             | string   | `Hassan Electric Services`                     |
| `phone`            | string   | `+923001234567` (used for tel: & wa.me links)  |
| `skills`           | array    | `["electrician", "ac_technician"]`             |
| `bio`              | string   | `Expert electrician with 12+ years...`         |
| `profileImageUrl`  | string   | `https://i.pravatar.cc/400?img=12`             |
| `rating`           | number   | `4.9` (static/seeded — no submission)          |
| `latitude`         | number   | `31.5204`                                      |
| `longitude`        | number   | `74.3587`                                      |
| `address`          | string   | `Shop #14, Main Boulevard, Gulberg III, Lahore`|
| `availabilityStatus` | string | `Available Today`                              |

### Valid skill ids (must match `lib/core/constants/categories.dart`)

```
electrician, plumber, tutor, barber, ac_technician, painter, maid_cleaner
```

A provider can belong to **multiple categories** — just list multiple ids in
`skills` (e.g. `["ac_technician", "electrician"]`). The app queries them with
Firestore `array-contains`, so a provider appears in every matching category.

### Example document (for manual console entry)

```json
{
  "name": "Hassan Electric Services",
  "phone": "+923001234567",
  "skills": ["electrician", "ac_technician"],
  "bio": "Expert electrician with 12+ years of experience. Same-day response.",
  "profileImageUrl": "https://i.pravatar.cc/400?img=12",
  "rating": 4.9,
  "latitude": 31.5204,
  "longitude": 74.3587,
  "address": "Shop #14, Main Boulevard, Gulberg III, Lahore",
  "availabilityStatus": "Available Today"
}
```

> Tip: `seed/providers.json` already contains 7 ready-made providers covering
> different category combinations (multi-skill, weekend-only, busy, etc).

## Collection: `users`

Created automatically when someone signs up. The app also writes to it when
favorites change — no manual seeding needed.

| Field                | Type    | Example                                   |
| -------------------- | ------- | ----------------------------------------- |
| `uid`                | string  | Firebase Auth uid (matches doc id)        |
| `email`              | string  | `a@b.com`                                 |
| `name`               | string  | `Ahmed Raza`                              |
| `favoriteProviderIds`| array   | `["ab12cd", "ef34gh"]` (provider doc ids) |
