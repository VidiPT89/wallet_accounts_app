import SwiftUI

struct ExpenseRowView: View {
    let expense: Expense
    let vm: ExpenseViewModel

    private var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "pt_PT")
        return formatter.string(from: expense.date)
    }

    var body: some View {
        HStack(spacing: 14) {
            // Ícone da categoria
            ZStack(alignment: .bottomTrailing) {
                Image(systemName: expense.categoryEnum.icon)
                    .font(.system(size: 18))
                    .foregroundStyle(expense.isPersonal ? .white.opacity(0.4) : expense.categoryEnum.color)
                    .frame(width: 44, height: 44)
                    .background(expense.isPersonal ? Color.white.opacity(0.06) : expense.categoryEnum.color.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                if expense.isPersonal {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 9))
                        .foregroundStyle(.white.opacity(0.5))
                        .padding(3)
                        .background(Color(hex: "0F0F1A"))
                        .clipShape(Circle())
                        .offset(x: 4, y: 4)
                }
            }

            // Título e categoria
            VStack(alignment: .leading, spacing: 3) {
                Text(expense.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                HStack(spacing: 4) {
                    Text(expense.categoryEnum.rawValue)
                        .font(.caption)
                        .foregroundStyle(expense.categoryEnum.color.opacity(0.8))
                    if !expense.note.isEmpty {
                        Text("· \(expense.note)")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.35))
                            .lineLimit(1)
                    }
                }
            }

            Spacer()

            // Valor e hora
            VStack(alignment: .trailing, spacing: 3) {
                Text(vm.formatCurrency(expense.amount))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                Text(timeString)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.35))
            }
        }
        .padding(.vertical, 6)
    }
}
