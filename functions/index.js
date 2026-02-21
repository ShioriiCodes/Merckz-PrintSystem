const crypto = require("crypto");
const admin = require("firebase-admin");
const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { onUserCreated } = require("firebase-functions/v2/auth");

admin.initializeApp();

function isNonEmptyString(v) {
  return typeof v === "string" && v.trim().length > 0;
}

function normalizeEmail(email) {
  return String(email || "").trim().toLowerCase();
}

exports.onAuthCreate = onUserCreated(async (event) => {
  const user = event.data;
  const uid = user && user.uid ? String(user.uid) : "";
  if (!uid) return;

  const userRef = admin.firestore().collection("users").doc(uid);
  const snap = await userRef.get();
  if (snap.exists) return; // Idempotent: never overwrite existing profile

  const defaultRole =
    (process.env.DEFAULT_NEW_USER_ROLE || "staff").trim().toLowerCase() ||
    "staff";

  await userRef.set({
    fullName: "",
    email: user.email || "",
    role: defaultRole,
    branchId: "",
    isActive: true,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
});

function generateTempPassword(length = 12) {
  // Copy-friendly (no ambiguous chars), still high-entropy.
  const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789";
  const bytes = crypto.randomBytes(length);
  let out = "";
  for (let i = 0; i < length; i++) {
    out += alphabet[bytes[i] % alphabet.length];
  }
  return out;
}

async function assertCallerIsActiveAdmin(uid) {
  const doc = await admin.firestore().collection("users").doc(uid).get();
  if (!doc.exists) {
    throw new HttpsError("permission-denied", "Admin profile not found.");
  }
  const data = doc.data() || {};
  if (data.role !== "admin" || data.isActive !== true) {
    throw new HttpsError("permission-denied", "Admin access required.");
  }
}

exports.createUser = onCall(
  {
    // Keep default region unless you explicitly deploy elsewhere.
    // region: "us-central1",
  },
  async (request) => {
    const callerUid = request.auth && request.auth.uid;
    if (!callerUid) {
      throw new HttpsError("unauthenticated", "You must be signed in.");
    }

    await assertCallerIsActiveAdmin(callerUid);

    const data = request.data || {};

    const fullName = String(data.fullName || "").trim();
    const email = normalizeEmail(data.email);
    const role = String(data.role || "").trim().toLowerCase();
    const branchId = String(data.branchId || "").trim();
    const isActive = typeof data.isActive === "boolean" ? data.isActive : true;
    const tempPasswordRaw =
      typeof data.tempPassword === "string" ? data.tempPassword : "";
    const tempPassword = tempPasswordRaw.trim();

    if (!isNonEmptyString(fullName)) {
      throw new HttpsError("invalid-argument", "fullName is required.");
    }
    if (!isNonEmptyString(email) || !email.includes("@")) {
      throw new HttpsError("invalid-argument", "A valid email is required.");
    }
    if (!["manager", "staff"].includes(role)) {
      throw new HttpsError(
        "invalid-argument",
        'role must be either "manager" or "staff".'
      );
    }
    if (!isNonEmptyString(branchId)) {
      throw new HttpsError("invalid-argument", "branchId is required.");
    }

    const usedGeneratedPassword = tempPassword.length === 0;
    const passwordToUse = usedGeneratedPassword
      ? generateTempPassword(12)
      : tempPassword;

    if (passwordToUse.length < 8) {
      throw new HttpsError(
        "invalid-argument",
        "tempPassword must be at least 8 characters (or leave blank to auto-generate)."
      );
    }

    let newUid = null;
    try {
      const userRecord = await admin.auth().createUser({
        email,
        password: passwordToUse,
        displayName: fullName,
        disabled: !isActive,
      });
      newUid = userRecord.uid;

      await admin
        .firestore()
        .collection("users")
        .doc(newUid)
        .set({
          fullName,
          email,
          role,
          branchId,
          isActive,
          createdAt: admin.firestore.Timestamp.now(),
        });

      return {
        ok: true,
        uid: newUid,
        // Only return password when auto-generated (avoid echoing explicit input).
        tempPassword: usedGeneratedPassword ? passwordToUse : null,
      };
    } catch (err) {
      // Best-effort cleanup if Firestore write failed after Auth create.
      if (newUid) {
        try {
          await admin.auth().deleteUser(newUid);
        } catch (_) {
          // Ignore cleanup failures.
        }
      }

      const code = err && err.code ? String(err.code) : "";
      if (code === "auth/email-already-exists") {
        throw new HttpsError("already-exists", "Email is already in use.");
      }
      throw new HttpsError(
        "internal",
        "Failed to create user. Please try again."
      );
    }
  }
);

