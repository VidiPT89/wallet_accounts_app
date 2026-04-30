import SwiftUI
import Charts

struct DashboardView: View {
    @Bindable var vm: ExpenseViewModel

    @State private var showDailySheet    = false
    @State private var showCategorySheet = false

    private var filtered: [Expense] { vm.filteredExpenses() }
    private var total:    Double    { vm.total(from: filtered) }
    private var biggestExpense: Expense? { filtered.max(by: { $0.amount < $1.amount }) }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0F0F1A").ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        userHeader
                        periodPicker
                        totalCard
                        quickStatsRow
                        recentExpenses
                    }
                    .padding()
                }

                if vm.isLoading {
                    ProgressView().tint(.white).scaleEffect(1.4)
                }
            }
            .navigationTitle("As nossas Carteiras")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        vm.showingAddExpense = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color(hex: vm.currentUserColor))
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
            }
            .sheet(isPresented: $vm.showingAddExpense) { AddExpenseView(vm: vm) }
            .sheet(item: $vm.expenseToEdit) { AddExpenseView(vm: vm, expenseToEdit: $0) }
            .sheet(isPresented: $showDailySheet)    { DailyBreakdownSheet(vm: vm) }
            .sheet(isPresented: $showCategorySheet) { CategoryBreakdownSheet(vm: vm) }
            .alert("Alerta", isPresented: $vm.showAlert) {
                Button("OK", role: .cancel) {}
            } message: { Text(vm.alertMessage) }
            .refreshable { vm.loadData() }
        }
    }

    // MARK: - Cabeçalho
    private var userHeader: some View {
        HStack(spacing: 12) {
            Image(vm.currentUserPhoto)
                .resizable().scaledToFill()
                .frame(width: 52, height: 52).clipShape(Circle())
                .overlay(Circle().stroke(Color(hex: vm.currentUserColor), lineWidth: 2))
                .shadow(color: Color(hex: vm.currentUserColor).opacity(0.4), radius: 8, x: 0, y: 4)

            VStack(alignment: .leading, spacing: 2) {
                Text("Olá, \(vm.currentUserName)")
                    .font(.headline).foregroundStyle(.white)
                Text("Os teus gastos")
                    .font(.caption).foregroundStyle(.white.opacity(0.45))
            }
            Spacer()
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Seletor de Período
    private var periodPicker: some View {
        PeriodNavigatorView(vm: vm)
    }

    // MARK: - Cartão do Total
    private var totalCard: some View {
        VStack(spacing: 8) {
            Text("Total \(vm.selectedPeriod.rawValue)")
                .font(.subheadline).foregroundStyle(.white.opacity(0.6))
            Text(vm.formatCurrency(total))
                .font(.system(size: 44, weight: .bold, design: .rounded)).foregroundStyle(.white)
            Text("\(filtered.count) transação\(filtered.count == 1 ? "" : "ões")")
                .font(.caption).foregroundStyle(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity).padding(.vertical, 28)
        .background(LinearGradient(
            colors: [Color(hex: "1A1A2E"), Color(hex: "16213E")],
            startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20)
            .stroke(Color(hex: vm.currentUserColor).opacity(0.3), lineWidth: 1))
        .shadow(color: Color(hex: vm.currentUserColor).opacity(0.12), radius: 12, x: 0, y: 6)
    }

    // MARK: - Estatísticas Rápidas (funcionais)
    private var quickStatsRow: some View {
        HStack(spacing: 12) {
            // Média Diária → abre breakdown diário
            statCard(
                title: "Média Diária",
                value: vm.formatCurrency(vm.dailyAverage(from: vm.userExpenses())),
                icon: "calendar.day.timeline.left",
                color: Color(hex: "4ECDC4")
            ) { showDailySheet = true }

            // Maior Gasto → abre despesa para editar
            statCard(
                title: "Maior Gasto",
                value: vm.formatCurrency(filtered.map(\.amount).max() ?? 0),
                icon: "arrow.up.circle.fill",
                color: Color(hex: "FF6B6B")
            ) {
                if let biggest = biggestExpense { vm.expenseToEdit = biggest }
            }

            // Categorias → abre análise por categoria
            statCard(
                title: "Categorias",
                value: "\(Set(filtered.map(\.category)).count)",
                icon: "tag.fill",
                color: Color(hex: "FFE66D")
            ) { showCategorySheet = true }
        }
    }

    private func statCard(title: String, value: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: icon).font(.title3).foregroundStyle(color)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.2))
                }
                Text(value).font(.subheadline.weight(.bold)).foregroundStyle(.white)
                Text(title).font(.caption2).foregroundStyle(.white.opacity(0.5))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(LinearGradient(
                colors: [Color(hex: "1A1A2E"), Color(hex: "16213E")],
                startPoint: .topLeading, endPoint: .bottomTrailing))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.2), lineWidth: 1))
            .shadow(color: color.opacity(0.12), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Despesas Recentes
    private var recentExpenses: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recentes").font(.headline).foregroundStyle(.white)
                Spacer()
                NavigationLink("Ver todos") { ExpensesListView(vm: vm) }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color(hex: vm.currentUserColor))
            }

            if filtered.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "tray.fill")
                        .font(.system(size: 36)).foregroundStyle(.white.opacity(0.15))
                    Text("Sem gastos neste período")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.35))
                }
                .frame(maxWidth: .infinity).padding(.vertical, 24)
            } else {
                ForEach(filtered.prefix(5)) { expense in
                    Button {
                        vm.expenseToEdit = expense
                    } label: {
                        ExpenseRowView(expense: expense, vm: vm)
                    }
                    .buttonStyle(.plain)

                    if expense.id != filtered.prefix(5).last?.id {
                        Divider().background(.white.opacity(0.06))
                    }
                }
            }
        }
        .padding()
        .background(Color(hex: "1A1A2E"))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
    }

}

// MARK: - Sheet: Média Diária
struct DailyBreakdownSheet: View {
    let vm: ExpenseViewModel
    @Environment(\.dismiss) private var dismiss

    private var last14Days: [(label: String, date: Date, total: Double)] {
        let cal = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        formatter.locale = Locale(identifier: "pt_PT")
        return (0..<14).reversed().map { offset in
            let date  = cal.date(byAdding: .day, value: -offset, to: Date()) ?? Date()
            let total = vm.expenses
                .filter { $0.userName == vm.currentUser && cal.isDate($0.date, inSameDayAs: date) }
                .reduce(0) { $0 + $1.amount }
            let label = cal.isDateInToday(date) ? "Hoje" :
                        cal.isDateInYesterday(date) ? "Ontem" :
                        formatter.string(from: date)
            return (label: label, date: date, total: total)
        }
    }

    private var monthTotal: Double { last14Days.reduce(0) { $0 + $1.total } }
    private var dailyAvg:   Double { vm.dailyAverage(from: vm.userExpenses()) }
    private var maxValue:   Double { last14Days.map(\.total).max() ?? 1 }
    private var color: Color { Color(hex: vm.currentUserColor) }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0F0F1A").ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        // Resumo
                        HStack(spacing: 16) {
                            summaryBox(title: "Média Diária", value: vm.formatCurrency(dailyAvg), color: Color(hex: "4ECDC4"))
                            summaryBox(title: "Últimos 14 dias", value: vm.formatCurrency(monthTotal), color: color)
                        }
                        .padding(.horizontal)

                        // Gráfico de barras
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Gasto por Dia")
                                .font(.headline).foregroundStyle(.white).padding(.horizontal)

                            Chart(last14Days, id: \.label) { item in
                                BarMark(x: .value("Dia", item.label), y: .value("Total", item.total))
                                    .foregroundStyle(LinearGradient(
                                        colors: [color, color.opacity(0.5)],
                                        startPoint: .top, endPoint: .bottom))
                                    .cornerRadius(6)
                            }
                            .frame(height: 200)
                            .chartYAxis {
                                AxisMarks(preset: .automatic) { _ in
                                    AxisGridLine().foregroundStyle(.white.opacity(0.08))
                                    AxisValueLabel().foregroundStyle(.white.opacity(0.4))
                                }
                            }
                            .chartXAxis {
                                AxisMarks(values: .stride(by: 2)) { _ in
                                    AxisValueLabel().foregroundStyle(.white.opacity(0.4))
                                }
                            }
                            .padding(.horizontal)
                        }
                        .padding(.vertical)
                        .background(Color(hex: "1A1A2E"))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)

                        // Lista diária
                        VStack(spacing: 0) {
                            ForEach(last14Days.reversed(), id: \.label) { item in
                                HStack {
                                    Text(item.label)
                                        .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                                    Spacer()
                                    if item.total > 0 {
                                        Text(vm.formatCurrency(item.total))
                                            .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                                    } else {
                                        Text("—").foregroundStyle(.white.opacity(0.2))
                                    }
                                }
                                .padding(.horizontal).padding(.vertical, 12)
                                Divider().background(.white.opacity(0.06))
                            }
                        }
                        .background(Color(hex: "1A1A2E"))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Média Diária")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fechar") { dismiss() }.foregroundStyle(.white.opacity(0.6))
                }
            }
        }
    }

    private func summaryBox(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(value).font(.title3.weight(.bold)).foregroundStyle(.white)
            Text(title).font(.caption).foregroundStyle(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity).padding(.vertical, 18)
        .background(Color(hex: "1A1A2E"))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.3), lineWidth: 1))
    }
}

// MARK: - Sheet: Categorias
struct CategoryBreakdownSheet: View {
    let vm: ExpenseViewModel
    @Environment(\.dismiss) private var dismiss

    private var filtered:   [Expense] { vm.filteredExpenses() }
    private var byCategory: [(category: ExpenseCategory, total: Double)] { vm.totalByCategory(from: filtered) }
    private var grandTotal: Double { vm.total(from: filtered) }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0F0F1A").ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        if byCategory.isEmpty {
                            VStack(spacing: 16) {
                                Spacer(minLength: 60)
                                Image(systemName: "tag.slash").font(.system(size: 48)).foregroundStyle(.white.opacity(0.2))
                                Text("Sem dados neste período")
                                    .font(.subheadline).foregroundStyle(.white.opacity(0.4))
                            }
                        } else {
                            // Gráfico circular
                            Chart(byCategory, id: \.category) { item in
                                SectorMark(angle: .value("Total", item.total),
                                           innerRadius: .ratio(0.58), angularInset: 2)
                                    .foregroundStyle(item.category.color).cornerRadius(4)
                            }
                            .frame(height: 240)
                            .padding(.horizontal)

                            // Lista por categoria
                            VStack(spacing: 0) {
                                ForEach(byCategory, id: \.category) { item in
                                    let pct = grandTotal > 0 ? item.total / grandTotal : 0
                                    VStack(spacing: 8) {
                                        HStack {
                                            Image(systemName: item.category.icon)
                                                .foregroundStyle(item.category.color).frame(width: 28)
                                            Text(item.category.rawValue)
                                                .font(.subheadline).foregroundStyle(.white)
                                            Spacer()
                                            VStack(alignment: .trailing, spacing: 2) {
                                                Text(vm.formatCurrency(item.total))
                                                    .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                                                Text("\(Int(pct * 100))%")
                                                    .font(.caption2).foregroundStyle(.white.opacity(0.4))
                                            }
                                        }
                                        GeometryReader { geo in
                                            ZStack(alignment: .leading) {
                                                RoundedRectangle(cornerRadius: 4)
                                                    .fill(Color.white.opacity(0.07)).frame(height: 5)
                                                RoundedRectangle(cornerRadius: 4)
                                                    .fill(item.category.color)
                                                    .frame(width: geo.size.width * pct, height: 5)
                                            }
                                        }
                                        .frame(height: 5)
                                    }
                                    .padding(.horizontal).padding(.vertical, 14)
                                    if item.category != byCategory.last?.category {
                                        Divider().background(.white.opacity(0.06))
                                    }
                                }
                            }
                            .background(Color(hex: "1A1A2E"))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Por Categoria")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fechar") { dismiss() }.foregroundStyle(.white.opacity(0.6))
                }
            }
        }
    }
}
