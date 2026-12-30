import Foundation
import SwiftUI
import UIKit

@MainActor
final class AppStore: ObservableObject {
    let seed: SeedData
    @Published var role: UserRole?
    @Published var patients: [Patient]
    @Published var visits: [Visit]
    @Published var referrals: [Referral]
    @Published var agencyRates: [String: Int]
    @Published var invoicePeriod: String
    @Published var doneExercises: Set<String> = []
    @Published var messages: [ChatMessage]
    @Published var appointments: [PatientAppointment]
    @Published var toast: String?
    @Published var loginError: String?
    private var token: String?

    init() {
        let seed = SeedLoader.load()
        self.seed = seed
        self.patients = seed.patients
        self.visits = seed.visits
        self.referrals = seed.referrals
        self.agencyRates = seed.defaultRates["ag1"] ?? [:]
        self.invoicePeriod = seed.agencies.first(where: { $0.id == "ag1" })?.invoicePeriod ?? "biweekly"
        self.messages = []
        self.appointments = [
            PatientAppointment(type: "OT Visit – Dr. Patel", date: "May 19", time: "10:00 AM", loc: "Home Visit"),
            PatientAppointment(type: "Doctor – Dr. Reyes", date: "May 21", time: "2:00 PM", loc: "St. Luke's Clinic"),
            PatientAppointment(type: "OT Visit – Dr. Patel", date: "May 24", time: "11:00 AM", loc: "Home Visit")
        ]
    }

    var clinician: Clinician { seed.clinicians[0] }
    var patientUser: Patient {
        patients.first ?? Patient(
            id: "",
            name: "No patient record",
            age: 0,
            dob: "",
            phone: "",
            addr: "",
            lat: 0,
            lng: 0,
            emergency: EmergencyContact(name: "", phone: ""),
            insurance: "",
            insuranceId: "",
            physician: "",
            physicianPhone: "",
            cond: "",
            risk: "low",
            adh: 0,
            agencyId: "",
            clinicianId: "",
            hep: [],
            dx: "",
            allergies: "",
            precautions: "",
            notes: "",
            vitals: Vitals(bp: "", hr: "", o2: "", weight: ""),
            files: [],
            visits: []
        )
    }
    var today: String { seed.today }

    func login(email: String, password: String) async {
        loginError = nil
        do {
            let result = try await APIClient.login(email: email, password: password)
            let boot = try await APIClient.bootstrap(token: result.token)
            token = result.token
            patients = boot.patients
            visits = boot.visits
            referrals = boot.referrals
            role = UserRole(rawValue: result.role)
        } catch {
            loginError = error.localizedDescription
        }
    }

    func logout() {
        let current = token
        token = nil
        role = nil
        patients = []
        visits = []
        referrals = []
        if let current {
            Task { await APIClient.logout(token: current) }
        }
    }

    func patient(_ id: String) -> Patient? { patients.first { $0.id == id } }
    func clinicianNamed(_ id: String) -> Clinician? { seed.clinicians.first { $0.id == id } }
    func agency(_ id: String) -> Agency? { seed.agencies.first { $0.id == id } }
    func visitType(_ id: String) -> VisitType? { seed.visitTypes.first { $0.id == id } }
    func exercise(_ id: String) -> Exercise? { seed.exercises.first { $0.id == id } }

    func myClinicianPatients() -> [Patient] {
        patients.filter { clinician.agencyIds.contains($0.agencyId) && $0.clinicianId == clinician.id }
    }

    func toggleHEP(patientId: String, exerciseId: String) {
        guard let idx = patients.firstIndex(where: { $0.id == patientId }) else { return }
        if patients[idx].hep.contains(exerciseId) {
            patients[idx].hep.removeAll { $0 == exerciseId }
        } else {
            patients[idx].hep.append(exerciseId)
        }
        let hep = patients[idx].hep
        if let token {
            Task {
                try? await APIClient.saveHEP(token: token, patientId: patientId, hep: hep)
            }
        }
    }

    func applyTemplate(patientId: String, template: DiagnosisTemplate) {
        guard let idx = patients.firstIndex(where: { $0.id == patientId }) else { return }
        for id in template.exs where !patients[idx].hep.contains(id) {
            patients[idx].hep.append(id)
        }
    }

    func updateSchedule(patientId: String, freq: String, days: [String], start: String) {
        guard let idx = patients.firstIndex(where: { $0.id == patientId }) else { return }
        patients[idx].scheduleFreq = freq
        patients[idx].scheduleDays = days
        patients[idx].scheduleStartDate = start
    }

    func acceptReferral(_ id: String) {
        guard let ref = referrals.first(where: { $0.id == id }) else { return }
        referrals.removeAll { $0.id == id }
        toast = "Patient accepted. Group SMS sent to \(clinician.name), Agency Case Manager, and \(ref.name)."
    }

    func declineReferral(_ id: String) {
        referrals.removeAll { $0.id == id }
    }

    func addReferral(_ referral: Referral) {
        referrals.insert(referral, at: 0)
        toast = "Referral created. Clinicians will be notified."
    }

    func approveVisit(_ id: String) {
        guard let idx = visits.firstIndex(where: { $0.id == id }) else { return }
        visits[idx].status = "approved"
    }

    func logVisit(clinicianId: String, patientId: String, type: String, date: String) {
        visits.insert(Visit(id: "v\(Int(Date().timeIntervalSince1970))", clinicianId: clinicianId, patientId: patientId, agencyId: "ag1", type: type, date: date, status: "pending", notes: "", hour: 9), at: 0)
    }

    func moveVisit(_ id: String, date: String, hour: Int) {
        guard let idx = visits.firstIndex(where: { $0.id == id }) else { return }
        visits[idx].date = date
        visits[idx].hour = hour
    }

    func rate(clinicianId: String, type: String) -> Int {
        if let custom = clinicianNamed(clinicianId)?.customRates["ag1"]?[type], custom != 0 {
            return custom
        }
        return agencyRates[type] ?? 0
    }

    func sendPatientMessage(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        messages.append(ChatMessage(from: "patient", text: trimmed, time: "Just now"))
    }

    func toggleDone(_ id: String) {
        if doneExercises.contains(id) { doneExercises.remove(id) } else { doneExercises.insert(id) }
    }

    func openMaps(_ address: String) {
        let q = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? address
        if let url = URL(string: "https://maps.apple.com/?q=\(q)") {
            UIApplication.shared.open(url)
        }
    }

    func call(_ phone: String) {
        let digits = phone.filter(\.isNumber)
        if let url = URL(string: "tel:\(digits)") {
            UIApplication.shared.open(url)
        }
    }

    private func applyLaunchArguments() {
        let args = ProcessInfo.processInfo.arguments
        if let idx = args.firstIndex(of: "-demoRole"), args.indices.contains(idx + 1),
           let role = UserRole(rawValue: args[idx + 1]) {
            self.role = role
        }
    }
}
