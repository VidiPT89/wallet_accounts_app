import SwiftUI
import CryptoKit

// MARK: - Filtro de Período
enum PeriodFilter: String, CaseIterable {
    case day   = "Dia"
    case week  = "Semana"
    case month = "Mês"
    case year  = "Ano"
}

// MARK: - ExpenseViewModel
@Observable
class ExpenseViewModel {

    // MARK: - Estado da UI
    var selectedPeriod:   PeriodFilter        = .month
    var referenceDate:    Date                = Date()   // período selecionado manualmente
    var selectedCategory: ExpenseCategory?    = nil
    var showingAddExpense = false
    var expenseToEdit: Expense? = nil
    var alertMessage = ""
    var showAlert    = false
    var isAuthenticated = false
    var isLoading = false

    // MARK: - Dados (Supabase)
    var expenses:    [Expense]    = []
    var budgets:     [Budget]     = []
    var settlements: [Settlement] = []

    // MARK: - Utilizadores (UserDefaults)
    var currentUser: String {
        didSet { UserDefaults.standard.set(currentUser, forKey: "currentUser") }
    }
    var user1Name: String {
        didSet { UserDefaults.standard.set(user1Name, forKey: "user1Name") }
    }
    var user2Name: String {
        didSet { UserDefaults.standard.set(user2Name, forKey: "user2Name") }
    }

    init() {
        self.currentUser = UserDefaults.standard.string(forKey: "currentUser") ?? ""
        self.user1Name   = UserDefaults.standard.string(forKey: "user1Name")   ?? "Utilizador 1"
        self.user2Name   = UserDefaults.standard.string(forKey: "user2Name")   ?? "Utilizador 2"
    }

    // MARK: - Propriedades do utilizador atual
    var currentUserName: String  { currentUser == "user1" ? user1Name : user2Name }
    var currentUserColor: String { currentUser == "user1" ? "D97706" : "34D399"   }
    var currentUserPhoto: String { currentUser == "user1" ? "person.circle.fill" : "person.circle" }

    func userName(for key: String)  -> String { key == "user1" ? user1Name  : user2Name  }
    func userColor(for key: String) -> String { key == "user1" ? "D97706"   : "34D399"   }
    func userPhoto(for key: String) -> String { key == "user1" ? "person.circle.fill" : "person.circle" }

    // MARK: - Carregar dados do Supabase
    func loadData() {
        Task { @MainActor in
            isLoading = true
            do {
                async let exp = SupabaseManager.fetchExpenses()
                async let bud = SupabaseManager.fetchBudgets()
                async let set = SupabaseManager.fetchSettlements()
                expenses    = try await exp
                budgets     = try await bud
                settlements = try await set
            } catch {
                print("Erro ao carregar dados: \(error)")
            }
            isLoading = false
        }
    }

    // MARK: - CRUD Despesas
    func addExpense(_ expense: Expense) {
        // Optimistic update — UI atualiza imediatamente, sem esperar pelo Supabase
        expenses.insert(expense, at: 0)
        checkBudgetAlert()
        Task { @MainActor in
            do {
                try await SupabaseManager.insertExpense(expense)
            } catch {
                // Reverter se Supabase falhar
                expenses.removeAll { $0.id == expense.id }
                print("Erro ao adicionar despesa: \(error)")
            }
        }
    }

    func updateExpense(_ expense: Expense) {
        // Optimistic update — aplica a edição localmente antes de enviar
        if let idx = expenses.firstIndex(where: { $0.id == expense.id }) {
            let previous = expenses[idx]
            expenses[idx] = expense
            Task { @MainActor in
                do {
                    try await SupabaseManager.updateExpense(expense)
                } catch {
                    // Reverter se Supabase falhar
                    if let idx = expenses.firstIndex(where: { $0.id == expense.id }) {
                        expenses[idx] = previous
                    }
                    print("Erro ao atualizar despesa: \(error)")
                }
            }
        }
    }

    func deleteExpense(id: UUID) {
        // Optimistic update — remove localmente antes de confirmar no Supabase
        let backup = expenses
        expenses.removeAll { $0.id == id }
        Task { @MainActor in
            do {
                try await SupabaseManager.deleteExpense(id: id)
            } catch {
                // Reverter se Supabase falhar
                expenses = backup
                print("Erro ao apagar despesa: \(error)")
            }
        }
    }

    // MARK: - CRUD Orçamento
    var currentBudget: Budget? {
        let cal   = Calendar.current
        let now   = Date()
        let month = cal.component(.month, from: now)
        let year  = cal.component(.year,  from: now)
        return budgets.first { $0.month == month && $0.year == year && $0.userName == currentUser }
    }

    func saveBudget(limit: Double) {
        let cal   = Calendar.current
        let month = cal.component(.month, from: Date())
        let year  = cal.component(.year,  from: Date())

        Task { @MainActor in
            do {
                if var existing = currentBudget {
                    existing.limit = limit
                    try await SupabaseManager.updateBudget(existing)
                    if let idx = budgets.firstIndex(where: { $0.id == existing.id }) {
                        budgets[idx] = existing
                    }
                } else {
                    let budget = Budget(month: month, year: year, limit: limit, userName: currentUser)
                    try await SupabaseManager.insertBudget(budget)
                    budgets.append(budget)
                }
            } catch {
                print("Erro ao guardar orçamento: \(error)")
            }
        }
    }

    func deleteBudget() {
        guard let budget = currentBudget else { return }
        Task { @MainActor in
            do {
                try await SupabaseManager.deleteBudget(id: budget.id)
                budgets.removeAll { $0.id == budget.id }
            } catch {
                print("Erro ao apagar orçamento: \(error)")
            }
        }
    }

    // MARK: - Fecho de Contas

    /// Data do último fecho (ou distantPast se nunca houve)
    var lastSettlementDate: Date {
        settlements.max(by: { $0.date < $1.date })?.date ?? .distantPast
    }

    /// Último fecho registado
    var lastSettlement: Settlement? {
        settlements.max(by: { $0.date < $1.date })
    }

    /// Despesas partilhadas de um utilizador desde o último fecho
    func sharedSinceSettlement(for userKey: String) -> [Expense] {
        expenses.filter {
            $0.userName == userKey &&
            !$0.isPersonal &&
            $0.date > lastSettlementDate
        }.sorted { $0.date > $1.date }
    }

    /// Todas as despesas partilhadas desde o último fecho (ambos os utilizadores)
    func allSharedSinceSettlement() -> [Expense] {
        expenses.filter {
            !$0.isPersonal &&
            $0.date > lastSettlementDate
        }.sorted { $0.date > $1.date }
    }

    /// Fecha as contas: guarda o settlement e atualiza a lista local
    func settleAccounts(amount1: Double, amount2: Double) {
        let settlement = Settlement(amountUser1: amount1, amountUser2: amount2)
        Task { @MainActor in
            do {
                try await SupabaseManager.insertSettlement(settlement)
                settlements.insert(settlement, at: 0)
            } catch {
                print("Erro ao fechar contas: \(error)")
            }
        }
    }

    // MARK: - Filtros (operam diretamente em vm.expenses)
    func filteredExpenses() -> [Expense] {
        expenses.filter { e in
            isInPeriod(e.date)
            && (selectedCategory == nil || e.categoryEnum == selectedCategory)
            && e.userName == currentUser
        }.sorted { $0.date > $1.date }
    }

    func userExpenses() -> [Expense] {
        expenses.filter { $0.userName == currentUser }
    }

    func personalExpenses() -> [Expense] {
        expenses.filter { $0.userName == currentUser && $0.isPersonal && isInPeriod($0.date) }
            .sorted { $0.date > $1.date }
    }

    func allExpensesOfUser(_ userKey: String) -> [Expense] {
        expenses.filter { $0.userName == userKey && !$0.isPersonal && isInPeriod($0.date) }
    }

    // MARK: - Período (usa referenceDate em vez de Date())
    func isInPeriod(_ date: Date) -> Bool {
        let cal = Calendar.current
        switch selectedPeriod {
        case .day:   return cal.isDate(date, inSameDayAs: referenceDate)
        case .week:  return cal.isDate(date, equalTo: referenceDate, toGranularity: .weekOfYear)
        case .month: return cal.isDate(date, equalTo: referenceDate, toGranularity: .month)
        case .year:  return cal.isDate(date, equalTo: referenceDate, toGranularity: .year)
        }
    }

    func isInCurrentMonth(_ date: Date) -> Bool {
        Calendar.current.isDate(date, equalTo: Date(), toGranularity: .month)
    }

    // MARK: - Navegação de Período

    /// Label legível do período atualmente selecionado
    var currentPeriodLabel: String {
        let cal = Calendar.current
        let f   = DateFormatter()
        f.locale = Locale(identifier: "pt_PT")
        switch selectedPeriod {
        case .day:
            if cal.isDateInToday(referenceDate)     { return "Hoje" }
            if cal.isDateInYesterday(referenceDate) { return "Ontem" }
            f.dateFormat = "d MMM yyyy"
            return f.string(from: referenceDate).capitalized

        case .week:
            guard let interval = cal.dateInterval(of: .weekOfYear, for: referenceDate) else { return "" }
            let start = interval.start
            let end   = cal.date(byAdding: .day, value: 6, to: start) ?? interval.end
            f.dateFormat = "d MMM"
            let s = f.string(from: start)
            f.dateFormat = "d MMM yyyy"
            let e = f.string(from: end)
            return "\(s) – \(e)"

        case .month:
            f.dateFormat = "MMMM yyyy"
            return f.string(from: referenceDate).capitalized

        case .year:
            f.dateFormat = "yyyy"
            return f.string(from: referenceDate)
        }
    }

    /// True se referenceDate está no período atual (bloqueia "seguinte")
    var isCurrentPeriod: Bool {
        let cal = Calendar.current
        let now = Date()
        switch selectedPeriod {
        case .day:   return cal.isDateInToday(referenceDate)
        case .week:  return cal.isDate(referenceDate, equalTo: now, toGranularity: .weekOfYear)
        case .month: return cal.isDate(referenceDate, equalTo: now, toGranularity: .month)
        case .year:  return cal.isDate(referenceDate, equalTo: now, toGranularity: .year)
        }
    }

    func goToPreviousPeriod() {
        let component = calendarComponent(for: selectedPeriod)
        referenceDate = Calendar.current.date(byAdding: component, value: -1, to: referenceDate) ?? referenceDate
    }

    func goToNextPeriod() {
        guard !isCurrentPeriod else { return }
        let component = calendarComponent(for: selectedPeriod)
        referenceDate = Calendar.current.date(byAdding: component, value: 1, to: referenceDate) ?? referenceDate
    }

    private func calendarComponent(for period: PeriodFilter) -> Calendar.Component {
        switch period {
        case .day:   return .day
        case .week:  return .weekOfYear
        case .month: return .month
        case .year:  return .year
        }
    }

    // MARK: - Estatísticas
    func total(from list: [Expense]) -> Double {
        list.reduce(0) { $0 + $1.amount }
    }

    func totalByCategory(from list: [Expense]) -> [(category: ExpenseCategory, total: Double)] {
        var dict: [ExpenseCategory: Double] = [:]
        for e in list { dict[e.categoryEnum, default: 0] += e.amount }
        return dict.map { (category: $0.key, total: $0.value) }.sorted { $0.total > $1.total }
    }

    func dailyAverage(from list: [Expense]) -> Double {
        let cal  = Calendar.current
        let now  = Date()
        let year = cal.component(.year,  from: now)
        let mon  = cal.component(.month, from: now)
        let day  = cal.component(.day,   from: now)
        let monthly = list.filter {
            cal.component(.year,  from: $0.date) == year &&
            cal.component(.month, from: $0.date) == mon
        }
        return day > 0 ? total(from: monthly) / Double(day) : 0
    }

    // MARK: - Orçamento (progresso)
    var budgetProgress: Double {
        guard let budget = currentBudget, budget.limit > 0 else { return 0 }
        let spent = total(from: expenses.filter { isInCurrentMonth($0.date) && $0.userName == currentUser })
        return min(spent / budget.limit, 1.0)
    }

    func checkBudgetAlert() {
        guard let budget = currentBudget, budget.limit > 0 else { return }
        let spent    = total(from: expenses.filter { isInCurrentMonth($0.date) && $0.userName == currentUser })
        let progress = spent / budget.limit
        if progress >= 1.0 {
            alertMessage = "Ultrapassaste o orçamento mensal! Gastaste \(formatCurrency(spent)) de \(formatCurrency(budget.limit))."
            showAlert = true
        } else if progress >= 0.8 {
            alertMessage = "Atenção! Já usaste \(Int(progress * 100))% do orçamento mensal."
            showAlert = true
        }
    }

    // MARK: - Formatação
    func formatCurrency(_ value: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle   = .currency
        f.currencyCode  = "EUR"
        f.locale        = Locale(identifier: "pt_PT")
        return f.string(from: NSNumber(value: value)) ?? "€0,00"
    }

    // MARK: - Gestão de PIN (SHA-256)
    func hasPassword(for userKey: String) -> Bool {
        UserDefaults.standard.string(forKey: "\(userKey)PinHash") != nil
    }

    func setPassword(_ pin: String, for userKey: String) {
        UserDefaults.standard.set(sha256(pin), forKey: "\(userKey)PinHash")
    }

    func removePassword(for userKey: String) {
        UserDefaults.standard.removeObject(forKey: "\(userKey)PinHash")
    }

    func verifyPassword(_ pin: String, for userKey: String) -> Bool {
        guard let stored = UserDefaults.standard.string(forKey: "\(userKey)PinHash") else { return true }
        return sha256(pin) == stored
    }

    private func sha256(_ input: String) -> String {
        SHA256.hash(data: Data(input.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}
