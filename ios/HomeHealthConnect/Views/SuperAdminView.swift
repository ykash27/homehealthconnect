import SwiftUI

struct SuperAdminView: View {
    @EnvironmentObject var store: AppStore
    @State private var tab = DemoLaunch.tab ?? "home"

    private let tabs = [
        ShellTab(id: "home", label: "Overview", icon: "house.fill"),
        ShellTab(id: "agencies", label: "Agencies", icon: "shield.fill"),
        ShellTab(id: "revenue", label: "Revenue", icon: "dollarsign.circle.fill"),
        ShellTab(id: "platform", label: "Platform", icon: "gearshape.fill")
    ]

    var totalMRR: Int { store.seed.agencies.reduce(0) { $0 + $1.monthlyPrice } }

    var body: some View {
        AppShell(title: "Super Admin", subtitle: "HomeHealth Connect Platform", accent: HH.purple, tabs: tabs, tab: $tab, onLogout: store.logout) {
            switch tab {
            case "agencies": agencies
            case "revenue": revenue
            case "platform": platform
            default: home
            }
        }
    }

    private var home: some View {
        VStack(alignment: .leading, spacing: 12) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                StatTile(label: "Platform MRR", value: HH.money(Double(totalMRR)), color: HH.green)
                StatTile(label: "Agencies", value: "\(store.seed.agencies.count)", color: HH.purple)
                StatTile(label: "Clinicians", value: "56", color: HH.blue)
                StatTile(label: "Patients", value: "386", color: HH.teal)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("Annual Recurring Revenue").font(.system(size: 12)).foregroundStyle(HH.textMid)
                Text(HH.money(Double(totalMRR * 12))).font(.system(size: 28, weight: .black)).foregroundStyle(HH.green)
            }
            .hhCard(border: HH.purple.opacity(0.4))
            SectionLabel(text: "Agencies")
            ForEach(store.seed.agencies) { agencyCard($0) }
        }
    }

    private var agencies: some View {
        VStack(spacing: 12) { ForEach(store.seed.agencies) { agencyCard($0) } }
    }

    private var revenue: some View {
        VStack(spacing: 12) {
            ForEach(["enterprise", "growth", "starter"], id: \.self) { plan in
                let price = plan == "enterprise" ? 2999 : plan == "growth" ? 1499 : 699
                let count = store.seed.agencies.filter { $0.plan == plan }.count
                HStack {
                    VStack(alignment: .leading) {
                        TagChip(label: plan, color: plan == "enterprise" ? HH.purple : plan == "growth" ? HH.blue : HH.teal)
                        Text("\(count) \(count == 1 ? "agency" : "agencies") · $\(price)/mo")
                            .font(.system(size: 11)).foregroundStyle(HH.textMid)
                    }
                    Spacer()
                    Text(HH.money(Double(count * price))).font(.system(size: 20, weight: .black)).foregroundStyle(HH.text)
                }
                .hhCard()
            }
        }
    }

    private var platform: some View {
        VStack(spacing: 12) {
            platformRow("lock.fill", "Security status", "Not HIPAA compliant. BAA still required.")
            platformRow("creditcard.fill", "Billing Engine", "Stripe, biweekly & monthly invoices")
            platformRow("brain.head.profile", "AI Risk Model", "Adherence, readmission alerts")
            platformRow("antenna.radiowaves.left.and.right", "EHR Integrations", "Epic, Cerner, MatrixCare")
        }
    }

    private func agencyCard(_ ag: Agency) -> some View {
        HStack {
            Text(ag.logo).font(.system(size: 22))
            VStack(alignment: .leading) {
                Text(ag.name).font(.system(size: 14, weight: .bold)).foregroundStyle(HH.text)
                Text("\(ag.city) · \(ag.plan) · \(ag.invoicePeriod)").font(.system(size: 11)).foregroundStyle(HH.textMid)
            }
            Spacer()
            Text("$\(ag.monthlyPrice)/mo").font(.system(size: 13, weight: .heavy)).foregroundStyle(HH.green)
        }
        .hhCard()
    }

    private func platformRow(_ icon: String, _ title: String, _ detail: String) -> some View {
        HStack {
            Image(systemName: icon).foregroundStyle(HH.purple).frame(width: 28)
            VStack(alignment: .leading) {
                Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(HH.text)
                Text(detail).font(.system(size: 11)).foregroundStyle(HH.textMid)
            }
            Spacer()
        }
        .hhCard()
    }
}
