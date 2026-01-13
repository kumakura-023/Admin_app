import SwiftUI

struct AppRootView: View {
    @StateObject private var tabState = TabStateViewModel()
    @Environment(\.scenePhase) private var scenePhase
    
    // Instantiate repositories at the root level to share state (InMemory)
    private let goalRepository = InMemoryGoalRepository()
    private let milestoneRepository = InMemoryMilestoneRepository()
    private let weeklyObjectiveRepository = InMemoryWeeklyObjectiveRepository()
    private let lifecycleManager = AppLifecycleManager()

    var body: some View {
        TabView(selection: $tabState.selectedTab) {
            NavigationStack(path: $tabState.overviewPath) {
                OverviewView(
                    goalRepository: goalRepository,
                    weeklyObjectiveRepository: weeklyObjectiveRepository
                )
            }
            .tabItem {
                Label("Overview", systemImage: "square.grid.2x2")
            }
            .tag(Tab.overview)

            NavigationStack(path: $tabState.executePath) {
                MomentumView(
                    dailyTraceRepository: nil, // Not implemented yet
                    weeklyObjectiveRepository: weeklyObjectiveRepository,
                    milestoneRepository: milestoneRepository,
                    goalRepository: goalRepository
                )
            }
            .tabItem {
                Label("Execute", systemImage: "bolt")
            }
            .tag(Tab.execute)

            NavigationStack(path: $tabState.planPath) {
                WeeklyExecutionView()
            }
            .tabItem {
                Label("Plan", systemImage: "calendar")
            }
            .tag(Tab.plan)

            NavigationStack(path: $tabState.reflectPath) {
                ReflectionView()
            }
            .tabItem {
                Label("Reflect", systemImage: "sparkles")
            }
            .tag(Tab.reflect)
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                lifecycleManager.refreshIfNeeded()
            }
        }
    }
}
