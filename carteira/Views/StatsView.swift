import SwiftUI
import Charts

struct StatsView: View {
    @Bindable var vm: ExpenseViewModel

    // Estado 100% local — sem conflito com outras tabs
    @State private var showingAddExpense = false
    @State private var categoryDetail:   ExpenseCategory? = nil

    private var filtered:   [Expense] { vm.filteredExpenses() }
    private var byCategory: [(category: ExpenseCategory, total: Double)] {
        vm.totalByCategory(from: filtered)
    }

    private var monthlyTrend: [(month: String, total: Double)] {
        let cal       = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        formatter.locale     = Locale(identifier: "pt_PT")
        let userExp = vm.expenses.filter { $0.userName == vm.currentUser }
        return (0..<6).reversed().map { offset in
            let date  = cal.date(byAdding: .month, value: -offset, to: Date()) ?? Date()
            let total = userExp
                .filter { cal.isDate($0.date, equalTo: date, toGranularity: .month) }
                .reduce(0) { $0 + $1.amount }
            return (month: formatter.string(from: date), total: total)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0F0F1A").ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        periodPicker
                        if byCategory.isEmpty { emptyState } else { categoryChart }
                        monthlyChart
                        if !byCategory.isEmpty { categoryBreakdown }
                    }
                    .padding()
                }
            }
            .navigationTitle("Análise")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingAddExpense = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color(hex: vm.currentUserColor))
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
            }
            // Sheets com estado local
            .sheet(isPresented: $showingAddExpense) { AddExpenseView(vm: vm) }
            .sheet(item: $categoryDetail) { cat in
                CategoryExpensesSheet(vm: vm, category: cat)
            }
            .refreshable { vm.loadData() }
        }
    }

    // MARK: - Seletor de Período
    private var periodPicker: some View {
        PeriodNavigatorView(vm: vm)
    }

    // MARK: - Estado Vazio
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.pie")
                .font(.system(size: 48)).foregroundStyle(.white.opacity(0.15))
            Text("Sem dados neste período")
                .font(.subheadline).foregroundStyle(.white.opacity(0.4))
            Button { showingAddExpense = true } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus").font(.subheadline.weight(.semibold))
                    Text("Adicionar Gasto").font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(Color(hex: vm.currentUserColor))
                .padding(.horizontal, 20).padding(.vertical, 11)
                .background(Color(hex: vm.currentUserColor).opacity(0.12))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color(hex: vm.currentUserColor).opacity(0.3), lineWidth: 1))
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .frame(maxWidth: .infinity).padding(.vertical, 32)
        .background(Color(hex: "1A1A2E")).clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Gráfico Circular + legenda tappável
    private var categoryChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Por Categoria").font(.headline).foregroundStyle(.white)

            Chart(byCategory, id: \.category) { item in
                SectorMark(angle: .value("Total", item.total),
                           innerRadius: .ratio(0.6), angularInset: 2)
                    .foregroundStyle(item.category.color).cornerRadius(4)
            }
            .frame(height: 220)

            // Legenda tappável → abre detalhe
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(byCategory, id: \.category) { item in
                    Button { categoryDetail = item.category } label: {
                        HStack(spacing: 8) {
                            Circle().fill(item.category.color).frame(width: 10, height: 10)
                            Text(item.category.rawValue)
                                .font(.caption).foregroundStyle(.white.opacity(0.7)).lineLimit(1)
                            Spacer()
                            Text(vm.formatCurrency(item.total))
                                .font(.caption.weight(.semibold)).foregroundStyle(.white)
                        }
                        .padding(8)
                        .background(item.category.color.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(ScaleButtonStyle(scale: 0.96))
                }
            }
        }
        .padding()
        .background(Color(hex: "1A1A2E")).clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Gráfico Mensal + melhor/pior mês
    private var monthlyChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Últimos 6 Meses").font(.headline).foregroundStyle(.white)
                Spacer()
                Text(vm.formatCurrency(monthlyTrend.reduce(0) { $0 + $1.total }))
                    .font(.caption.weight(.semibold)).foregroundStyle(.white.opacity(0.4))
            }

            Chart(monthlyTrend, id: \.month) { item in
                BarMark(x: .value("Mês", item.month), y: .value("Total", item.total))
                    .foregroundStyle(LinearGradient(
                        colors: [Color(hex: vm.currentUserColor),
                                 Color(hex: vm.currentUserColor).opacity(0.5)],
                        startPoint: .top, endPoint: .bottom))
                    .cornerRadius(6)
            }
            .frame(height: 180)
            .chartYAxis {
                AxisMarks(preset: .automatic) { _ in
                    AxisGridLine().foregroundStyle(.white.opacity(0.1))
                    AxisValueLabel().foregroundStyle(.white.opacity(0.5))
                }
            }
            .chartXAxis {
                AxisMarks { _ in AxisValueLabel().foregroundStyle(.white.opacity(0.5)) }
            }

            // Badges melhor / pior mês
            let nonZero = monthlyTrend.filter { $0.total > 0 }
            if nonZero.count > 1,
               let best  = nonZero.max(by: { $0.total < $1.total }),
               let worst = nonZero.min(by: { $0.total < $1.total }) {
                HStack(spacing: 12) {
                    trendBadge(label: "Mês mais alto", month: best.month,
                               value: vm.formatCurrency(best.total),   color: Color(hex: "FF6B6B"))
                    trendBadge(label: "Mês mais baixo", month: worst.month,
                               value: vm.formatCurrency(worst.total),  color: Color(hex: "4ECDC4"))
                }
            }
        }
        .padding()
        .background(Color(hex: "1A1A2E")).clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func trendBadge(label: String, month: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(label).font(.caption2).foregroundStyle(.white.opacity(0.45))
            Text(month.capitalized).font(.caption.weight(.bold)).foregroundStyle(color)
            Text(value).font(.caption.weight(.semibold)).foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 10)
        .background(color.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(color.opacity(0.2), lineWidth: 1))
    }

    // MARK: - Breakdown por Categoria (tappável)
    private var categoryBreakdown: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Detalhes por Categoria")
                .font(.headline).foregroundStyle(.white).padding(.bottom, 8)

            ForEach(byCategory, id: \.category) { item in
                let pct   = vm.total(from: filtered) > 0 ? item.total / vm.total(from: filtered) : 0
                let count = filtered.filter { $0.categoryEnum == item.category }.count

                Button { categoryDetail = item.category } label: {
                    VStack(spacing: 8) {
                        HStack {
                            Image(systemName: item.category.icon)
                                .font(.system(size: 14))
                                .foregroundStyle(item.category.color)
                                .frame(width: 30, height: 30)
                                .background(item.category.color.opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 8))

                            Text(item.category.rawValue)
                                .font(.subheadline).foregroundStyle(.white)

                            Spacer()

                            VStack(alignment: .trailing, spacing: 2) {
                                Text(vm.formatCurrency(item.total))
                                    .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                                Text("\(count) gasto\(count == 1 ? "" : "s") · \(Int(pct * 100))%")
                                    .font(.caption2).foregroundStyle(.white.opacity(0.4))
                            }

                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white.opacity(0.2)).padding(.leading, 4)
                        }

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white.opacity(0.08)).frame(height: 5)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(item.category.color)
                                    .frame(width: geo.size.width * pct, height: 5)
                            }
                        }
                        .frame(height: 5)
                    }
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(ScaleButtonStyle(scale: 0.98))

                if item.category != byCategory.last?.category {
                    Divider().background(.white.opacity(0.06))
                }
            }
        }
        .padding()
        .background(Color(hex: "1A1A2E")).clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Sheet: Despesas de uma Categoria (edita dentro do sheet — sem dismiss)
struct CategoryExpensesSheet: View {
    let vm: ExpenseViewModel
    let category: ExpenseCategory

    @Environment(\.dismiss) private var dismiss
    // Estado local: abre AddExpenseView como sheet aninhado sem fechar este primeiro
    @State private var editingExpense: Expense? = nil

    private var expenses: [Expense] {
        vm.filteredExpenses()
            .filter { $0.categoryEnum == category }
            .sorted { $0.date > $1.date }
    }

    private var total: Double { expenses.reduce(0) { $0 + $1.amount } }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0F0F1A").ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        // Cabeçalho
                        VStack(spacing: 12) {
                            Image(systemName: category.icon)
                                .font(.system(size: 32))
                                .foregroundStyle(category.color)
                                .frame(width: 72, height: 72)
                                .background(category.color.opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 20))

                            VStack(spacing: 4) {
                                Text(vm.formatCurrency(total))
                                    .font(.system(size: 32, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                Text("\(expenses.count) gasto\(expenses.count == 1 ? "" : "s") · \(vm.selectedPeriod.rawValue)")
                                    .font(.subheadline).foregroundStyle(.white.opacity(0.45))
                            }
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 24)
                        .background(Color(hex: "1A1A2E")).clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16)
                            .stroke(category.color.opacity(0.3), lineWidth: 1))

                        // Lista
                        if expenses.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "tray.fill")
                                    .font(.system(size: 36)).foregroundStyle(.white.opacity(0.15))
                                Text("Sem gastos em \(category.rawValue)")
                                    .font(.subheadline).foregroundStyle(.white.opacity(0.4))
                            }
                            .frame(maxWidth: .infinity).padding(.vertical, 32)
                        } else {
                            VStack(spacing: 0) {
                                ForEach(expenses) { expense in
                                    Button {
                                        editingExpense = expense   // estado LOCAL — não fecha o sheet
                                    } label: {
                                        HStack(spacing: 14) {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(expense.title)
                                                    .font(.subheadline.weight(.semibold))
                                                    .foregroundStyle(.white).lineLimit(1)
                                                Text(formattedDate(expense.date))
                                                    .font(.caption).foregroundStyle(.white.opacity(0.4))
                                            }

                                            Spacer()

                                            VStack(alignment: .trailing, spacing: 2) {
                                                Text(vm.formatCurrency(expense.amount))
                                                    .font(.subheadline.weight(.bold)).foregroundStyle(.white)
                                                if !expense.note.isEmpty {
                                                    Text(expense.note)
                                                        .font(.caption2)
                                                        .foregroundStyle(.white.opacity(0.35)).lineLimit(1)
                                                }
                                            }

                                            Image(systemName: "pencil")
                                                .font(.caption)
                                                .foregroundStyle(category.color.opacity(0.6))
                                        }
                                        .padding(.horizontal)
                                        .padding(.vertical, 14)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(ScaleButtonStyle(scale: 0.98))

                                    if expense.id != expenses.last?.id {
                                        Divider().background(.white.opacity(0.06)).padding(.horizontal)
                                    }
                                }
                            }
                            .background(Color(hex: "1A1A2E"))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(category.rawValue)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fechar") { dismiss() }.foregroundStyle(.white.opacity(0.6))
                }
            }
            // Sheet aninhado — abre EditView em cima deste sheet sem fechar primeiro
            .sheet(item: $editingExpense) { expense in
                AddExpenseView(vm: vm, expenseToEdit: expense)
            }
        }
    }

    private func formattedDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.locale    = Locale(identifier: "pt_PT")
        return f.string(from: date)
    }
}
