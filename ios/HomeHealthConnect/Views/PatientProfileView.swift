import SwiftUI

struct PatientProfileView: View {
    @EnvironmentObject var store: AppStore
    var patientId: String
    var canEditHEP: Bool
    var onBack: () -> Void
    @State private var tab = "info"
    @State private var showFiles = false
    @State private var showBrowser = false
    @State private var region = "all"
    @State private var search = ""
    @State private var showSchedule = false

    var patient: Patient? { store.patient(patientId) }

    var body: some View {
        if let pt = patient {
            if showFiles {
                FileDirectoryView(patient: pt) { showFiles = false }
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Button(action: onBack) {
                        Label("Back", systemImage: "chevron.left")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(HH.blue)
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(pt.name).font(.system(size: 18, weight: .heavy)).foregroundStyle(HH.text)
                        Text(pt.cond).font(.system(size: 12)).foregroundStyle(HH.textMid)
                        Text("DOB: \(pt.dob) · Age \(pt.age)").font(.system(size: 11)).foregroundStyle(HH.textMid)
                        HStack {
                            TagChip(label: "Risk: \(pt.risk)", color: HH.risk(pt.risk))
                            TagChip(label: "\(pt.adh)% adherent", color: pt.adh >= 70 ? HH.green : HH.amber)
                            if let freq = pt.scheduleFreq { TagChip(label: freq, color: HH.purple) }
                        }
                        HStack {
                            Button("Call") { store.call(pt.phone) }
                                .buttonStyle(MiniAction(color: HH.green))
                            Button("Navigate") { store.openMaps(pt.addr) }
                                .buttonStyle(MiniAction(color: HH.blue))
                            Button("Files") { showFiles = true }
                                .buttonStyle(MiniAction(color: HH.purple))
                                .accessibilityIdentifier("open-files")
                        }
                    }
                    .hhCard(border: HH.agencyColor(pt.agencyId).opacity(0.45))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach([("info", "Clinical"), ("vitals", "Vitals"), ("hep", "HEP (\(pt.hep.count))"), ("schedule", "Schedule"), ("visits", "Visits")], id: \.0) { item in
                                Button(item.1) { tab = item.0 }
                                    .font(.system(size: 11, weight: .bold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .foregroundStyle(tab == item.0 ? HH.blue : HH.textMid)
                                    .background(tab == item.0 ? HH.blue.opacity(0.13) : HH.surface)
                                    .overlay(Capsule().stroke(tab == item.0 ? HH.blue : HH.border))
                                    .clipShape(Capsule())
                                    .accessibilityIdentifier("profile-\(item.0)")
                            }
                        }
                    }

                    switch tab {
                    case "vitals":
                        infoRow("Blood Pressure", pt.vitals.bp)
                        infoRow("Heart Rate", pt.vitals.hr)
                        infoRow("O2 Sat", pt.vitals.o2)
                        infoRow("Weight", pt.vitals.weight)
                    case "hep":
                        hepSection(pt)
                    case "schedule":
                        scheduleSection(pt)
                    case "visits":
                        ForEach(Array(pt.visits.enumerated()), id: \.offset) { _, visit in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(store.visitType(visit.type)?.label ?? visit.type)
                                        .font(.system(size: 13, weight: .semibold)).foregroundStyle(HH.text)
                                    Text(visit.date).font(.system(size: 11)).foregroundStyle(HH.textMid)
                                }
                                Spacer()
                                TagChip(label: visit.status, color: HH.status(visit.status))
                            }
                            .hhCard()
                        }
                    default:
                        infoRow("Phone", pt.phone)
                        infoRow("Address", pt.addr)
                        infoRow("Emergency", "\(pt.emergency.name) · \(pt.emergency.phone)")
                        infoRow("Insurance", "\(pt.insurance) · \(pt.insuranceId)")
                        infoRow("Physician", "\(pt.physician) · \(pt.physicianPhone)")
                        infoRow("Precautions", pt.precautions)
                        infoRow("Allergies", pt.allergies)
                        infoRow("Clinical Notes", pt.notes)
                    }
                }
                .sheet(isPresented: $showSchedule) {
                    ScheduleFrequencySheet(patient: pt)
                }
            }
        }
    }

    @ViewBuilder
    private func hepSection(_ pt: Patient) -> some View {
        HStack {
            SectionLabel(text: "\(pt.hep.count) exercises assigned")
            if canEditHEP {
                Button(showBrowser ? "Close" : "+ Add") { showBrowser.toggle() }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(HH.teal)
                    .accessibilityIdentifier("hep-add")
            }
        }
        if showBrowser && canEditHEP {
            TextField("Search exercises...", text: $search)
                .padding(10)
                .background(HH.surfaceUp)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .foregroundStyle(HH.text)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(store.seed.regions) { rg in
                        Button("\(rg.emoji) \(rg.label)") { region = rg.id }
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .foregroundStyle(region == rg.id ? .white : HH.textMid)
                            .background(region == rg.id ? HH.blue : HH.surface)
                            .clipShape(Capsule())
                    }
                }
            }
            Picker("Diagnosis template", selection: Binding(
                get: { "" },
                set: { id in
                    if let dx = store.seed.diagnosisTemplates.first(where: { $0.id == id }) {
                        store.applyTemplate(patientId: pt.id, template: dx)
                    }
                }
            )) {
                Text("Apply diagnosis template…").tag("")
                ForEach(store.seed.diagnosisTemplates) { dx in
                    Text("\(dx.icon) \(dx.name)").tag(dx.id)
                }
            }
            .pickerStyle(.menu)
            ForEach(filteredExercises) { ex in
                ExerciseRow(exercise: ex, added: pt.hep.contains(ex.id), compact: true) {
                    store.toggleHEP(patientId: pt.id, exerciseId: ex.id)
                }
            }
        }
        ForEach(pt.hep.compactMap(store.exercise)) { ex in
            ExerciseRow(exercise: ex, added: true, compact: false, onToggle: canEditHEP ? {
                store.toggleHEP(patientId: pt.id, exerciseId: ex.id)
            } : nil)
        }
    }

    private var filteredExercises: [Exercise] {
        store.seed.exercises.filter { ex in
            (region == "all" || ex.r == region) && (search.isEmpty || ex.name.localizedCaseInsensitiveContains(search))
        }
    }

    @ViewBuilder
    private func scheduleSection(_ pt: Patient) -> some View {
        HStack {
            Text("Visit Schedule").font(.system(size: 16, weight: .heavy)).foregroundStyle(HH.text)
            Spacer()
            if canEditHEP {
                Button("Edit Frequency") { showSchedule = true }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(LinearGradient(colors: [HH.teal, HH.blue], startPoint: .leading, endPoint: .trailing))
                    .clipShape(RoundedRectangle(cornerRadius: 9))
            }
        }
        if let freq = pt.scheduleFreq {
            VStack(alignment: .leading, spacing: 6) {
                Text("Frequency Code").font(.system(size: 12, weight: .bold)).foregroundStyle(HH.purple)
                Text(freq).font(.system(size: 22, weight: .black)).foregroundStyle(HH.text)
                if let days = pt.scheduleDays {
                    HStack { ForEach(days, id: \.self) { TagChip(label: $0, color: HH.purple) } }
                }
            }
            .hhCard()
        }
        SectionLabel(text: "Upcoming Visits")
        ForEach(store.visits.filter { $0.patientId == pt.id && $0.status == "scheduled" }) { visit in
            HStack {
                Text(store.visitType(visit.type)?.code ?? visit.type).foregroundStyle(HH.text).fontWeight(.bold)
                Spacer()
                Text(visit.date).foregroundStyle(HH.textMid)
            }
            .hhCard()
        }
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased()).font(.system(size: 10, weight: .bold)).foregroundStyle(HH.textMid)
            Text(value).font(.system(size: 13, weight: .semibold)).foregroundStyle(HH.text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .hhCard()
    }
}

struct MiniAction: ButtonStyle {
    var color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 11, weight: .bold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .foregroundStyle(color)
            .background(color.opacity(0.13))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

struct FileDirectoryView: View {
    var patient: Patient
    var onBack: () -> Void
    @State private var category = "All"

    var categories: [String] { ["All"] + Array(Set(patient.files.map(\.category))).sorted() }
    var files: [PatientFile] { category == "All" ? patient.files : patient.files.filter { $0.category == category } }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: onBack) {
                Label("Back to Profile", systemImage: "chevron.left")
                    .foregroundStyle(HH.blue)
            }
            .buttonStyle(.plain)
            Text(patient.name).font(.system(size: 18, weight: .heavy)).foregroundStyle(HH.text)
            Text("Patient Files · \(patient.files.count) documents").foregroundStyle(HH.textMid).font(.system(size: 12))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(categories, id: \.self) { cat in
                        Button(cat) { category = cat }
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .foregroundStyle(category == cat ? HH.blue : HH.textMid)
                            .background(category == cat ? HH.blue.opacity(0.13) : HH.surface)
                            .clipShape(Capsule())
                    }
                }
            }
            ForEach(files) { file in
                HStack {
                    Image(systemName: "doc.fill").foregroundStyle(HH.blue)
                    VStack(alignment: .leading) {
                        Text(file.name).font(.system(size: 13, weight: .bold)).foregroundStyle(HH.text)
                        Text("\(file.date) · \(file.size)").font(.system(size: 11)).foregroundStyle(HH.textMid)
                        TagChip(label: file.category, color: HH.purple)
                    }
                    Spacer()
                }
                .hhCard()
            }
        }
    }
}

struct ScheduleFrequencySheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    var patient: Patient
    @State private var freq = 2
    @State private var weeks = 4
    @State private var days: [String] = ["Mon", "Thu"]

    var code: String { "\(freq)w\(weeks)" }

    var body: some View {
        NavigationStack {
            Form {
                Section("Frequency Code") {
                    Text(code).font(.largeTitle.weight(.black)).foregroundStyle(HH.purple)
                    Text("\(freq)× per week for \(weeks) weeks = \(freq * weeks) total visits")
                }
                Section("Times Per Week") {
                    Picker("Times", selection: $freq) {
                        ForEach(1...5, id: \.self) { Text("\($0)").tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: freq) { _, new in days = Array(days.prefix(new)) }
                }
                Section("Duration") {
                    Picker("Weeks", selection: $weeks) {
                        ForEach([1, 2, 3, 4, 6, 8, 10, 12], id: \.self) { Text("\($0)w").tag($0) }
                    }
                }
                Section("Visit Days") {
                    ForEach(["Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
                        Toggle(day, isOn: Binding(
                            get: { days.contains(day) },
                            set: { on in
                                if on, days.count < freq { days.append(day) }
                                if !on { days.removeAll { $0 == day } }
                            }
                        ))
                    }
                }
            }
            .navigationTitle("Schedule Visit Frequency")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.updateSchedule(patientId: patient.id, freq: code, days: days, start: store.today)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}
