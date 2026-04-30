import SwiftUI

struct AddExpenseView: View {
    @Bindable var vm: ExpenseViewModel
    var expenseToEdit: Expense? = nil

    @Environment(\.dismiss) private var dismiss

    @State private var title            = ""
    @State private var amountText       = ""
    @State private var selectedCategory: ExpenseCategory = .food
    @State private var date             = Date()
    @State private var note             = ""
    @State private var isPersonal       = false

    private var isEditing: Bool { expenseToEdit != nil }
    private var isValid:   Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        Double(amountText.replacingOccurrences(of: ",", with: ".")) != nil
    }
    private var accentColor: Color { Color(hex: isPersonal ? "9CA3AF" : vm.currentUserColor) }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0F0F1A").ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        tipoToggle
                        amountInput
                        detailsCard
                        categoryPicker
                        datePicker
                        saveButton
                    }
                    .padding()
                }
            }
            .navigationTitle(isEditing ? "Editar Gasto" : "Novo Gasto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { dismiss() }
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
            .onAppear { populateIfEditing() }
        }
    }

    // MARK: - Toggle Partilhado / Pessoal
    private var tipoToggle: some View {
        HStack(spacing: 0) {
            tipoButton(label: "Partilhado", icon: "person.2.fill", selected: !isPersonal) {
                withAnimation(.spring(duration: 0.25)) { isPersonal = false }
            }
            tipoButton(label: "Pessoal", icon: "lock.fill", selected: isPersonal) {
                withAnimation(.spring(duration: 0.25)) { isPersonal = true }
            }
        }
        .padding(4)
        .background(Color(hex: "1A1A2E"))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func tipoButton(label: String, icon: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.caption)
                Text(label).font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(selected ? .black : .white.opacity(0.5))
            .frame(maxWidth: .infinity).padding(.vertical, 10)
            .background(selected ? accentColor : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    // MARK: - Campo do Valor
    private var amountInput: some View {
        VStack(spacing: 6) {
            Text("Valor").font(.caption).foregroundStyle(.white.opacity(0.5))

            // HStack compacto — o TextField tem largura máxima para não expandir
            // para a borda esquerda, ficando centrado com o símbolo €
            HStack {
                Spacer()
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    TextField("0,00", text: $amountText)
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.decimalPad)
                        .fixedSize(horizontal: true, vertical: false)
                        .frame(minWidth: 80)
                    Text("€")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(accentColor)
                }
                Spacer()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(Color(hex: "1A1A2E"))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(accentColor.opacity(0.3), lineWidth: 1))
    }

    // MARK: - Detalhes
    private var detailsCard: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "pencil").foregroundStyle(accentColor).frame(width: 28)
                TextField("Descrição", text: $title).foregroundStyle(.white)
            }
            .padding()
            Divider().background(.white.opacity(0.1))
            HStack {
                Image(systemName: "doc.text").foregroundStyle(accentColor).frame(width: 28)
                TextField("Nota (opcional)", text: $note).foregroundStyle(.white)
            }
            .padding()
        }
        .background(Color(hex: "1A1A2E")).clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Categoria
    private var categoryPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Categoria").font(.caption.weight(.semibold)).foregroundStyle(.white.opacity(0.5)).padding(.horizontal, 4)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                ForEach(ExpenseCategory.allCases, id: \.self) { cat in
                    Button {
                        withAnimation(.spring(duration: 0.2)) { selectedCategory = cat }
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: cat.icon).font(.title3)
                                .foregroundStyle(selectedCategory == cat ? .black : cat.color)
                                .frame(width: 44, height: 44)
                                .background(selectedCategory == cat ? cat.color : cat.color.opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            Text(cat.rawValue).font(.system(size: 9, weight: .medium))
                                .foregroundStyle(selectedCategory == cat ? .white : .white.opacity(0.5))
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                    }
                }
            }
        }
        .padding().background(Color(hex: "1A1A2E")).clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Data
    private var datePicker: some View {
        HStack {
            Image(systemName: "calendar").foregroundStyle(accentColor)
            DatePicker("Data", selection: $date, displayedComponents: [.date])
                .colorScheme(.dark).foregroundStyle(.white)
        }
        .padding().background(Color(hex: "1A1A2E")).clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Botão Guardar
    private var saveButton: some View {
        PrimaryButton(
            title: isEditing ? "Guardar Alterações" : "Adicionar Gasto",
            color: accentColor,
            disabled: !isValid,
            icon: isEditing ? "checkmark" : "plus"
        ) { save() }
    }

    // MARK: - Lógica
    private func populateIfEditing() {
        guard let e = expenseToEdit else { return }
        title            = e.title
        amountText       = String(format: "%.2f", e.amount).replacingOccurrences(of: ".", with: ",")
        selectedCategory = e.categoryEnum
        date             = e.date
        note             = e.note
        isPersonal       = e.isPersonal
    }

    private func save() {
        let amount = Double(amountText.replacingOccurrences(of: ",", with: ".")) ?? 0
        if let e = expenseToEdit {
            // Atualizar despesa existente
            let updated = Expense(title: title, amount: amount, category: selectedCategory,
                                  date: date, note: note,
                                  userName: e.userName, isPersonal: isPersonal)
            // Preserve the original id
            var final = updated
            final.id = e.id
            vm.updateExpense(final)
        } else {
            let expense = Expense(title: title, amount: amount, category: selectedCategory,
                                  date: date, note: note,
                                  userName: vm.currentUser, isPersonal: isPersonal)
            vm.addExpense(expense)
        }
        dismiss()
    }
}
