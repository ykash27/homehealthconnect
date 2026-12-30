import SwiftUI

struct LoginView: View {
    @EnvironmentObject var store: AppStore
    @State private var role: UserRole = .clinician
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                VStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(LinearGradient(colors: [HH.teal, HH.blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 68, height: 68)
                        Image(systemName: "cross.case.fill")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    Text("HomeHealth Connect")
                        .font(.system(size: 24, weight: .black))
                        .foregroundStyle(HH.text)
                    Text("Account sign-in required")
                        .font(.system(size: 12))
                        .foregroundStyle(HH.textMid)
                }
                .padding(.top, 28)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(UserRole.allCases) { item in
                        Button {
                            role = item
                        } label: {
                            VStack(spacing: 4) {
                                Text(item.emoji).font(.system(size: 18))
                                Text(item.label)
                                    .font(.system(size: 11, weight: .bold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .foregroundStyle(role == item ? HH.teal : HH.textMid)
                            .background(role == item ? HH.teal.opacity(0.13) : HH.surface)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(role == item ? HH.teal : HH.border))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("role-\(item.rawValue)")
                        .gridCellColumns(item == .patient ? 2 : 1)
                    }
                }

                Text(role.subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(HH.textMid)
                    .frame(maxWidth: .infinity, alignment: .leading)

                TextField("Email address", text: $email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .padding(13)
                    .background(HH.surface)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(HH.border))
                    .foregroundStyle(HH.text)
                SecureField("Password", text: $password)
                    .padding(13)
                    .background(HH.surface)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(HH.border))
                    .foregroundStyle(HH.text)

                PrimaryButton(title: "Sign In →") {
                    Task { await store.login(email: email, password: password) }
                }
                    .accessibilityIdentifier("sign-in")

                if let loginError = store.loginError {
                    Text(loginError)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(HH.amber)
                }

                Text("SIGN IN WITH AN ASSIGNED ACCOUNT")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.6)
                    .foregroundStyle(HH.teal)
                Text("Not HIPAA compliant. A BAA is not in place.")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(HH.textDim)
            }
            .padding(22)
        }
        .background(HH.bg.ignoresSafeArea())
    }
}
