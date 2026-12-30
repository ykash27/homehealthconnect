import SwiftUI

@main
struct HomeHealthConnectApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        Group {
            if let role = store.role {
                switch role {
                case .superadmin: SuperAdminView()
                case .admin: AdminAppView()
                case .staffing: StaffingAppView()
                case .clinician: ClinicianAppView()
                case .patient: PatientAppView()
                }
            } else {
                LoginView()
            }
        }
        .alert(store.toast ?? "", isPresented: Binding(
            get: { store.toast != nil },
            set: { if !$0 { store.toast = nil } }
        )) {
            Button("OK", role: .cancel) { store.toast = nil }
        }
    }
}

enum DemoLaunch {
    static var tab: String? { value(after: "-demoTab") }
    static var patientId: String? { value(after: "-demoPatient") }
    static var screen: String? { value(after: "-demoScreen") }

    static func value(after flag: String) -> String? {
        let args = ProcessInfo.processInfo.arguments
        guard let idx = args.firstIndex(of: flag), args.indices.contains(idx + 1) else { return nil }
        return args[idx + 1]
    }
}
