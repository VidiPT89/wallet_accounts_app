import Foundation

// MARK: - Gestor de Armazenamento Local (JSON)
struct LocalStorageManager {

    private static func fileURL(for name: String) -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("\(name).json")
    }

    private static func load<T: Decodable>(_ type: T.Type, from name: String) throws -> T {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(type, from: Data(contentsOf: fileURL(for: name)))
    }

    private static func save<T: Encodable>(_ value: T, to name: String) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        try encoder.encode(value).write(to: fileURL(for: name), options: .atomic)
    }

    // MARK: Despesas
    static func fetchExpenses() async throws -> [Expense] {
        (try? load([Expense].self, from: "expenses")) ?? []
    }

    static func insertExpense(_ expense: Expense) async throws {
        var list = (try? load([Expense].self, from: "expenses")) ?? []
        list.insert(expense, at: 0)
        try save(list, to: "expenses")
    }

    static func updateExpense(_ expense: Expense) async throws {
        var list = (try? load([Expense].self, from: "expenses")) ?? []
        if let idx = list.firstIndex(where: { $0.id == expense.id }) { list[idx] = expense }
        try save(list, to: "expenses")
    }

    static func deleteExpense(id: UUID) async throws {
        var list = (try? load([Expense].self, from: "expenses")) ?? []
        list.removeAll { $0.id == id }
        try save(list, to: "expenses")
    }

    // MARK: Fechos de Contas
    static func fetchSettlements() async throws -> [Settlement] {
        (try? load([Settlement].self, from: "settlements")) ?? []
    }

    static func insertSettlement(_ settlement: Settlement) async throws {
        var list = (try? load([Settlement].self, from: "settlements")) ?? []
        list.insert(settlement, at: 0)
        try save(list, to: "settlements")
    }

    static func deleteSettlement(id: UUID) async throws {
        var list = (try? load([Settlement].self, from: "settlements")) ?? []
        list.removeAll { $0.id == id }
        try save(list, to: "settlements")
    }

    // MARK: Orçamentos
    static func fetchBudgets() async throws -> [Budget] {
        (try? load([Budget].self, from: "budgets")) ?? []
    }

    static func insertBudget(_ budget: Budget) async throws {
        var list = (try? load([Budget].self, from: "budgets")) ?? []
        list.append(budget)
        try save(list, to: "budgets")
    }

    static func updateBudget(_ budget: Budget) async throws {
        var list = (try? load([Budget].self, from: "budgets")) ?? []
        if let idx = list.firstIndex(where: { $0.id == budget.id }) { list[idx] = budget }
        try save(list, to: "budgets")
    }

    static func deleteBudget(id: UUID) async throws {
        var list = (try? load([Budget].self, from: "budgets")) ?? []
        list.removeAll { $0.id == id }
        try save(list, to: "budgets")
    }
}

// Alias para manter compatibilidade com o restante do código
typealias SupabaseManager = LocalStorageManager
