import SwiftUI

enum Theme {
    enum Colors {
        static let windowBackground = Color(NSColor.windowBackgroundColor)
        static let inputBackground = Color(NSColor.controlBackgroundColor)
        static let tertiaryLabel = Color(NSColor.tertiaryLabelColor)
        static let primary = Color.primary
        static let secondary = Color.secondary
        static let favorite = Color.yellow
        static let userBubbleBackground = Color.blue
        static let userBubbleText = Color.white
        static let statusLive = Color.green
        static let statusInactive = Color.gray
        static let destructive = Color.red
        static let errorBannerBackground = Color.red.opacity(0.1)
        static let sendActive = Color.blue
        static let sendInactive = Color.gray
        static let copyConfirmed = Color.green
        static let welcomeIcon = Color.blue

        static let ansiGray = Color.gray
        static let ansiRed = Color.red
        static let ansiGreen = Color.green
        static let ansiYellow = Color.yellow
        static let ansiBlue = Color.blue
        static let ansiMagenta = Color.purple
        static let ansiCyan = Color.cyan
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
    }

    enum Radius {
        static let field: CGFloat = 7
        static let bubble: CGFloat = 8
    }

    enum Size {
        static let statusDot: CGFloat = 8
        static let validationStroke: CGFloat = 2
        static let modalWidth: CGFloat = 500
        static let minWindowWidth: CGFloat = 500
        static let minWindowHeight: CGFloat = 400
        static let sidebarMinWidth: CGFloat = 200
        static let sidebarIdealWidth: CGFloat = 250
        static let emptyStateIcon: CGFloat = 120
        static let emptyStateOffsetX: CGFloat = 110
        static let inputMinHeight: CGFloat = 24
        static let headerMinHeight: CGFloat = 32
        static let dividerHeight: CGFloat = 16
        static let defaultFontSize: Double = 12.0
        static let minFontSize: Double = 8.0
        static let maxFontSize: Double = 36.0
    }

    enum Typography {
        static let emptyStateTitle = Font.system(size: 20, weight: .medium, design: .rounded)
        static let welcomeIcon = Font.system(size: 60)
        static let input = Font.system(.body, design: .monospaced)

        static func terminal(size: Double, bold: Bool = false) -> Font {
            Font.system(size: size, weight: bold ? .bold : .regular, design: .monospaced)
        }
    }
}
