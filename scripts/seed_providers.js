#!/usr/bin/env node
/**
 * ForiMadad — Firestore seed script.
 *
 * Writes the 7 sample providers from seed/providers.json into the
 * `providers` collection using the Firebase Admin SDK (server-side, so it
 * bypasses security rules — exactly how real providers get added manually).
 *
 * Setup:
 *   1. cd scripts && npm install firebase-admin   (or: npm install firebase-admin inside scripts/)
 *   2. Download your Firebase service account key:
 *      Firebase Console → Project settings → Service accounts →
 *      "Generate new private key" → save as serviceAccountKey.json
 *      (Put it anywhere OUTSIDE the project or inside scripts/ — it's git-ignored.)
 *   3. Run:
 *      node scripts/seed_providers.js path/to/serviceAccountKey.json
 */
const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

const serviceAccountPath = process.argv[2];
if (!serviceAccountPath) {
  console.error(
    'Usage: node scripts/seed_providers.js path/to/serviceAccountKey.json'
  );
  process.exit(1);
}

const providers = JSON.parse(
  fs.readFileSync(path.join(__dirname, '..', 'seed', 'providers.json'), 'utf8')
);
const serviceAccount = JSON.parse(
  fs.readFileSync(path.resolve(serviceAccountPath), 'utf8')
);

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

(async () => {
  const batch = db.batch();
  const ids = [];
  for (const provider of providers) {
    const docRef = db.collection('providers').doc();
    // Ensure location fields are proper numbers, not strings.
    const data = {
      name: String(provider.name),
      phone: String(provider.phone),
      skills: Array.isArray(provider.skills) ? provider.skills : [],
      bio: String(provider.bio || ''),
      profileImageUrl: String(provider.profileImageUrl || ''),
      rating: Number(provider.rating) || 0,
      latitude: Number(provider.latitude),
      longitude: Number(provider.longitude),
      address: String(provider.address),
      availabilityStatus: String(provider.availabilityStatus || 'Available Today'),
    };
    batch.set(docRef, data);
    ids.push(docRef.id);
  }
  await batch.commit();
  console.log(`Seeded ${providers.length} providers into 'providers':`);
  ids.forEach((id, i) => console.log(`  ${i + 1}. ${id}`));
  console.log('\nDone. Open the app — categories will now show providers.');
  process.exit(0);
})().catch((err) => {
  console.error('Seeding failed:', err.message);
  process.exit(1);
});
