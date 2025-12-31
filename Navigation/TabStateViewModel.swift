import SwiftUI

enum Tab: Hashable {
    case overview
    case execute
    case plan
    case reflect
}

@MainActor
final class TabStateViewModel: ObservableObject {
    @Published var selectedTab: Tab = .overview
    @Published var overviewPath = NavigationPath()
    @Published var executePath = NavigationPath()
    @Published var planPath = NavigationPath()
    @Published var reflectPath = NavigationPath()
}
