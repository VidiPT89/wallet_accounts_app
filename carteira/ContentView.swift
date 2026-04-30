import SwiftUI

struct ContentView: View {
    @State private var vm = ExpenseViewModel()
    @State private var showSplash = true

    var body: some View {
        ZStack {
            if showSplash {
                SplashView { showSplash = false }
                    .transition(.opacity)
                    .zIndex(10)
            } else if vm.currentUser.isEmpty {
                UserSelectorView(vm: vm)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.96)),
                        removal: .opacity
                    ))
            } else if !vm.isAuthenticated {
                PasswordView(vm: vm) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        vm.currentUser = ""
                        vm.isAuthenticated = false
                    }
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .bottom)),
                    removal: .opacity
                ))
            } else {
                MainTabView(vm: vm)
                    .id(vm.currentUser)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.96)),
                        removal: .opacity
                    ))
            }
        }
        .animation(.easeInOut(duration: 0.35), value: showSplash)
        .animation(.easeInOut(duration: 0.35), value: vm.currentUser)
        .animation(.easeInOut(duration: 0.35), value: vm.isAuthenticated)
        .onChange(of: vm.isAuthenticated) { _, authenticated in
            if authenticated { vm.loadData() }
        }
    }
}

struct MainTabView: View {
    @Bindable var vm: ExpenseViewModel

    var body: some View {
        TabView {
            DashboardView(vm: vm)
                .tabItem { Label("Início", systemImage: "house.fill") }
            ExpensesListView(vm: vm)
                .tabItem { Label("Gastos", systemImage: "list.bullet") }
            PartilhadoView(vm: vm)
                .tabItem { Label("Juntos", systemImage: "person.2.fill") }
            StatsView(vm: vm)
                .tabItem { Label("Análise", systemImage: "chart.pie.fill") }
            SettingsView(vm: vm)
                .tabItem { Label("Definições", systemImage: "gear") }
        }
        .tint(Color(hex: vm.currentUserColor))
    }
}
