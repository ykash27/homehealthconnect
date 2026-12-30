import SwiftUI

struct ClinicianAppView: View {
    @EnvironmentObject var store: AppStore
    @State private var tab = DemoLaunch.tab ?? "home"
    @State private var selectedPatient: String? = DemoLaunch.patientId
    @State private var calView = "week"
    @State private var filterAgency = "all"

    private let tabs = [
        ShellTab(id: "home", label: "Home", icon: "house.fill"),
        ShellTab(id: "schedule", label: "Schedule", icon: "calendar"),
        ShellTab(id: "patients", label: "Patients", icon: "person.2.fill"),
        ShellTab(id: "referrals", label: "Referrals", icon: "paperplane.fill"),
        ShellTab(id: "pay", label: "Pay", icon: "doc.text.fill")
    ]

    var body: some View {
        AppShell(
            title: store.clinician.name,
            subtitle: selectedPatient == nil ? "\(store.clinician.role) · SunCare, Pacific" : "Clinician Portal",
            accent: HH.teal,
            tabs: tabs,
            tab: $tab,
            onLogout: store.logout
        ) {
            if let selectedPatient {
                PatientProfileView(patientId: selectedPatient, canEditHEP: true) {
                    self.selectedPatient = nil
                }
            } else {
                agencyFilter
                switch tab {
                case "schedule": schedule
                case "patients": patients
                case "referrals": referrals
                case "pay": pay
                default: home
                }
            }
        }
        .onChange(of: tab) { _, _ in selectedPatient = nil }
    }

    private var agencyFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                filterChip("All", id: "all")
                ForEach(store.seed.agencies.filter { store.clinician.agencyIds.contains($0.id) }) { ag in
                    filterChip("\(ag.logo) \(ag.name.split(separator: " ").first ?? "")", id: ag.id)
                }
            }
        }
        .padding(.bottom, 8)
    }

    private func filterChip(_ title: String, id: String) -> some View {
        Button(title) { filterAgency = id }
            .font(.system(size: 11, weight: .bold))
            .padding(.horizontal, 12).padding(.vertical, 6)
            .foregroundStyle(filterAgency == id ? HH.teal : HH.textMid)
            .background(filterAgency == id ? HH.teal.opacity(0.13) : HH.surface)
            .clipShape(Capsule())
    }

    private var filteredPatients: [Patient] {
        store.myClinicianPatients().filter { filterAgency == "all" || $0.agencyId == filterAgency }
    }

    private var home: some View {
        VStack(alignment: .leading, spacing: 12) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                StatTile(label: "Patients", value: "\(filteredPatients.count)", color: HH.teal)
                StatTile(label: "Open Referrals", value: "\(store.referrals.filter { $0.status == "open" }.count)", color: HH.amber)
                StatTile(label: "At-Risk", value: "\(filteredPatients.filter { $0.risk == "high" }.count)", color: HH.red)
                StatTile(label: "Agencies", value: "\(store.clinician.agencyIds.count)", color: HH.purple)
            }
            SectionLabel(text: "Risk Alerts")
            ForEach(filteredPatients.filter { $0.risk == "high" || $0.adh < 60 }) { pt in
                HStack {
                    VStack(alignment: .leading) {
                        Text(pt.name).font(.system(size: 13, weight: .bold)).foregroundStyle(HH.text)
                        Text("Adherence \(pt.adh)% — intervention needed").font(.system(size: 11)).foregroundStyle(HH.red)
                    }
                    Spacer()
                    Button("View") { selectedPatient = pt.id }
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(HH.red)
                }
                .hhCard(border: HH.red.opacity(0.4))
            }
            SectionLabel(text: "New Referrals")
            ForEach(store.referrals.filter { $0.status == "open" }.prefix(2)) { ref in
                ReferralCard(referral: ref, showActions: true)
            }
        }
    }

    private var schedule: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Schedule").font(.system(size: 18, weight: .heavy)).foregroundStyle(HH.text)
            Picker("View", selection: $calView) {
                Text("Month").tag("month")
                Text("Week").tag("week")
                Text("Day").tag("day")
            }
            .pickerStyle(.segmented)
            let myVisits = store.visits.filter { $0.clinicianId == store.clinician.id }
            ForEach(visibleVisits(myVisits)) { visit in
                visitRow(visit)
            }
        }
    }

    private func visibleVisits(_ visits: [Visit]) -> [Visit] {
        switch calView {
        case "day": return visits.filter { $0.date == store.today }
        case "week":
            return visits.filter { $0.date >= "2026-05-18" && $0.date <= "2026-05-24" }
        default: return visits.filter { $0.date.hasPrefix("2026-05") }
        }
    }

    private func visitRow(_ visit: Visit) -> some View {
        let pt = store.patient(visit.patientId)
        return HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(pt?.name ?? visit.patientId).font(.system(size: 13, weight: .bold)).foregroundStyle(HH.text)
                Text("\(store.visitType(visit.type)?.code ?? visit.type) · \(visit.date)")
                    .font(.system(size: 11)).foregroundStyle(HH.textMid)
            }
            Spacer()
            TagChip(label: visit.status, color: HH.status(visit.status))
        }
        .hhCard(border: HH.agencyColor(visit.agencyId).opacity(0.5))
        .onTapGesture { selectedPatient = visit.patientId }
    }

    private var patients: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("My Patients").font(.system(size: 18, weight: .heavy)).foregroundStyle(HH.text)
            ForEach(filteredPatients) { pt in
                Button { selectedPatient = pt.id } label: {
                    HStack {
                        VStack {
                            Text("\(pt.adh)%").font(.system(size: 17, weight: .black))
                                .foregroundStyle(pt.adh >= 70 ? HH.green : pt.adh >= 50 ? HH.amber : HH.red)
                            Text("ADH").font(.system(size: 9)).foregroundStyle(HH.textDim)
                        }
                        .padding(8)
                        .background(HH.surfaceUp)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(pt.name).font(.system(size: 14, weight: .bold)).foregroundStyle(HH.text)
                            Text(pt.cond).font(.system(size: 11)).foregroundStyle(HH.textMid)
                            HStack {
                                TagChip(label: "Risk: \(pt.risk)", color: HH.risk(pt.risk))
                                if let freq = pt.scheduleFreq { TagChip(label: freq, color: HH.purple) }
                            }
                        }
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
                .hhCard(border: HH.agencyColor(pt.agencyId).opacity(0.5))
                .accessibilityIdentifier("patient-\(pt.id)")
            }
        }
    }

    private var referrals: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Referrals").font(.system(size: 18, weight: .heavy)).foregroundStyle(HH.text)
            Text("Accept to add to caseload · Tap address to navigate")
                .font(.system(size: 12)).foregroundStyle(HH.textMid)
            MiamiMapView(referrals: store.referrals.filter { $0.status == "open" }, clinicians: [store.clinician], selectedId: nil) { _ in }
            ForEach(store.referrals.filter { $0.status == "open" }) { ReferralCard(referral: $0, showActions: true) }
        }
    }

    private var pay: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pay Statements").font(.system(size: 18, weight: .heavy)).foregroundStyle(HH.text)
            Text("Per agency · Based on approved visits").font(.system(size: 12)).foregroundStyle(HH.textMid)
            ForEach(store.seed.agencies.filter { store.clinician.agencyIds.contains($0.id) && (filterAgency == "all" || $0.id == filterAgency) }) { agency in
                let rates = store.clinician.customRates[agency.id] ?? [:]
                let agVisits = store.visits.filter { $0.clinicianId == store.clinician.id && $0.agencyId == agency.id && $0.status != "pending" && $0.status != "scheduled" }
                let total = agVisits.reduce(0) { $0 + Double(rates[$1.type] ?? 0) }
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(agency.logo) \(agency.name)").font(.system(size: 14, weight: .bold)).foregroundStyle(HH.agencyColor(agency.id))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(store.seed.visitTypes) { vt in
                                VStack {
                                    Text(vt.code).font(.system(size: 8, weight: .bold)).foregroundStyle(Color(hexString: vt.color))
                                    Text(HH.money(Double(rates[vt.id] ?? 0))).font(.system(size: 12, weight: .heavy)).foregroundStyle(HH.text)
                                }
                                .padding(8)
                                .background(HH.surface)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                    HStack {
                        Text("Current Period").foregroundStyle(HH.text).fontWeight(.bold)
                        Spacer()
                        Text(HH.money(total)).foregroundStyle(HH.green).font(.system(size: 18, weight: .black))
                    }
                    .hhCard()
                }
            }
        }
    }
}
