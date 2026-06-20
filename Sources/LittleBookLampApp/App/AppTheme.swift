import SwiftUI

enum AppTheme {
    enum Colors {
        static let forest = Color(red: 0.18, green: 0.48, blue: 0.42)
        static let sunlight = Color(red: 0.97, green: 0.72, blue: 0.28)
        static let sky = Color(red: 0.30, green: 0.55, blue: 0.82)
        static let paper = Color(red: 0.98, green: 0.97, blue: 0.93)
        static let ink = Color(red: 0.15, green: 0.16, blue: 0.18)
        static let coral = Color(red: 0.88, green: 0.38, blue: 0.32)
    }

    static let cardRadius: CGFloat = 8
}

struct LampCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(18)
            .background(.white.opacity(0.88))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous)
                    .stroke(.black.opacity(0.06), lineWidth: 1)
            }
    }
}

extension View {
    func lampCard() -> some View {
        modifier(LampCardModifier())
    }
}

