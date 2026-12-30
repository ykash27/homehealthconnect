import SwiftUI

struct StaffingAppView: View {
    @EnvironmentObject var store: AppStore
    @State private var tab = DemoLaunch.tab ?? "referrals"
    @State private var showForm = DemoLaunch.screen == "newReferral"
    @State private var showFax = DemoLaunch.screen == "fax" || DemoLaunch.screen == "faxReview"
    @State private var mapSel: Referral?
    @State private var name = ""
    @State private var age = ""
    @State private var addr = ""
    @State private var insurance = ""
    @State private var dx = ""
    @State private var urgency = "medium"
    @State private var assignTo = "all"

    private let tabs = [
        ShellTab(id: "referrals", label: "Referrals", icon: "paperplane.fill"),
        ShellTab(id: "map", label: "Map", icon: "map.fill"),
        ShellTab(id: "team", label: "Clinicians", icon: "person.2.fill")
    ]

    var body: some View {
        AppShell(title: "Staffing Coordinator", subtitle: "Referral Management", accent: HH.teal, tabs: tabs, tab: $tab, onLogout: store.logout) {
            switch tab {
            case "map": map
            case "team": team
            default: referrals
            }
        }
        .sheet(isPresented: $showFax) {
            FaxScannerSheet(startOnReview: DemoLaunch.screen == "faxReview")
        }
    }

    private var referrals: some View {
        VStack(alignment: .leading, spacing: 12) {
            if showForm {
                newForm
            } else {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Patient Referrals").font(.system(size: 17, weight: .heavy)).foregroundStyle(HH.text)
                        Text("\(store.referrals.filter { $0.status == "open" }.count) open").font(.system(size: 12)).foregroundStyle(HH.textMid)
                    }
                    Spacer()
                    Button("Scan Fax") { showFax = true }
                        .font(.system(size: 12, weight: .bold)).foregroundStyle(HH.purple)
                        .accessibilityIdentifier("scan-fax")
                    Button("New") { showForm = true }
                        .font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(LinearGradient(colors: [HH.teal, HH.blue], startPoint: .leading, endPoint: .trailing))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .accessibilityIdentifier("new-referral")
                }
                Button {
                    showFax = true
                } label: {
                    HStack {
                        Text("📠").font(.system(size: 24))
                        VStack(alignment: .leading) {
                            Text("AI Fax Scanner").font(.system(size: 13, weight: .bold)).foregroundStyle(HH.purple)
                            Text("Take a photo of a fax referral — AI fills in all details automatically")
                                .font(.system(size: 11)).foregroundStyle(HH.textMid)
                        }
                        Spacer()
                    }
                    .hhCard(border: HH.purple.opacity(0.4))
                }
                .buttonStyle(.plain)
                ForEach(store.referrals) { ReferralCard(referral: $0) }
            }
        }
    }

    private var newForm: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("New Referral").font(.system(size: 17, weight: .heavy)).foregroundStyle(HH.text)
                Spacer()
                Button("Cancel") { showForm = false }.foregroundStyle(HH.textMid)
            }
            field("Patient Name", text: $name)
            field("Age", text: $age)
            field("Address", text: $addr)
            field("Insurance", text: $insurance)
            Text("DIAGNOSIS BRIEF").font(.system(size: 10, weight: .bold)).foregroundStyle(HH.textMid)
            TextEditor(text: $dx).frame(height: 80).padding(8).background(HH.surface).clipShape(RoundedRectangle(cornerRadius: 10)).foregroundStyle(HH.text)
            HStack {
                ForEach(["high", "medium", "low"], id: \.self) { u in
                    Button(u.capitalized) { urgency = u }
                        .frame(maxWidth: .infinity).padding(.vertical, 9)
                        .foregroundStyle(urgency == u ? HH.risk(u) : HH.textMid)
                        .background(urgency == u ? HH.risk(u).opacity(0.13) : HH.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            Picker("Assign To", selection: $assignTo) {
                Text("Send to All Clinicians").tag("all")
                ForEach(store.seed.clinicians) { Text("\($0.name) — \($0.role)").tag($0.id) }
            }
            PrimaryButton(title: "Send Referral →") {
                guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                store.addReferral(Referral(id: "r\(Int(Date().timeIntervalSince1970))", name: name, age: Int(age), dx: dx, insurance: insurance, urgency: urgency, lat: 25.77, lng: -80.19, addr: addr, sentBy: "You", sentAt: "Just now", status: "open", agencyId: "ag1", assignTo: assignTo))
                showForm = false
            }
            .accessibilityIdentifier("send-referral")
        }
    }

    private func field(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased()).font(.system(size: 10, weight: .bold)).foregroundStyle(HH.textMid)
            TextField(label, text: text)
                .padding(11).background(HH.surface).clipShape(RoundedRectangle(cornerRadius: 10)).foregroundStyle(HH.text)
        }
    }

    private var map: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Map View").font(.system(size: 17, weight: .heavy)).foregroundStyle(HH.text)
            MiamiMapView(referrals: store.referrals, clinicians: store.seed.clinicians, selectedId: mapSel?.id) { mapSel = $0 }
            if let mapSel {
                ReferralCard(referral: mapSel)
            } else {
                Text("Tap a pin to see details").font(.system(size: 12)).foregroundStyle(HH.textDim).frame(maxWidth: .infinity)
            }
            SectionLabel(text: "Field Clinicians")
            ForEach(store.seed.clinicians) { cl in
                HStack {
                    VStack(alignment: .leading) {
                        Text(cl.name).font(.system(size: 13, weight: .bold)).foregroundStyle(HH.text)
                        Text(cl.role).font(.system(size: 11)).foregroundStyle(HH.textMid)
                    }
                    Spacer()
                    TagChip(label: cl.status, color: HH.status(cl.status))
                }
                .hhCard()
            }
        }
    }

    private var team: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Clinician Roster").font(.system(size: 17, weight: .heavy)).foregroundStyle(HH.text)
            ForEach(store.seed.clinicians) { cl in
                HStack {
                    VStack(alignment: .leading) {
                        Text(cl.name).font(.system(size: 14, weight: .bold)).foregroundStyle(HH.text)
                        Text("\(cl.role) · (305) 555-0001").font(.system(size: 11)).foregroundStyle(HH.textMid)
                    }
                    Spacer()
                    TagChip(label: cl.status, color: HH.status(cl.status))
                    Button { store.call("3055550001") } label: { Image(systemName: "phone.fill").foregroundStyle(HH.green) }
                }
                .hhCard()
            }
        }
    }
}

struct FaxScannerSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    var startOnReview: Bool
    @State private var step = "capture"
    @State private var name = "Eleanor Hoffman"
    @State private var age = "77"
    @State private var addr = "2245 Brickell Ave, Miami, FL 33129"
    @State private var insurance = "Medicare Part A"
    @State private var sentBy = "Mercy Hospital"
    @State private var dx = "Left hip fracture post-ORIF. Pt requires gait training, ADL retraining, home safety evaluation. Fall risk HIGH."
    @State private var urgency = "high"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("AI extracts referral details automatically").font(.system(size: 12)).foregroundStyle(HH.textMid)
                    if step == "capture" {
                        VStack(spacing: 8) {
                            Image(systemName: "camera.fill").font(.system(size: 36)).foregroundStyle(HH.teal)
                            Text("Take Photo of Fax").font(.system(size: 15, weight: .bold)).foregroundStyle(HH.teal)
                            Text("Point camera at the referral fax paper. AI will read and fill in all details.")
                                .font(.system(size: 12)).foregroundStyle(HH.textMid).multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(28)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(HH.teal, style: StrokeStyle(lineWidth: 2, dash: [6])))
                        Button("Demo: Auto-fill from Sample Fax") { runExtraction() }
                            .font(.system(size: 14, weight: .bold))
                            .frame(maxWidth: .infinity).padding(13)
                            .foregroundStyle(HH.blue)
                            .background(HH.blue.opacity(0.13))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .accessibilityIdentifier("fax-demo")
                    } else if step == "processing" {
                        ProgressView("Reading Fax... AI is extracting patient information")
                            .tint(HH.teal)
                            .foregroundStyle(HH.text)
                            .frame(maxWidth: .infinity, minHeight: 180)
                    } else {
                        Text("AI Extraction Complete").font(.system(size: 13, weight: .bold)).foregroundStyle(HH.green)
                        faxField("Patient Name", $name)
                        faxField("Age", $age)
                        faxField("Address", $addr)
                        faxField("Insurance", $insurance)
                        faxField("Referring Facility", $sentBy)
                        TextEditor(text: $dx).frame(height: 80).padding(8).background(HH.surfaceUp).foregroundStyle(HH.text)
                        PrimaryButton(title: "Send Referral →") {
                            store.addReferral(Referral(id: "r\(Int(Date().timeIntervalSince1970))", name: name, age: Int(age), dx: dx, insurance: insurance, urgency: urgency, lat: 25.76, lng: -80.19, addr: addr, sentBy: sentBy, sentAt: "Just now", status: "open", agencyId: "ag1"))
                            dismiss()
                        }
                    }
                }
                .padding()
            }
            .background(HH.bg)
            .navigationTitle("Fax Referral Scanner")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
            .onAppear { if startOnReview { step = "review" } }
        }
    }

    private func runExtraction() {
        step = "processing"
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { step = "review" }
    }

    private func faxField(_ label: String, _ text: Binding<String>) -> some View {
        VStack(alignment: .leading) {
            Text(label.uppercased()).font(.system(size: 10, weight: .bold)).foregroundStyle(HH.textMid)
            TextField(label, text: text).padding(10).background(HH.surfaceUp).overlay(RoundedRectangle(cornerRadius: 10).stroke(HH.teal)).foregroundStyle(HH.text)
        }
    }
}
