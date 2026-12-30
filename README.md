# HomeHealth Connect

Local application server for accounts, saved records, access control, and audit logging.

This repository does not include patient records. The public website files do not contain patient charts.

## Run locally

Node.js 22 or newer is required.

```bash
export HHC_BOOTSTRAP_PASSWORD='choose-a-local-password'
# Optional: load fictional records from a file outside this repository
# export HHC_LOCAL_SEED_PATH=/absolute/path/to/seed.json
node server/index.mjs
```

Open http://127.0.0.1:8787

The server listens on localhost only. It stores data in `data/hhc.sqlite`, which is gitignored.

Local accounts created when `HHC_BOOTSTRAP_PASSWORD` is set:

- superadmin@homehealthconnect.local
- admin@homehealthconnect.local
- staffing@homehealthconnect.local
- clinician@homehealthconnect.local
- patient@homehealthconnect.local

## Hosted deployment

The current Vercel project is a static host. It has no database and no environment variables. Do not treat a static deploy as a system that stores patient records.

A hosted deployment still needs:

- A database whose vendor will sign a Business Associate Agreement
- `HHC_BOOTSTRAP_PASSWORD` or another account-provisioning secret, stored outside the repository
- HTTPS in front of the application server
- A signed BAA with each vendor that stores or processes patient data
- A compliance review, written policies, workforce access procedures, and breach procedures

This project is not represented as HIPAA compliant.
