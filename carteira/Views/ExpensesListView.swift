import SwiftUI

struct ExpensesListView: View {
    @Bindable var vm: ExpenseViewModel

    private var filtered: [Expense] { vm.filteredExpenses() }

    private var groupedExpenses: [(String, [Expense])] {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "pt_PT")

        var groups: [String: [Expense]] = [:]
        for e in filtered {
            let key = Calendar.current.isDateInToday(e.date)     ? "Hoje"  :
                      Calendar.current.isDateInYesterday(e.date) ? "Ontem" :
                      formatter.string(from: e.date)
            groups[key, default: []].append(e)
        }
        return groups.sorted { a, b in
            let d1 = filtered.first(where: { groupKey($0) == a.0 })?.date ?? .now
            let d2 = filtered.first(where: { groupKey($0) == b.0 })?.date ?? .now
            return d1 > d2
        }
    }

    private func groupKey(_ e: Expense) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "pt_PT")
        return Calendar.current.isDateInToday(e.date)     ? "Hoje"  :
               Calendar.current.isDateInYesterday(e.date) ? "Ontem" :
               formatter.string(from: e.date)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0F0F1A").ignoresSafeArea()

                VStack(spacing: 0) {
                    PeriodNavigatorView(vm: vm)
                        .padding(.horizontal)
                        .padding(.top, 8)

                    categoryFilter
                        .padding(.horizontal)
                        .padding(.top, 6)

                    if filtered.isEmpty {
                        emptyState
                    } else {
                        List {
                            ForEach(groupedExpenses, id: \.0) { group in
                                Section {
                                    ForEach(group.1.sorted { $0.date > $1.date }) { expense in
                                        // Toda a linha é tappável para editar
                                        Button {
                                            vm.expenseToEdit = expense
                                        } label: {
                                            ExpenseRowView(expense: expense, vm: vm)
                                        }
                                        .buttonStyle(.plain)
                                        .listRowBackground(Color(hex: "1A1A2E"))
                                        .listRowSeparator(.hidden)
                                        // Swipe-left: só apagar (editar é via toque)
                                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                            Button(role: .destructive) {
                                                vm.deleteExpense(id: expense.id)
                                            } label: {
                                                Label("Apagar", systemImage: "trash")
                                            }
                                        }
                                    }
                                } header: {
                                    Text(group.0)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.white.opacity(0.5))
                                }
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
                }
            }
            .navigationTitle("Gastos")
            .navigationBarTitleDisplayMode(.large)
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
            .sheet(isPresented: $vm.showingAddExpense) {
                AddExpenseView(vm: vm)
            }
            .sheet(item: $vm.expenseToEdit) { expense in
                AddExpenseView(vm: vm, expenseToEdit: expense)
            }
            .refreshable {
                vm.loadData()
            }
        }
    }

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(label: "Todos", icon: "square.grid.2x2", category: nil)
                ForEach(ExpenseCategory.allCases, id: \.self) { cat in
                    filterChip(label: cat.rawValue, icon: cat.icon, category: cat)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func filterChip(label: String, icon: String, category: ExpenseCategory?) -> some View {
        let isSelected = vm.selectedCategory == category
        return Button {
            withAnimation(.spring(duration: 0.2)) {
                vm.selectedCategory = isSelected ? nil : category
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.caption)
                Text(label).font(.caption.weight(.semibold))
            }
            .foregroundStyle(isSelected ? .black : .white.opacity(0.7))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? (category?.color ?? Color(hex: "A78BFA")) : Color(hex: "1A1A2E"))
            .clipShape(Capsule())
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "tray.fill")
                .font(.system(size: 52))
                .foregroundStyle(.white.opacity(0.15))
            VStack(spacing: 6) {
                Text("Sem gastos")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.4))
                Text("Adiciona o teu primeiro gasto")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.25))
            }
            Button {
                vm.showingAddExpense = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus").font(.subheadline.weight(.semibold))
                    Text("Adicionar Gasto").font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(Color(hex: vm.currentUserColor))
                .padding(.horizontal, 20)
                .padding(.vertical, 11)
                .background(Color(hex: vm.currentUserColor).opacity(0.12))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color(hex: vm.currentUserColor).opacity(0.3), lineWidth: 1))
            }
            .buttonStyle(ScaleButtonStyle())
            Spacer()
        }
    }
}
