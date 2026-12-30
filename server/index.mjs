import { createServer } from "node:http";
import { createHash, randomBytes, scryptSync, timingSafeEqual } from "node:crypto";
import { DatabaseSync } from "node:sqlite";
import { mkdirSync, readFileSync, existsSync, statSync } from "node:fs";
import { extname, join, normalize, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = resolve(fileURLToPath(new URL("..", import.meta.url)));
const DATA_DIR = process.env.HHC_DATA_DIR || join(ROOT, "data");
const DB_PATH = join(DATA_DIR, "hhc.sqlite");
const PORT = Number(process.env.PORT || 8787);
const SESSION_HOURS = 8;

mkdirSync(DATA_DIR, { recursive: true, mode: 0o700 });

const db = new DatabaseSync(DB_PATH);
db.exec(`
  PRAGMA journal_mode = WAL;
  PRAGMA foreign_keys = ON;
  CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    email TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL,
    agency_id TEXT,
    clinician_id TEXT,
    patient_id TEXT,
    display_name TEXT NOT NULL
  );
  CREATE TABLE IF NOT EXISTS sessions (
    token_hash TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    expires_at INTEGER NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id)
  );
  CREATE TABLE IF NOT EXISTS records (
    kind TEXT NOT NULL,
    id TEXT NOT NULL,
    agency_id TEXT,
    clinician_id TEXT,
    patient_id TEXT,
    body TEXT NOT NULL,
    PRIMARY KEY (kind, id)
  );
  CREATE TABLE IF NOT EXISTS audit_events (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    at TEXT NOT NULL,
    user_id TEXT,
    action TEXT NOT NULL,
    target TEXT,
    detail TEXT
  );
`);

function hashPassword(password, salt = randomBytes(16).toString("hex")) {
  const hash = scryptSync(password, salt, 32).toString("hex");
  return `${salt}:${hash}`;
}

function verifyPassword(password, stored) {
  const [salt, hash] = String(stored).split(":");
  if (!salt || !hash) return false;
  const next = scryptSync(password, salt, 32);
  const prev = Buffer.from(hash, "hex");
  return prev.length === next.length && timingSafeEqual(prev, next);
}

function sha256(value) {
  return createHash("sha256").update(value).digest("hex");
}

function audit(userId, action, target, detail) {
  db.prepare(
    "INSERT INTO audit_events (at, user_id, action, target, detail) VALUES (?, ?, ?, ?, ?)"
  ).run(new Date().toISOString(), userId || null, action, target || null, detail || null);
}

function upsertRecord(kind, row) {
  db.prepare(`
    INSERT INTO records (kind, id, agency_id, clinician_id, patient_id, body)
    VALUES (?, ?, ?, ?, ?, ?)
    ON CONFLICT(kind, id) DO UPDATE SET
      agency_id = excluded.agency_id,
      clinician_id = excluded.clinician_id,
      patient_id = excluded.patient_id,
      body = excluded.body
  `).run(
    kind,
    row.id,
    row.agencyId || row.agency_id || null,
    row.clinicianId || null,
    row.patientId || (kind === "patient" ? row.id : null),
    JSON.stringify(row)
  );
}

function loadSeedIfRequested() {
  const seedPath = process.env.HHC_LOCAL_SEED_PATH;
  if (!seedPath) return;
  const seed = JSON.parse(readFileSync(seedPath, "utf8"));
  for (const patient of seed.PATIENTS_DB || []) upsertRecord("patient", patient);
  for (const visit of seed.INIT_VISITS || []) upsertRecord("visit", visit);
  for (const referral of seed.INIT_REFERRALS || []) upsertRecord("referral", referral);
  for (const clinician of seed.CLINICIANS || []) upsertRecord("clinician", clinician);
  for (const agency of seed.AGENCIES || []) upsertRecord("agency", agency);
}

function ensureBootstrapUsers() {
  const password = process.env.HHC_BOOTSTRAP_PASSWORD;
  if (!password) {
    const count = db.prepare("SELECT COUNT(*) AS n FROM users").get().n;
    if (count === 0) {
      console.error("No users exist. Set HHC_BOOTSTRAP_PASSWORD before starting the server.");
      process.exit(1);
    }
    return;
  }
  const users = [
    ["u-super", "superadmin@homehealthconnect.local", "superadmin", null, null, null, "Super Admin"],
    ["u-admin", "admin@homehealthconnect.local", "admin", "ag1", null, null, "Agency Admin"],
    ["u-staff", "staffing@homehealthconnect.local", "staffing", "ag1", null, null, "Staffing Coordinator"],
    ["u-clin", "clinician@homehealthconnect.local", "clinician", "ag1", "c1", null, "Dr. Aisha Patel"],
    ["u-patient", "patient@homehealthconnect.local", "patient", "ag1", "c1", "p1", "Patient"]
  ];
  const insert = db.prepare(`
    INSERT INTO users (id, email, password_hash, role, agency_id, clinician_id, patient_id, display_name)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    ON CONFLICT(email) DO UPDATE SET password_hash = excluded.password_hash
  `);
  for (const user of users) insert.run(user[0], user[1], hashPassword(password), user[2], user[3], user[4], user[5], user[6]);
}

loadSeedIfRequested();
ensureBootstrapUsers();

function records(kind) {
  return db.prepare("SELECT body FROM records WHERE kind = ?").all(kind).map((row) => JSON.parse(row.body));
}

function userFromRequest(req) {
  const header = req.headers.authorization || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : "";
  if (!token) return null;
  const session = db.prepare("SELECT user_id, expires_at FROM sessions WHERE token_hash = ?").get(sha256(token));
  if (!session || session.expires_at < Date.now()) return null;
  return db.prepare("SELECT * FROM users WHERE id = ?").get(session.user_id) || null;
}

function scopedBootstrap(user) {
  let patients = records("patient");
  let visits = records("visit");
  let referrals = records("referral");
  const clinicians = records("clinician");
  const agencies = records("agency");

  if (user.role === "patient") {
    patients = patients.filter((p) => p.id === user.patient_id);
    visits = visits.filter((v) => v.patientId === user.patient_id);
    referrals = [];
  } else if (user.role === "clinician") {
    patients = patients.filter((p) => p.clinicianId === user.clinician_id);
    const ids = new Set(patients.map((p) => p.id));
    visits = visits.filter((v) => v.clinicianId === user.clinician_id || ids.has(v.patientId));
    referrals = referrals.filter((r) => r.agencyId === user.agency_id);
  } else if (user.role === "admin" || user.role === "staffing") {
    patients = patients.filter((p) => p.agencyId === user.agency_id);
    visits = visits.filter((v) => v.agencyId === user.agency_id);
    referrals = referrals.filter((r) => r.agencyId === user.agency_id);
  }

  if (user.role === "clinician") {
    clinicians.sort((a, b) => (a.id === user.clinician_id ? -1 : b.id === user.clinician_id ? 1 : 0));
  }
  if (user.role === "patient") {
    patients.sort((a, b) => (a.id === user.patient_id ? -1 : 1));
  }

  return {
    user: {
      id: user.id,
      email: user.email,
      role: user.role,
      name: user.display_name,
      agencyId: user.agency_id,
      clinicianId: user.clinician_id,
      patientId: user.patient_id
    },
    patients,
    visits,
    referrals,
    clinicians,
    agencies
  };
}

function canEditPatient(user, patient) {
  if (!patient) return false;
  if (user.role === "superadmin") return true;
  if (user.role === "admin") return patient.agencyId === user.agency_id;
  if (user.role === "clinician") return patient.clinicianId === user.clinician_id;
  return false;
}

const MIME = {
  ".html": "text/html; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".svg": "image/svg+xml",
  ".md": "text/plain; charset=utf-8"
};

function send(res, status, body, headers = {}) {
  const payload = typeof body === "string" || Buffer.isBuffer(body) ? body : JSON.stringify(body);
  res.writeHead(status, {
    "Content-Type": typeof body === "string" || Buffer.isBuffer(body) ? "text/plain; charset=utf-8" : "application/json; charset=utf-8",
    "Cache-Control": "no-store",
    "X-Content-Type-Options": "nosniff",
    ...headers
  });
  res.end(payload);
}

function readBody(req) {
  return new Promise((resolveBody, reject) => {
    const chunks = [];
    let size = 0;
    req.on("data", (chunk) => {
      size += chunk.length;
      if (size > 1_000_000) {
        reject(new Error("too large"));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });
    req.on("end", () => resolveBody(Buffer.concat(chunks).toString("utf8")));
    req.on("error", reject);
  });
}

function blockedStatic(urlPath) {
  const clean = decodeURIComponent(urlPath.split("?")[0]);
  if (clean.includes("..")) return true;
  const blocked = ["/server", "/data", "/.git", "/ios", "/scripts"];
  return blocked.some((prefix) => clean === prefix || clean.startsWith(prefix + "/"));
}

function serveStatic(req, res, urlPath) {
  if (blockedStatic(urlPath)) {
    send(res, 404, { error: "Not found" });
    return;
  }
  let rel = decodeURIComponent(urlPath.split("?")[0]);
  if (rel === "/") rel = "/index.html";
  const filePath = normalize(join(ROOT, rel));
  if (!filePath.startsWith(ROOT + sep) && filePath !== ROOT) {
    send(res, 404, { error: "Not found" });
    return;
  }
  if (!existsSync(filePath) || !statSync(filePath).isFile()) {
    send(res, 404, { error: "Not found" });
    return;
  }
  const type = MIME[extname(filePath)] || "application/octet-stream";
  res.writeHead(200, { "Content-Type": type, "X-Content-Type-Options": "nosniff" });
  res.end(readFileSync(filePath));
}

const server = createServer(async (req, res) => {
  try {
    const url = new URL(req.url || "/", `http://${req.headers.host || "localhost"}`);
    if (req.method === "POST" && url.pathname === "/api/login") {
      const body = JSON.parse((await readBody(req)) || "{}");
      const email = String(body.email || "").trim().toLowerCase();
      const password = String(body.password || "");
      const user = db.prepare("SELECT * FROM users WHERE email = ?").get(email);
      if (!user || !verifyPassword(password, user.password_hash)) {
        audit(user ? user.id : null, "login_failed", email, "invalid credentials");
        send(res, 401, { error: "Invalid email or password" });
        return;
      }
      const token = randomBytes(32).toString("hex");
      db.prepare("INSERT INTO sessions (token_hash, user_id, expires_at) VALUES (?, ?, ?)").run(
        sha256(token),
        user.id,
        Date.now() + SESSION_HOURS * 3600 * 1000
      );
      audit(user.id, "login", user.email, user.role);
      send(res, 200, { token, role: user.role, name: user.display_name });
      return;
    }

    if (req.method === "POST" && url.pathname === "/api/logout") {
      const user = userFromRequest(req);
      const header = req.headers.authorization || "";
      const token = header.startsWith("Bearer ") ? header.slice(7) : "";
      if (token) db.prepare("DELETE FROM sessions WHERE token_hash = ?").run(sha256(token));
      if (user) audit(user.id, "logout", user.email, null);
      send(res, 200, { ok: true });
      return;
    }

    if (url.pathname.startsWith("/api/")) {
      const user = userFromRequest(req);
      if (!user) {
        send(res, 401, { error: "Sign in required" });
        return;
      }

      if (req.method === "GET" && url.pathname === "/api/bootstrap") {
        const payload = scopedBootstrap(user);
        audit(user.id, "read_bootstrap", user.role, `${payload.patients.length} patients`);
        send(res, 200, payload);
        return;
      }

      if (req.method === "GET" && url.pathname === "/api/audit") {
        if (user.role !== "superadmin" && user.role !== "admin") {
          audit(user.id, "denied", "audit", user.role);
          send(res, 403, { error: "Not allowed" });
          return;
        }
        const rows = db.prepare("SELECT id, at, user_id, action, target, detail FROM audit_events ORDER BY id DESC LIMIT 200").all();
        audit(user.id, "read_audit", "audit", null);
        send(res, 200, { events: rows });
        return;
      }

      const hepMatch = url.pathname.match(/^\/api\/patients\/([^/]+)\/hep$/);
      if (hepMatch && req.method === "PUT") {
        const patientId = decodeURIComponent(hepMatch[1]);
        const row = db.prepare("SELECT body FROM records WHERE kind = 'patient' AND id = ?").get(patientId);
        const patient = row ? JSON.parse(row.body) : null;
        if (!canEditPatient(user, patient)) {
          audit(user.id, "denied", patientId, "hep update");
          send(res, 403, { error: "Not allowed" });
          return;
        }
        const body = JSON.parse((await readBody(req)) || "{}");
        if (!Array.isArray(body.hep) || body.hep.some((id) => typeof id !== "string")) {
          send(res, 400, { error: "hep must be a list of exercise ids" });
          return;
        }
        patient.hep = body.hep;
        upsertRecord("patient", patient);
        audit(user.id, "update_hep", patientId, `${body.hep.length} exercises`);
        send(res, 200, { id: patientId, hep: patient.hep });
        return;
      }

      const patientMatch = url.pathname.match(/^\/api\/patients\/([^/]+)$/);
      if (patientMatch && req.method === "GET") {
        const patientId = decodeURIComponent(patientMatch[1]);
        const payload = scopedBootstrap(user);
        const patient = payload.patients.find((p) => p.id === patientId);
        if (!patient) {
          audit(user.id, "denied", patientId, "patient read");
          send(res, 404, { error: "Not found" });
          return;
        }
        audit(user.id, "read_patient", patientId, null);
        send(res, 200, patient);
        return;
      }

      send(res, 404, { error: "Not found" });
      return;
    }

    if (req.method === "GET" || req.method === "HEAD") {
      serveStatic(req, res, url.pathname);
      return;
    }
    send(res, 405, { error: "Method not allowed" });
  } catch (err) {
    send(res, 500, { error: "Server error" });
  }
});

server.listen(PORT, "127.0.0.1", () => {
  console.log(`HomeHealth Connect local server on http://127.0.0.1:${PORT}`);
});
