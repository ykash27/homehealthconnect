const base = process.env.HHC_BASE_URL || "http://127.0.0.1:8787";
const password = process.env.HHC_BOOTSTRAP_PASSWORD;
if (!password) {
  console.error("HHC_BOOTSTRAP_PASSWORD is required");
  process.exit(1);
}

async function login(email) {
  const res = await fetch(`${base}/api/login`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email, password })
  });
  const body = await res.json();
  if (!res.ok) throw new Error(`${email} login failed: ${body.error}`);
  return body.token;
}

async function api(token, path, options = {}) {
  const res = await fetch(`${base}${path}`, {
    ...options,
    headers: {
      Authorization: `Bearer ${token}`,
      "Content-Type": "application/json",
      ...(options.headers || {})
    }
  });
  const body = await res.json();
  return { status: res.status, body };
}

const unauth = await fetch(`${base}/api/bootstrap`);
if (unauth.status !== 401) throw new Error("bootstrap must require sign-in");

const deniedStatic = await fetch(`${base}/server/index.mjs`);
if (deniedStatic.status !== 404) throw new Error("server source must not be public");

const clinician = await login("clinician@homehealthconnect.local");
const boot = await api(clinician, "/api/bootstrap");
if (boot.status !== 200) throw new Error("clinician bootstrap failed");
if (!boot.body.patients.every((p) => p.clinicianId === "c1")) {
  throw new Error("clinician saw another clinician's patients");
}

const patient = await login("patient@homehealthconnect.local");
const own = await api(patient, "/api/patients/p1");
if (own.status !== 200 || own.body.id !== "p1") throw new Error("patient could not read own record");
const other = await api(patient, "/api/patients/p2");
if (other.status !== 404) throw new Error("patient could read another record");

const forbidden = await api(patient, "/api/patients/p1/hep", {
  method: "PUT",
  body: JSON.stringify({ hep: ["h1"] })
});
if (forbidden.status !== 403) throw new Error("patient must not edit HEP assignments");

const before = boot.body.patients.find((p) => p.id === "p1");
if (!before) throw new Error("local seed patient p1 missing for clinician");
const nextHep = before.hep.includes("n2") ? before.hep.filter((id) => id !== "n2") : [...before.hep, "n2"];
const saved = await api(clinician, "/api/patients/p1/hep", {
  method: "PUT",
  body: JSON.stringify({ hep: nextHep })
});
if (saved.status !== 200) throw new Error("clinician HEP save failed");
const again = await api(clinician, "/api/patients/p1");
if (JSON.stringify(again.body.hep) !== JSON.stringify(nextHep)) throw new Error("HEP change was not saved");

const auditDenied = await api(clinician, "/api/audit");
if (auditDenied.status !== 403) throw new Error("clinician must not read the audit log");
const admin = await login("admin@homehealthconnect.local");
const audit = await api(admin, "/api/audit");
if (audit.status !== 200 || !audit.body.events.some((e) => e.action === "update_hep")) {
  throw new Error("admin audit log missing HEP update");
}

console.log("api checks passed");
