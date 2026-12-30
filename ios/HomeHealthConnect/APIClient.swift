import Foundation

struct LoginResponse: Codable {
    var token: String
    var role: String
    var name: String
}

struct BootstrapResponse: Codable {
    var patients: [Patient]
    var visits: [Visit]
    var referrals: [Referral]
    var clinicians: [Clinician]
    var agencies: [Agency]
}

enum APIError: LocalizedError {
    case message(String)
    var errorDescription: String? {
        switch self {
        case .message(let text): return text
        }
    }
}

enum APIClient {
    static var baseURL = URL(string: "http://127.0.0.1:8787")!

    static func login(email: String, password: String) async throws -> LoginResponse {
        var request = URLRequest(url: baseURL.appending(path: "api/login"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(["email": email, "password": password])
        return try await send(request)
    }

    static func bootstrap(token: String) async throws -> BootstrapResponse {
        var request = URLRequest(url: baseURL.appending(path: "api/bootstrap"))
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return try await send(request)
    }

    static func saveHEP(token: String, patientId: String, hep: [String]) async throws {
        var request = URLRequest(url: baseURL.appending(path: "api/patients/\(patientId)/hep"))
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(["hep": hep])
        let (_, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw APIError.message("Could not save the exercise plan.")
        }
    }

    static func logout(token: String) async {
        var request = URLRequest(url: baseURL.appending(path: "api/logout"))
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        _ = try? await URLSession.shared.data(for: request)
    }

    private static func send<T: Decodable>(_ request: URLRequest) async throws -> T {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw APIError.message("The application server did not respond.")
        }
        if !(200..<300).contains(http.statusCode) {
            let message = (try? JSONDecoder().decode([String: String].self, from: data))?["error"]
            throw APIError.message(message ?? "Request failed.")
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
