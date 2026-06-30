import * as admin from 'firebase-admin';

// In a real production app, you would use a service account key file
// For this task, I'll assume the environment variables are set up
// or the default credentials are available.

if (!admin.apps.length) {
  admin.initializeApp({
    // credential: admin.credential.cert(serviceAccount),
    // Or if running in GCP:
    credential: admin.credential.applicationDefault(),
  });
}

export const auth = admin.auth();
export const messaging = admin.messaging();
export const storage = admin.storage();
