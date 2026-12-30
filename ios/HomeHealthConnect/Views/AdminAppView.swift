import SwiftUI

struct AdminAppView: View {
    @EnvironmentObject var store: AppStore
    @State private var tab = DemoLaunch.tab ?? "home"
    @State private var selectedPatient: String? = DemoLaunch.patientId
    @State private var search = ""
    @State private var visitFilter = "all"
    @State private var showLog = DemoLaunch.screen == "logVisit"

    private let tabs = [
        ShellTab(id: "home", label: "Overview", icon: "house.fill"),
        ShellTab(id: "patients", label: "Patients", icon: "person.2.fill"),
        ShellTab(id: "visits", label: "Visits", icon: "checkmark.square.fill"),
        ShellTab(id: "invoices", label: "Invoices", icon: "doc.text.fill"),
        ShellTab(id: "rates", label: "Rates", icon: "dollarsign.circle.fill")
    ]

    var myClinicians: [Clinician] { store.seed.clinicians.filter { $0.agencyIds.contains("ag1") } }
    var myPatients: [Patient] { store.patients.filter { $0.agencyId == "ag1" } }
    var agencyVisits: [Visit] { store.visits.filter { $0.agencyId == "ag1" } }

    var body: some View {
        AppShell(title: "SunCare Admin", subtitle: "Agency Dashboard", accent: HH.blue, tabs: tabs, tab: $tab, onLogout: store.logout) {
            if let selectedPatient {
                PatientProfileView(patientId: selectedPatient, canEditHEP: false) { self.selectedPatient = nil }
            } else {
                switch tab {
                case "patients": patients
                case "visits": visits
                case "invoices": invoices
                case "rates": rates
                default: home
                }
            }
        }
        .onChange(of: tab) { _, _ in selectedPatient = nil }
        .sheet(isPresented: $showLog) { LogVisitSheet() }
    }

    private var home: some View {
        VStack(alignment: .leading, spacing: 12) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                StatTile(label: "Clinicians", value: "\(myClinicians.count)", color: HH.blue)
                StatTile(label: "Patients", value: "\(myPatients.count)", color: HH.purple)
                StatTile(label: "Visits (Active)", value: "\(agencyVisits.filter { $0.status == "approved" }.count)", color: HH.teal)
                StatTile(label: "Invoice Period", value: store.invoicePeriod == "monthly" ? "Monthly" : "Biweekly", color: HH.amber)
            }
            SectionLabel(text: "Invoice Period")
            HStack {
                periodButton("Biweekly (14 days)", id: "biweekly")
                periodButton("Monthly", id: "monthly")
            }
            SectionLabel(text: "Clinician Earnings")
            ForEach(myClinicians) { cl in
                let clVisits = agencyVisits.filter { $0.clinicianId == cl.id && $0.status == "approved" }
                let total = clVisits.reduce(0.0) { $0 + Double(store.rate(clinicianId: cl.id, type: $1.type)) }
                HStack {
                    VStack(alignment: .leading) {
                        Text(cl.name).font(.system(size: 14, weight: .bold)).foregroundStyle(HH.text)
                        Text("\(cl.role) · \(clVisits.count) visits").font(.system(size: 11)).foregroundStyle(HH.textMid)
                    }
                    Spacer()
                    Text(HH.money(total)).font(.system(size: 16, weight: .heavy)).foregroundStyle(HH.green)
                }
                .hhCard()
            }
        }
    }

    private func periodButton(_ title: String, id: String) -> some View {
        Button(title) { store.invoicePeriod = id }
            .font(.system(size: 12, weight: .bold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .foregroundStyle(store.invoicePeriod == id ? HH.amber : HH.textMid)
            .background(store.invoicePeriod == id ? HH.amber.opacity(0.13) : HH.surface)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(store.invoicePeriod == id ? HH.amber : HH.border))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var patients: some View {
        let filtered = myPatients.filter {
            search.isEmpty || [$0.name, $0.cond, $0.phone, $0.addr, $0.insurance, $0.physician].joined(separator: " ").localizedCaseInsensitiveContains(search)
        }
        return VStack(alignment: .leading, spacing: 12) {
            Text("Patients (\(myPatients.count))").font(.system(size: 17, weight: .heavy)).foregroundStyle(HH.text)
            TextField("Search patients, condition, insurance, phone, address…", text: $search)
                .padding(11)
                .background(HH.surfaceUp)
                .clipShape(RoundedRectangle(cornerRadius: 11))
                .foregroundStyle(HH.text)
                .accessibilityIdentifier("admin-search")
            ForEach(filtered) { pt in
                Button { selectedPatient = pt.id } label: {
                    HStack {
                        Text("\(pt.adh)%").font(.system(size: 16, weight: .black))
                            .foregroundStyle(pt.adh >= 70 ? HH.green : HH.amber)
                        VStack(alignment: .leading) {
                            Text(pt.name).font(.system(size: 14, weight: .bold)).foregroundStyle(HH.text)
                            Text(pt.cond).font(.system(size: 11)).foregroundStyle(HH.textMid)
                        }
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
                .hhCard()
                .accessibilityIdentifier("patient-\(pt.id)")
            }
        }
    }

    private var visits: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Visit Log").font(.system(size: 17, weight: .heavy)).foregroundStyle(HH.text)
                    Text("\(agencyVisits.count) total visits").font(.system(size: 12)).foregroundStyle(HH.textMid)
                }
                Spacer()
                Button("Log Visit") { showLog = true }
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(LinearGradient(colors: [HH.teal, HH.blue], startPoint: .leading, endPoint: .trailing))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .accessibilityIdentifier("log-visit")
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(["all", "pending", "approved", "scheduled", "paid"], id: \.self) { f in
                        Button(f == "all" ? "All" : f.capitalized) { visitFilter = f }
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .foregroundStyle(visitFilter == f ? .white : HH.textMid)
                            .background(visitFilter == f ? HH.blue : HH.surfaceUp)
                            .clipShape(Capsule())
                    }
                }
            }
            ForEach(agencyVisits.filter { visitFilter == "all" || $0.status == visitFilter }.sorted { $0.date > $1.date }) { visit in
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(store.patient(visit.patientId)?.name ?? "Unknown").font(.system(size: 13, weight: .bold)).foregroundStyle(HH.text)
                        Text("\(store.clinicianNamed(visit.clinicianId)?.name ?? "") · \(store.visitType(visit.type)?.code ?? visit.type)")
                            .font(.system(size: 11)).foregroundStyle(HH.textMid)
                        Text("\(visit.date) · $\(store.agencyRates[visit.type] ?? 0)").font(.system(size: 10)).foregroundStyle(HH.textDim)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        TagChip(label: visit.status, color: HH.status(visit.status))
                        if visit.status == "pending" {
                            Button("Approve") { store.approveVisit(visit.id) }
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(HH.green)
                                .accessibilityIdentifier("approve-\(visit.id)")
                        }
                    }
                }
                .hhCard()
            }
        }
    }

    private var invoices: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(store.invoicePeriod == "monthly" ? "Monthly Invoices" : "Biweekly Invoices")
                .font(.system(size: 17, weight: .heavy)).foregroundStyle(HH.text)
            HStack {
                periodButton("Biweekly", id: "biweekly")
                periodButton("Monthly", id: "monthly")
            }
            ForEach(myClinicians) { cl in
                let clVisits = agencyVisits.filter { $0.clinicianId == cl.id && $0.status != "pending" && $0.status != "scheduled" }
                if !clVisits.isEmpty {
                    let total = clVisits.reduce(0.0) { $0 + Double(store.rate(clinicianId: cl.id, type: $1.type)) }
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(cl.name).font(.system(size: 14, weight: .bold)).foregroundStyle(HH.text)
                                Text("\(clVisits.count) approved visits").font(.system(size: 11)).foregroundStyle(HH.textMid)
                            }
                            Spacer()
                            Text(HH.money(total)).font(.system(size: 18, weight: .black)).foregroundStyle(HH.green)
                        }
                        ForEach(store.seed.visitTypes) { vt in
                            let cnt = clVisits.filter { $0.type == vt.id }.count
                            if cnt > 0 {
                                HStack {
                                    Text("\(cnt)× \(vt.code)").font(.system(size: 11)).foregroundStyle(HH.textMid)
                                    Spacer()
                                    Text(HH.money(Double(cnt * store.rate(clinicianId: cl.id, type: vt.id))))
                                        .font(.system(size: 11, weight: .semibold)).foregroundStyle(HH.text)
                                }
                            }
                        }
                        Button("Generate Invoice") { store.toast = "Invoice generated for \(cl.name)." }
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(HH.purple)
                    }
                    .hhCard(border: HH.blue.opacity(0.4))
                }
            }
        }
    }

    private var rates: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Visit Rates").font(.system(size: 17, weight: .heavy)).foregroundStyle(HH.text)
            Text("Agency-wide defaults — apply to all clinicians unless overridden below")
                .font(.system(size: 12)).foregroundStyle(HH.textMid)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(store.seed.visitTypes) { vt in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(vt.code).font(.system(size: 11, weight: .bold)).foregroundStyle(Color(hexString: vt.color))
                        Text(vt.label).font(.system(size: 10)).foregroundStyle(HH.textMid).lineLimit(2)
                        HStack {
                            Text("$").foregroundStyle(HH.textMid)
                            TextField("0", value: Binding(
                                get: { store.agencyRates[vt.id] ?? 0 },
                                set: { store.agencyRates[vt.id] = $0 }
                            ), format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .foregroundStyle(HH.text)
                            .font(.system(size: 15, weight: .heavy))
                        }
                    }
                    .hhCard()
                }
            }
            SectionLabel(text: "Per-Clinician Rate Overrides")
            ForEach(myClinicians) { cl in
                VStack(alignment: .leading, spacing: 8) {
                    Text(cl.name).font(.system(size: 14, weight: .bold)).foregroundStyle(HH.text)
                    Text(cl.role).font(.system(size: 11)).foregroundStyle(HH.textMid)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(store.seed.visitTypes) { vt in
                            let override = cl.customRates["ag1"]?[vt.id]
                            VStack(alignment: .leading) {
                                Text(vt.code).font(.system(size: 10, weight: .bold)).foregroundStyle(HH.teal)
                                Text("Default: $\(store.agencyRates[vt.id] ?? 0)").font(.system(size: 9)).foregroundStyle(HH.textDim)
                                Text(override == nil ? "Agency default" : "$\(override!)")
                                    .font(.system(size: 14, weight: .heavy)).foregroundStyle(HH.text)
                            }
                            .padding(8)
                            .background(HH.surfaceUp)
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                    }
                }
                .hhCard()
            }
        }
    }
}

struct LogVisitSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    @State private var clinicianId = "c1"
    @State private var patientId = "p1"
    @State private var type = "followup"
    @State private var date = Date()

    var body: some View {
        NavigationStack {
            Form {
                Picker("Clinician", selection: $clinicianId) {
                    ForEach(store.seed.clinicians.filter { $0.agencyIds.contains("ag1") }) { Text($0.name).tag($0.id) }
                }
                Picker("Patient", selection: $patientId) {
                    ForEach(store.patients.filter { $0.agencyId == "ag1" }) { Text($0.name).tag($0.id) }
                }
                Picker("Visit Type", selection: $type) {
                    ForEach(store.seed.visitTypes) { Text("\($0.label) — $\(store.agencyRates[$0.id] ?? 0)").tag($0.id) }
                }
                DatePicker("Date", selection: $date, displayedComponents: .date)
            }
            .navigationTitle("Log New Visit")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Log Visit") {
                        let formatter = DateFormatter()
                        formatter.dateFormat = "yyyy-MM-dd"
                        store.logVisit(clinicianId: clinicianId, patientId: patientId, type: type, date: formatter.string(from: date))
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
    }
}
