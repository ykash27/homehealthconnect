# HomeHealth Connect for iOS

Native iOS app for the HomeHealth Connect platform that currently runs at [homehealthconnnect.com](https://homehealthconnnect.com). It uses the same five roles, sample records, visit types, and main flows as the live website.

## Open and run

1. Install [XcodeGen](https://github.com/yonaskolb/XcodeGen) if needed.
2. From this folder run `xcodegen generate`.
3. Open `HomeHealthConnect.xcodeproj` in Xcode.
4. Choose an iPhone simulator and run.

No Apple Developer account or App Store submission is required for simulator builds.

## Demo sign-in

Select a role and tap **Sign In**. Credentials are optional, matching the website demo mode.

| Role | What you can do |
| --- | --- |
| Super Admin | Platform MRR, agencies, revenue, platform modules |
| Agency Admin | Patients, visit log and approval, invoices, rates |
| Staffing | Referrals, fax scanner demo, map, clinician roster |
| Clinician | Home alerts, schedule, patients, HEP, referrals, pay |
| Patient | Home program, exercises, schedule, messages |

Sample data is bundled from the website catalog and records.
