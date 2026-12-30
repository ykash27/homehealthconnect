import Foundation

enum UserRole: String, CaseIterable, Identifiable {
    case superadmin, admin, staffing, clinician, patient
    var id: String { rawValue }
    var label: String {
        switch self {
        case .superadmin: return "Super Admin"
        case .admin: return "Agency Admin"
        case .staffing: return "Staffing"
        case .clinician: return "Clinician"
        case .patient: return "Patient"
        }
    }
    var emoji: String {
        switch self {
        case .superadmin: return "🏢"
        case .admin: return "🛡️"
        case .staffing: return "📋"
        case .clinician: return "👩‍⚕️"
        case .patient: return "💙"
        }
    }
    var subtitle: String {
        switch self {
        case .superadmin: return "All agencies, MRR, platform health"
        case .admin: return "Patients, clinicians, visits, invoices"
        case .staffing: return "Referrals, AI fax scanner, map view"
        case .clinician: return "Schedule, HEP, multi-agency, pay"
        case .patient: return "Exercises, schedule, messages"
        }
    }
}

struct SeedData: Codable {
    var today: String
    var visitTypes: [VisitType]
    var regions: [BodyRegion]
    var exercises: [Exercise]
    var diagnosisTemplates: [DiagnosisTemplate]
    var patients: [Patient]
    var clinicians: [Clinician]
    var agencies: [Agency]
    var defaultRates: [String: [String: Int]]
    var visits: [Visit]
    var referrals: [Referral]
}

struct VisitType: Codable, Identifiable, Hashable {
    var id: String
    var code: String
    var label: String
    var color: String
}

struct BodyRegion: Codable, Identifiable, Hashable {
    var id: String
    var label: String
    var emoji: String
}

struct Exercise: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var r: String
    var sets: Int
    var reps: Int
    var dur: String
    var diff: String
    var desc: String
    var prec: String
    var photo: String?
    var photoCredit: String?
}

struct DiagnosisTemplate: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var icon: String
    var color: String
    var exs: [String]
    var notes: String
}

struct EmergencyContact: Codable, Hashable {
    var name: String
    var phone: String
}

struct Vitals: Codable, Hashable {
    var bp: String
    var hr: String
    var o2: String
    var weight: String
}

struct PatientFile: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var type: String
    var size: String
    var date: String
    var category: String
}

struct PatientVisitSummary: Codable, Hashable {
    var date: String
    var type: String
    var status: String
}

struct Patient: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var age: Int
    var dob: String
    var phone: String
    var addr: String
    var lat: Double
    var lng: Double
    var emergency: EmergencyContact
    var insurance: String
    var insuranceId: String
    var physician: String
    var physicianPhone: String
    var cond: String
    var risk: String
    var adh: Int
    var agencyId: String
    var clinicianId: String
    var hep: [String]
    var dx: String
    var allergies: String
    var precautions: String
    var notes: String
    var vitals: Vitals
    var files: [PatientFile]
    var visits: [PatientVisitSummary]
    var scheduleFreq: String?
    var scheduleDays: [String]?
    var scheduleStartDate: String?
}

struct Clinician: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var role: String
    var agencyIds: [String]
    var status: String
    var lat: Double
    var lng: Double
    var customRates: [String: [String: Int]]
}

struct Agency: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var logo: String
    var plan: String
    var city: String
    var invoicePeriod: String

    var monthlyPrice: Int {
        switch plan {
        case "enterprise": return 2999
        case "growth": return 1499
        default: return 699
        }
    }
}

struct Visit: Codable, Identifiable, Hashable {
    var id: String
    var clinicianId: String
    var patientId: String
    var agencyId: String
    var type: String
    var date: String
    var status: String
    var notes: String
    var hour: Int?
}

struct Referral: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var age: Int?
    var dx: String
    var insurance: String
    var urgency: String
    var lat: Double
    var lng: Double
    var addr: String
    var sentBy: String
    var sentAt: String
    var status: String
    var agencyId: String
    var assignTo: String?

    enum CodingKeys: String, CodingKey {
        case id, name, age, dx, insurance, urgency, lat, lng, addr, sentBy, sentAt, status, agencyId, assignTo
    }

    init(id: String, name: String, age: Int?, dx: String, insurance: String, urgency: String, lat: Double, lng: Double, addr: String, sentBy: String, sentAt: String, status: String, agencyId: String, assignTo: String? = nil) {
        self.id = id
        self.name = name
        self.age = age
        self.dx = dx
        self.insurance = insurance
        self.urgency = urgency
        self.lat = lat
        self.lng = lng
        self.addr = addr
        self.sentBy = sentBy
        self.sentAt = sentAt
        self.status = status
        self.agencyId = agencyId
        self.assignTo = assignTo
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        if let intAge = try? c.decode(Int.self, forKey: .age) {
            age = intAge
        } else if let strAge = try? c.decode(String.self, forKey: .age) {
            age = Int(strAge)
        } else {
            age = nil
        }
        dx = try c.decode(String.self, forKey: .dx)
        insurance = try c.decode(String.self, forKey: .insurance)
        urgency = try c.decode(String.self, forKey: .urgency)
        lat = try c.decode(Double.self, forKey: .lat)
        lng = try c.decode(Double.self, forKey: .lng)
        addr = try c.decode(String.self, forKey: .addr)
        sentBy = try c.decode(String.self, forKey: .sentBy)
        sentAt = try c.decode(String.self, forKey: .sentAt)
        status = try c.decode(String.self, forKey: .status)
        agencyId = try c.decode(String.self, forKey: .agencyId)
        assignTo = try c.decodeIfPresent(String.self, forKey: .assignTo)
    }
}

struct ChatMessage: Identifiable, Hashable {
    var id = UUID()
    var from: String
    var text: String
    var time: String
}

struct PatientAppointment: Identifiable, Hashable {
    var id = UUID()
    var type: String
    var date: String
    var time: String
    var loc: String
    var userAdded: Bool = false
}

enum SeedLoader {
    static func load() -> SeedData {
        guard let url = Bundle.main.url(forResource: "seed", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(SeedData.self, from: data) else {
            fatalError("Missing bundled seed.json from the HomeHealth Connect website catalog")
        }
        return decoded
    }
}
