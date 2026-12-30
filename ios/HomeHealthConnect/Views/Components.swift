import SwiftUI
import UIKit

struct StatTile: View {
    var label: String
    var value: String
    var color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(value)
                .font(.system(size: 22, weight: .black))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(HH.textMid)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .hhCard()
    }
}

struct TagChip: View {
    var label: String
    var color: Color
    var body: some View {
        Text(label)
            .font(.system(size: 10, weight: .bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .foregroundStyle(color)
            .background(color.opacity(0.16))
            .clipShape(Capsule())
    }
}

struct SectionLabel: View {
    var text: String
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .bold))
            .tracking(0.6)
            .foregroundStyle(HH.textMid)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PrimaryButton: View {
    var title: String
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .heavy))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundStyle(.white)
                .background(LinearGradient(colors: [HH.teal, HH.blue], startPoint: .leading, endPoint: .trailing))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

struct ShellTab: Identifiable {
    var id: String
    var label: String
    var icon: String
}

struct AppShell<Content: View>: View {
    var title: String
    var subtitle: String
    var accent: Color
    var tabs: [ShellTab]
    @Binding var tab: String
    var onLogout: () -> Void
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(subtitle.uppercased())
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(0.9)
                        .foregroundStyle(HH.textDim)
                    Text(title)
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundStyle(HH.text)
                        .lineLimit(1)
                }
                Spacer()
                Button(action: onLogout) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .foregroundStyle(HH.textMid)
                        .padding(10)
                        .background(HH.surface)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(HH.border))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .accessibilityIdentifier("sign-out")
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 10)
            .background(LinearGradient(colors: [HH.surface, HH.bg], startPoint: .top, endPoint: .bottom))

            ScrollView {
                content
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
            }

            HStack {
                ForEach(tabs) { item in
                    Button {
                        tab = item.id
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: item.icon)
                                .font(.system(size: 16, weight: .semibold))
                            Text(item.label)
                                .font(.system(size: 9, weight: .bold))
                        }
                        .foregroundStyle(tab == item.id ? accent : HH.textDim)
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("tab-\(item.id)")
                }
            }
            .padding(.top, 10)
            .padding(.bottom, 8)
            .background(Color(hex: 0x060C18))
            .overlay(alignment: .top) { Rectangle().fill(HH.border).frame(height: 1) }
        }
        .background(HH.bg.ignoresSafeArea())
    }
}

struct ExerciseThumb: View {
    var name: String?

    var body: some View {
        if let image = bundledImage {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            HH.surfaceUp
        }
    }

    private var bundledImage: UIImage? {
        guard let name, !name.isEmpty else { return nil }
        let base = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        let url = Bundle.main.url(forResource: base, withExtension: ext, subdirectory: "hep-images")
            ?? Bundle.main.url(forResource: base, withExtension: ext)
        guard let url else { return nil }
        return UIImage(contentsOfFile: url.path)
    }
}

struct ExerciseRow: View {
    var exercise: Exercise
    var added: Bool = false
    var compact: Bool = false
    var onToggle: (() -> Void)? = nil
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                ExerciseThumb(name: exercise.photo)
                    .frame(width: compact ? 48 : 64, height: compact ? 48 : 64)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.name)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(HH.text)
                    Text("\(exercise.sets) sets · \(exercise.reps) reps · \(exercise.dur) · \(exercise.diff)")
                        .font(.system(size: 11))
                        .foregroundStyle(HH.textMid)
                    Text(exercise.r.capitalized)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(HH.teal)
                }
                Spacer()
                if let onToggle {
                    Button(action: onToggle) {
                        Image(systemName: added ? "checkmark.circle.fill" : "plus.circle")
                            .font(.system(size: 22))
                            .foregroundStyle(added ? HH.green : HH.teal)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("exercise-toggle-\(exercise.id)")
                }
            }
            if !compact || expanded {
                Text(exercise.desc)
                    .font(.system(size: 12))
                    .foregroundStyle(HH.textMid)
                Text(exercise.prec)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(HH.amber)
                if let credit = exercise.photoCredit, !credit.isEmpty {
                    Text(credit)
                        .font(.system(size: 10))
                        .foregroundStyle(HH.textMid)
                }
            }
        }
        .hhCard()
        .onTapGesture { expanded.toggle() }
    }
}

struct ReferralCard: View {
    @EnvironmentObject var store: AppStore
    var referral: Referral
    var showActions: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(referral.age == nil ? referral.name : "\(referral.name), \(referral.age!)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(HH.text)
                Spacer()
                TagChip(label: referral.urgency, color: HH.risk(referral.urgency))
            }
            Text(referral.insurance)
                .font(.system(size: 11))
                .foregroundStyle(HH.textMid)
            Text(referral.dx)
                .font(.system(size: 12))
                .foregroundStyle(HH.textMid)
            Button {
                store.openMaps(referral.addr)
            } label: {
                Label(referral.addr, systemImage: "location.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(HH.blue)
            }
            .buttonStyle(.plain)
            Text("🏥 \(referral.sentBy) · \(referral.sentAt)")
                .font(.system(size: 10))
                .foregroundStyle(HH.textDim)
            if showActions {
                HStack {
                    Button("Decline") { store.declineReferral(referral.id) }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(HH.surfaceUp)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    Button("Accept Patient") { store.acceptReferral(referral.id) }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .foregroundStyle(.white)
                        .background(LinearGradient(colors: [HH.green, HH.teal], startPoint: .leading, endPoint: .trailing))
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                }
                .font(.system(size: 12, weight: .bold))
                .buttonStyle(.plain)
            } else {
                TagChip(label: referral.status, color: referral.status == "accepted" ? HH.green : HH.textMid)
            }
        }
        .hhCard(border: HH.risk(referral.urgency).opacity(0.45))
        .accessibilityIdentifier("referral-\(referral.id)")
    }
}

struct MiamiMapView: View {
    var referrals: [Referral]
    var clinicians: [Clinician]
    var selectedId: String?
    var onSelect: (Referral) -> Void

    private let minLat = 25.735, maxLat = 25.81, minLng = -80.28, maxLng = -80.165

    var body: some View {
        GeometryReader { geo in
            ZStack {
                RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0x0B1825))
                ForEach(clinicians) { cl in
                    Circle()
                        .fill(HH.teal)
                        .frame(width: 12, height: 12)
                        .position(point(lat: cl.lat, lng: cl.lng, in: geo.size))
                }
                ForEach(referrals) { ref in
                    Button {
                        onSelect(ref)
                    } label: {
                        Circle()
                            .fill(HH.risk(ref.urgency))
                            .frame(width: selectedId == ref.id ? 18 : 12, height: selectedId == ref.id ? 18 : 12)
                            .overlay(Circle().stroke(.white, lineWidth: selectedId == ref.id ? 2 : 1))
                    }
                    .position(point(lat: ref.lat, lng: ref.lng, in: geo.size))
                }
            }
        }
        .frame(height: 200)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(HH.border))
    }

    private func point(lat: Double, lng: Double, in size: CGSize) -> CGPoint {
        let x = (lng - minLng) / (maxLng - minLng) * size.width
        let y = (maxLat - lat) / (maxLat - minLat) * size.height
        return CGPoint(x: x, y: y)
    }
}
