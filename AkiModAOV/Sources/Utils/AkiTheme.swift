import SwiftUI

enum AkiTheme {
    static let background    = Color(hex: "#0A0C10")
    static let surface       = Color(hex: "#111520")
    static let surfaceHigh   = Color(hex: "#181D2A")
    static let border        = Color(hex: "#1E2740")
    static let tabBar        = Color(hex: "#0D1018")
    static let accent        = Color(hex: "#00E5FF")
    static let accentDim     = Color(hex: "#0097A7")
    static let accentGlow    = Color(hex: "#00E5FF").opacity(0.18)
    static let success       = Color(hex: "#00E676")
    static let warning       = Color(hex: "#FFB300")
    static let danger        = Color(hex: "#FF1744")
    static let info          = Color(hex: "#448AFF")
    static let textPrimary   = Color(hex: "#E8EAF0")
    static let textSecondary = Color(hex: "#7986A0")
    static let textDisabled  = Color(hex: "#3D4560")
    static let cardGradient = LinearGradient(colors: [Color(hex: "#111520"), Color(hex: "#0D1220")], startPoint: .top, endPoint: .bottom)
    static let accentGradient = LinearGradient(colors: [Color(hex: "#00E5FF"), Color(hex: "#0097A7")], startPoint: .leading, endPoint: .trailing)
    static let dangerGradient = LinearGradient(colors: [Color(hex: "#FF1744"), Color(hex: "#B71C1C")], startPoint: .leading, endPoint: .trailing)
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")))
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

struct AkiCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .background(AkiTheme.surfaceHigh)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(AkiTheme.border, lineWidth: 1))
    }
}

struct AkiButton: View {
    let title: String; let icon: String?; let style: ButtonStyle; let action: () -> Void
    enum ButtonStyle { case primary, secondary, danger, ghost }
    init(_ title: String, icon: String? = nil, style: ButtonStyle = .primary, action: @escaping () -> Void) {
        self.title = title; self.icon = icon; self.style = style; self.action = action
    }
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon { Image(systemName: icon).font(.system(size: 14, weight: .semibold)) }
                Text(title).font(.system(size: 14, weight: .bold))
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(background)
            .foregroundColor(foreground)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(borderColor, lineWidth: style == .ghost ? 1 : 0))
        }
    }
    private var background: some View {
        Group {
            switch style {
            case .primary:  AkiTheme.accentGradient.eraseToAnyView()
            case .secondary: Color(hex: "#1E2740").eraseToAnyView()
            case .danger:   AkiTheme.dangerGradient.eraseToAnyView()
            case .ghost:    Color.clear.eraseToAnyView()
            }
        }
    }
    private var foreground: Color {
        switch style {
        case .primary: return AkiTheme.background
        case .secondary: return AkiTheme.textPrimary
        case .danger: return .white
        case .ghost: return AkiTheme.accent
        }
    }
    private var borderColor: Color { style == .ghost ? AkiTheme.border : .clear }
}

struct AkiSectionHeader: View {
    let title: String; let icon: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 12, weight: .bold)).foregroundColor(AkiTheme.accent)
            Text(title).font(.system(size: 11, weight: .bold)).foregroundColor(AkiTheme.textSecondary).tracking(1.2)
        }
    }
}

struct AkiBadge: View {
    let text: String; let color: Color
    var body: some View {
        Text(text).font(.system(size: 10, weight: .bold))
            .padding(.horizontal, 7).padding(.vertical, 3)
            .background(color.opacity(0.18)).foregroundColor(color)
            .clipShape(Capsule()).overlay(Capsule().stroke(color.opacity(0.4), lineWidth: 1))
    }
}

struct PageHeader: View {
    let title: String; let subtitle: String; let icon: String
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(AkiTheme.accentGlow).frame(width: 48, height: 48)
                Image(systemName: icon).font(.system(size: 22, weight: .bold)).foregroundColor(AkiTheme.accent)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 20, weight: .black)).foregroundColor(AkiTheme.textPrimary)
                Text(subtitle).font(.system(size: 12)).foregroundColor(AkiTheme.textSecondary)
            }
            Spacer()
        }
        .padding(.horizontal, 16).padding(.top, 8)
    }
}

struct AkiTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(.system(size: 13)).foregroundColor(AkiTheme.textPrimary)
            .padding(.horizontal, 12).padding(.vertical, 10)
            .background(AkiTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(AkiTheme.border, lineWidth: 1))
    }
}

struct StatBadge: View {
    let label: String; let value: String
    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.system(size: 16, weight: .black)).foregroundColor(AkiTheme.accent)
            Text(label).font(.caption2).foregroundColor(AkiTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

extension View {
    func eraseToAnyView() -> AnyView { AnyView(self) }
}
