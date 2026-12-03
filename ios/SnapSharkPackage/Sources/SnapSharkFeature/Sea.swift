import SwiftUI
import UIKit

enum ThisDevice {
    static var name: String {
        UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone"
    }
}

/// Ocean surfaces from the website. The page sits behind; rows step one shade lighter.
enum Sea {
    static let deep = Color(red: 0.012, green: 0.094, blue: 0.125)
    static let card = Color(red: 0.024, green: 0.149, blue: 0.184)
    static let teal = Color(red: 0.494, green: 0.784, blue: 0.753)
}

extension View {
    func seaScreen() -> some View {
        background(Sea.deep.ignoresSafeArea())
    }

    func seaRow() -> some View {
        listRowBackground(Sea.card)
    }
}
