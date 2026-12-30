import SwiftUI

struct PatientAppView: View {
    @EnvironmentObject var store: AppStore
    @State private var tab = DemoLaunch.tab ?? "home"
    @State private var draft = ""
    @State private var showAdd = false
    @State private var newTitle = ""
    @State private var newDate = Date()
    @State private var newTime = Date()
    @State private var newLoc = ""

    private let tabs = [
        ShellTab(id: "home", label: "Home", icon: "house.fill"),
        ShellTab(id: "hep", label: "Exercises", icon: "cup.and.saucer.fill"),
        ShellTab(id: "schedule", label: "Schedule", icon: "calendar"),
        ShellTab(id: "messages", label: "Messages", icon: "bubble.left.fill")
    ]

    var myExs: [Exercise] { store.patientUser.hep.compactMap(store.exercise) }
    var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        if h < 12 { return "Good morning" }
        if h < 17 { return "Good afternoon" }
        return "Good evening"
    }

    var body: some View {
        AppShell(title: "\(greeting), \(store.patientUser.name.split(separator: " ").first ?? "") 👋", subtitle: "Patient Portal", accent: HH.teal, tabs: tabs, tab: $tab, onLogout: store.logout) {
            switch tab {
            case "hep": hep
            case "schedule": schedule
            case "messages": messages
            default: home
            }
        }
        .sheet(isPresented: $showAdd) { addSheet }
    }

    private var home: some View {
        let totalToday = min(3, myExs.count)
        let doneToday = myExs.prefix(3).filter { store.doneExercises.contains($0.id) }.count
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text(Date().formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 36, weight: .black)).foregroundStyle(HH.text)
                    Text(Date().formatted(date: .complete, time: .omitted)).font(.system(size: 13)).foregroundStyle(HH.textMid)
                    Text("📍 Miami, FL").font(.system(size: 12, weight: .semibold)).foregroundStyle(HH.teal)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("⛅").font(.system(size: 32))
                    Text("78°F").font(.system(size: 24, weight: .black)).foregroundStyle(HH.text)
                    Text("Partly Cloudy").font(.system(size: 11)).foregroundStyle(HH.textMid)
                }
            }
            .hhCard()
            HStack {
                miniStat("💪", "\(doneToday)/\(totalToday)", "Exercises done")
                miniStat("📊", "\(store.patientUser.adh)%", "Adherence")
                miniStat("🗓️", "May 24", "Next visit")
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("OVERALL ADHERENCE").font(.system(size: 11, weight: .bold)).foregroundStyle(HH.textMid)
                Text("\(store.patientUser.adh)%").font(.system(size: 24, weight: .black)).foregroundStyle(HH.red)
                Text("Needs attention — let's catch up ⚠️").font(.system(size: 12)).foregroundStyle(HH.textMid)
                ProgressView(value: Double(store.patientUser.adh), total: 100).tint(HH.red)
            }
            .hhCard()
            SectionLabel(text: "Today's Exercises")
            ForEach(myExs.prefix(3)) { ex in
                HStack {
                    VStack(alignment: .leading) {
                        Text(ex.name).font(.system(size: 13, weight: .bold)).foregroundStyle(HH.text)
                        Text("\(ex.sets) sets · \(ex.reps) reps · \(ex.dur)").font(.system(size: 11)).foregroundStyle(HH.textMid)
                    }
                    Spacer()
                    Button {
                        store.toggleDone(ex.id)
                    } label: {
                        Image(systemName: "checkmark")
                            .foregroundStyle(store.doneExercises.contains(ex.id) ? .white : HH.textDim)
                            .frame(width: 36, height: 36)
                            .background(store.doneExercises.contains(ex.id) ? HH.green : HH.surfaceUp)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .accessibilityIdentifier("done-\(ex.id)")
                }
                .hhCard()
            }
            SectionLabel(text: "Care Team")
            ForEach(store.seed.clinicians.filter { $0.agencyIds.contains(store.patientUser.agencyId) }.prefix(2)) { cl in
                HStack {
                    VStack(alignment: .leading) {
                        Text(cl.name).font(.system(size: 13, weight: .bold)).foregroundStyle(HH.text)
                        Text(cl.role).font(.system(size: 11)).foregroundStyle(HH.textMid)
                    }
                    Spacer()
                    Button { store.call("3055550001") } label: { Image(systemName: "phone.fill").foregroundStyle(HH.green) }
                    Button { tab = "messages" } label: { Image(systemName: "bubble.left.fill").foregroundStyle(HH.blue) }
                }
                .hhCard()
            }
        }
    }

    private func miniStat(_ icon: String, _ value: String, _ label: String) -> some View {
        VStack {
            Text(icon)
            Text(value).font(.system(size: 16, weight: .black)).foregroundStyle(HH.teal)
            Text(label).font(.system(size: 10)).foregroundStyle(HH.textDim)
        }
        .frame(maxWidth: .infinity)
        .hhCard()
    }

    private var hep: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("My Exercise Plan").font(.system(size: 17, weight: .heavy)).foregroundStyle(HH.text)
            Text("\(myExs.count) exercises · \(store.patientUser.scheduleFreq ?? "") schedule")
                .font(.system(size: 12)).foregroundStyle(HH.textMid)
            ForEach(myExs) { ex in
                ExerciseRow(exercise: ex, added: store.doneExercises.contains(ex.id), compact: false) {
                    store.toggleDone(ex.id)
                }
            }
        }
    }

    private var schedule: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let freq = store.patientUser.scheduleFreq {
                VStack(alignment: .leading, spacing: 4) {
                    Text("YOUR VISIT SCHEDULE").font(.system(size: 10, weight: .bold)).foregroundStyle(HH.textMid)
                    Text(freq).font(.system(size: 22, weight: .black)).foregroundStyle(HH.purple)
                    Text("Twice weekly for 4 weeks · Mon, Thu").font(.system(size: 12)).foregroundStyle(HH.textMid)
                    Text("Visit schedule is managed by your care team").font(.system(size: 11)).foregroundStyle(HH.amber)
                }
                .hhCard()
            }
            HStack {
                SectionLabel(text: "Upcoming")
                Spacer()
                Button("+ Add Appointment") { showAdd = true }
                    .font(.system(size: 11, weight: .bold)).foregroundStyle(HH.blue)
                    .accessibilityIdentifier("add-appointment")
            }
            ForEach(store.appointments) { appt in
                HStack {
                    VStack(alignment: .leading) {
                        Text(appt.type).font(.system(size: 13, weight: .bold)).foregroundStyle(HH.text)
                        Text("🕐 \(appt.time) · 📍 \(appt.loc)").font(.system(size: 11)).foregroundStyle(HH.textMid)
                    }
                    Spacer()
                    Text(appt.date).font(.system(size: 12, weight: .bold)).foregroundStyle(HH.teal)
                }
                .hhCard()
            }
        }
    }

    private var messages: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Messages").font(.system(size: 17, weight: .heavy)).foregroundStyle(HH.text)
            VStack(alignment: .leading, spacing: 10) {
                ForEach(store.messages) { msg in
                    HStack {
                        if msg.from == "patient" { Spacer() }
                        Text(msg.text)
                            .font(.system(size: 13))
                            .foregroundStyle(HH.text)
                            .padding(10)
                            .background(msg.from == "patient" ? HH.teal.opacity(0.35) : HH.surfaceUp)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        if msg.from != "patient" { Spacer() }
                    }
                }
            }
            .padding(12)
            .frame(minHeight: 220, alignment: .top)
            .hhCard()
            HStack {
                TextField("Type a message...", text: $draft)
                    .padding(11).background(HH.surface).clipShape(RoundedRectangle(cornerRadius: 11)).foregroundStyle(HH.text)
                    .accessibilityIdentifier("message-field")
                Button {
                    store.sendPatientMessage(draft)
                    draft = ""
                } label: {
                    Image(systemName: "paperplane.fill").foregroundStyle(.white).padding(12)
                        .background(LinearGradient(colors: [HH.teal, HH.blue], startPoint: .leading, endPoint: .trailing))
                        .clipShape(RoundedRectangle(cornerRadius: 11))
                }
                .accessibilityIdentifier("send-message")
            }
        }
    }

    private var addSheet: some View {
        NavigationStack {
            Form {
                TextField("Title", text: $newTitle)
                DatePicker("Date", selection: $newDate, displayedComponents: .date)
                DatePicker("Time", selection: $newTime, displayedComponents: .hourAndMinute)
                TextField("Location", text: $newLoc)
            }
            .navigationTitle("Add Appointment")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let df = DateFormatter(); df.dateFormat = "MMM d"
                        let tf = DateFormatter(); tf.dateFormat = "h:mm a"
                        store.appointments.append(PatientAppointment(type: newTitle, date: df.string(from: newDate), time: tf.string(from: newTime), loc: newLoc.isEmpty ? "TBD" : newLoc, userAdded: true))
                        showAdd = false
                    }
                }
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showAdd = false } }
            }
        }
    }
}
