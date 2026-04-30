import SwiftUI

// MARK: - Categoria
enum ExpenseCategory: String, CaseIterable, Codable, Identifiable {
    var id: String { rawValue }
    case food = "Alimentação"
    case transport = "Carro"
    case housing = "Habitação"
    case health = "Saúde"
    case entertainment = "Lazer"
    case shopping = "Compras"
    case education = "Educação"
    case other = "Outros"

    var icon: String {
        switch self {
        case .food:          return "fork.knife"
        case .transport:     return "car.fill"
        case .housing:       return "house.fill"
        case .health:        return "heart.fill"
        case .entertainment: return "gamecontroller.fill"
        case .shopping:      return "bag.fill"
        case .education:     return "book.fill"
        case .other:         return "ellipsis.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .food:          return Color(hex: "FF6B6B")
        case .transport:     return Color(hex: "4ECDC4")
        case .housing:       return Color(hex: "FFE66D")
        case .health:        return Color(hex: "FF8B94")
        case .entertainment: return Color(hex: "A8E6CF")
        case .shopping:      return Color(hex: "DDA0DD")
        case .education:     return Color(hex: "87CEEB")
        case .other:         return Color(hex: "B0B0B0")
        }
    }
}

// MARK: - Modelo de Despesa (Supabase / Codable)
struct Expense: Codable, Identifiable {
    var id: UUID
    var title: String
    var amount: Double
    var category: String
    var date: Date
    var note: String
    var userName: String
    var isPersonal: Bool

    enum CodingKeys: String, CodingKey {
        case id, title, amount, category, date, note
        case userName  = "user_name"
        case isPersonal = "is_personal"
    }

    init(title: String, amount: Double, category: ExpenseCategory,
         date: Date = .now, note: String = "",
         userName: String = "", isPersonal: Bool = false) {
        self.id         = UUID()
        self.title      = title
        self.amount     = amount
        self.category   = category.rawValue
        self.date       = date
        self.note       = note
        self.userName   = userName
        self.isPersonal = isPersonal
    }

    var categoryEnum: ExpenseCategory {
        ExpenseCategory(rawValue: category) ?? .other
    }
}

// MARK: - Modelo de Orçamento (Supabase / Codable)
struct Budget: Codable, Identifiable {
    var id: UUID
    var month: Int
    var year: Int
    var limit: Double
    var userName: String

    enum CodingKeys: String, CodingKey {
        case id, month, year
        case limit    = "limit_amount"
        case userName = "user_name"
    }

    init(month: Int, year: Int, limit: Double, userName: String = "") {
        self.id       = UUID()
        self.month    = month
        self.year     = year
        self.limit    = limit
        self.userName = userName
    }
}

// MARK: - Modelo de Fecho de Contas (Supabase / Codable)
struct Settlement: Codable, Identifiable {
    var id:          UUID
    var date:        Date
    var amountUser1: Double   // total gasto pelo user1 nesta sessão
    var amountUser2: Double   // total gasto pelo user2 nesta sessão

    enum CodingKeys: String, CodingKey {
        case id, date
        case amountUser1 = "amount_user1"
        case amountUser2 = "amount_user2"
    }

    init(date: Date = .now, amountUser1: Double, amountUser2: Double) {
        self.id          = UUID()
        self.date        = date
        self.amountUser1 = amountUser1
        self.amountUser2 = amountUser2
    }

    // Derivados
    var totalConjunto: Double { amountUser1 + amountUser2 }
    var balance:       Double { abs(amountUser1 - amountUser2) / 2 }
    var isEquilibrado: Bool   { balance < 0.01 }

    /// Quem recebe dinheiro ("user1", "user2", ou nil se equilibrado)
    var creditorKey: String? {
        if isEquilibrado { return nil }
        return amountUser1 > amountUser2 ? "user1" : "user2"
    }
    var devedorKey: String? {
        creditorKey.map { $0 == "user1" ? "user2" : "user1" }
    }
}

// MARK: - Extensão de Cor
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8)  & 0xFF) / 255
        let b = Double(int         & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
