import SwiftUI

// MARK: - Vista Principal
struct PartilhadoView: View {
    @Bindable var vm: ExpenseViewModel

    @State private var showingAddExpense    = false
    @State private var editingExpense:       Expense?    = nil
    @State private var showingSettleConfirm = false
    @State private var historyExpanded      = false

    // Despesas desde o último fecho (não filtradas por período — a janela É o fecho)
    private var despesasDavid: [Expense] { vm.sharedSinceSettlement(for: "user1") }
    private var despesasAna:   [Expense] { vm.sharedSinceSettlement(for: "user2") }
    private var todasDespesas: [Expense] { vm.allSharedSinceSettlement() }

    private var totalDavid:   Double { vm.total(from: despesasDavid) }
    private var totalAna:     Double { vm.total(from: despesasAna)   }
    private var totalJuntos:  Double { totalDavid + totalAna         }
    private var metade:       Double { totalJuntos / 2               }
    private var desequilíbrio: Double { abs(totalDavid - totalAna) / 2 }

    private var creditorKey: String? {
        guard desequilíbrio >= 0.01 else { return nil }
        return totalDavid > totalAna ? "user1" : "user2"
    }
    private var devedorKey: String? {
        creditorKey.map { $0 == "user1" ? "user2" : "user1" }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0F0F1A").ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        cartaoContas
                        cartaoesIndividuais
                        if creditorKey != nil { cartaoEquilibrio }
                        if totalJuntos > 0    { botaoFecharContas }
                        listaDespesas
                        if !vm.settlements.isEmpty { historicoFechos }
                    }
                    .padding()
                }
            }
            .navigationTitle("Juntos")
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
            .sheet(isPresented: $showingAddExpense) { AddExpenseView(vm: vm) }
            .sheet(item: $editingExpense)            { AddExpenseView(vm: vm, expenseToEdit: $0) }
            .sheet(isPresented: $showingSettleConfirm) {
                SettleConfirmSheet(
                    vm: vm,
                    totalUser1: totalDavid,
                    totalUser2: totalAna
                ) {
                    vm.settleAccounts(amount1: totalDavid, amount2: totalAna)
                    showingSettleConfirm = false
                }
            }
            .refreshable { vm.loadData() }
        }
    }

    // MARK: - Cartão principal de contas abertas
    private var cartaoContas: some View {
        VStack(spacing: 16) {
            // Badge da janela temporal
            HStack(spacing: 6) {
                Image(systemName: "clock.arrow.circlepath").font(.caption)
                Text(periodoLabel).font(.caption.weight(.semibold))
            }
            .foregroundStyle(.white.opacity(0.5))
            .padding(.horizontal, 12).padding(.vertical, 5)
            .background(Color.white.opacity(0.06))
            .clipShape(Capsule())

            Text("Contas em Aberto")
                .font(.subheadline).foregroundStyle(.white.opacity(0.6))

            Text(vm.formatCurrency(totalJuntos))
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("\(todasDespesas.count) transaç\(todasDespesas.count == 1 ? "ão" : "ões")")
                .font(.caption).foregroundStyle(.white.opacity(0.4))

            if totalJuntos > 0 {
                Divider().background(.white.opacity(0.1))
                VStack(spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: "divide").font(.caption).foregroundStyle(.white.opacity(0.4))
                        Text("Cada um paga").font(.caption).foregroundStyle(.white.opacity(0.5))
                    }
                    Text(vm.formatCurrency(metade))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28).padding(.horizontal)
        .background(LinearGradient(
            colors: [Color(hex: "1A1A2E"), Color(hex: "16213E")],
            startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(
            LinearGradient(
                colors: [Color(hex: "D97706").opacity(0.4), Color(hex: "34D399").opacity(0.4)],
                startPoint: .leading, endPoint: .trailing),
            lineWidth: 1))
    }

    private var periodoLabel: String {
        guard let last = vm.lastSettlement else { return "Desde o início" }
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy"
        f.locale = Locale(identifier: "pt_PT")
        return "Desde \(f.string(from: last.date))"
    }

    // MARK: - Cartões individuais
    private var cartaoesIndividuais: some View {
        HStack(spacing: 12) {
            cartaoIndividual(nome: vm.user1Name, total: totalDavid,
                             count: despesasDavid.count, cor: "D97706", foto: "UserDavid")
            cartaoIndividual(nome: vm.user2Name, total: totalAna,
                             count: despesasAna.count, cor: "34D399", foto: "UserAna")
        }
    }

    private func cartaoIndividual(nome: String, total: Double,
                                   count: Int, cor: String, foto: String) -> some View {
        let pct = totalJuntos > 0 ? total / totalJuntos : 0.5
        return VStack(spacing: 14) {
            Image(foto).resizable().scaledToFill()
                .frame(width: 56, height: 56).clipShape(Circle())
                .overlay(Circle().stroke(Color(hex: cor), lineWidth: 2))
            VStack(spacing: 4) {
                Text(nome).font(.caption.weight(.semibold)).foregroundStyle(.white.opacity(0.7))
                Text(vm.formatCurrency(total)).font(.title3.weight(.bold)).foregroundStyle(.white)
                Text("\(count) transaç\(count == 1 ? "ão" : "ões")")
                    .font(.caption2).foregroundStyle(.white.opacity(0.4))
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(0.08)).frame(height: 6)
                    RoundedRectangle(cornerRadius: 4).fill(Color(hex: cor))
                        .frame(width: geo.size.width * pct, height: 6)
                }
            }
            .frame(height: 6)
            Text("\(Int(pct * 100))%")
                .font(.caption2.weight(.semibold)).foregroundStyle(Color(hex: cor))
        }
        .frame(maxWidth: .infinity).padding(16)
        .background(Color(hex: "1A1A2E")).clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: cor).opacity(0.25), lineWidth: 1))
    }

    // MARK: - Cartão de equilíbrio
    private var cartaoEquilibrio: some View {
        let cKey = creditorKey ?? "user1"
        let dKey = devedorKey  ?? "user2"
        return VStack(spacing: 16) {
            Text("Para equilibrar")
                .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 16) {
                VStack(spacing: 6) {
                    Image(vm.userPhoto(for: dKey)).resizable().scaledToFill()
                        .frame(width: 44, height: 44).clipShape(Circle())
                        .overlay(Circle().stroke(Color(hex: vm.userColor(for: dKey)), lineWidth: 2))
                    Text(vm.userName(for: dKey)).font(.caption).foregroundStyle(.white.opacity(0.6))
                }
                VStack(spacing: 4) {
                    Text("deve pagar").font(.caption).foregroundStyle(.white.opacity(0.4))
                    Text(vm.formatCurrency(desequilíbrio))
                        .font(.title2.weight(.bold)).foregroundStyle(.white)
                    Text("a").font(.caption).foregroundStyle(.white.opacity(0.4))
                }
                VStack(spacing: 6) {
                    Image(vm.userPhoto(for: cKey)).resizable().scaledToFill()
                        .frame(width: 44, height: 44).clipShape(Circle())
                        .overlay(Circle().stroke(Color(hex: vm.userColor(for: cKey)), lineWidth: 2))
                    Text(vm.userName(for: cKey)).font(.caption).foregroundStyle(.white.opacity(0.6))
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .background(Color(hex: "1A1A2E")).clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "FFE66D").opacity(0.3), lineWidth: 1))
    }

    // MARK: - Botão Fechar Contas
    private var botaoFecharContas: some View {
        Button { showingSettleConfirm = true } label: {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(.white)
                    .shadow(color: Color(hex: "22C55E").opacity(0.6), radius: 8)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Fechar Contas")
                        .font(.headline).foregroundStyle(.white)
                    Text("Marcar como liquidado · volta a zero")
                        .font(.caption).foregroundStyle(.white.opacity(0.7))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white.opacity(0.5))
            }
            .padding()
            .background(LinearGradient(
                colors: [Color(hex: "22C55E"), Color(hex: "16A34A")],
                startPoint: .topLeading, endPoint: .bottomTrailing))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: Color(hex: "22C55E").opacity(0.35), radius: 12, x: 0, y: 6)
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Lista de despesas em aberto
    private var listaDespesas: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Despesas em Aberto").font(.headline).foregroundStyle(.white)
                Spacer()
                Text("\(todasDespesas.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.4))
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(Color.white.opacity(0.08)).clipShape(Capsule())
            }

            if todasDespesas.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: vm.settlements.isEmpty ? "tray.fill" : "checkmark.circle.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(vm.settlements.isEmpty
                            ? .white.opacity(0.15)
                            : Color(hex: "22C55E").opacity(0.5))

                    Text(vm.settlements.isEmpty
                         ? "Sem despesas ainda"
                         : "Contas em dia! Sem despesas em aberto.")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.35))
                        .multilineTextAlignment(.center)

                    Button { showingAddExpense = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "plus").font(.subheadline.weight(.semibold))
                            Text("Adicionar Despesa").font(.subheadline.weight(.semibold))
                        }
                        .foregroundStyle(Color(hex: vm.currentUserColor))
                        .padding(.horizontal, 20).padding(.vertical, 11)
                        .background(Color(hex: vm.currentUserColor).opacity(0.12))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color(hex: vm.currentUserColor).opacity(0.3), lineWidth: 1))
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
                .frame(maxWidth: .infinity).padding(.vertical, 16)
            } else {
                ForEach(todasDespesas) { expense in
                    Button { editingExpense = expense } label: { expenseRow(expense) }
                        .buttonStyle(.plain)
                    if expense.id != todasDespesas.last?.id {
                        Divider().background(.white.opacity(0.06))
                    }
                }
            }
        }
        .padding()
        .background(Color(hex: "1A1A2E")).clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.06), lineWidth: 1))
    }

    // MARK: - Histórico de fechos (expansível)
    private var historicoFechos: some View {
        let sorted = vm.settlements.sorted { $0.date > $1.date }
        return VStack(spacing: 0) {
            // Cabeçalho expansível
            Button {
                withAnimation(.spring(duration: 0.3)) { historyExpanded.toggle() }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 15)).foregroundStyle(.white.opacity(0.5))
                    Text("Histórico de Fechos")
                        .font(.headline).foregroundStyle(.white)
                    Spacer()
                    Text("\(sorted.count)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.4))
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Color.white.opacity(0.08)).clipShape(Capsule())
                    Image(systemName: historyExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption.weight(.bold)).foregroundStyle(.white.opacity(0.35))
                }
                .padding()
            }
            .buttonStyle(.plain)

            if historyExpanded {
                Divider().background(.white.opacity(0.08))
                ForEach(sorted) { s in
                    settlementRow(s)
                    if s.id != sorted.last?.id {
                        Divider().background(.white.opacity(0.06)).padding(.horizontal)
                    }
                }
            }
        }
        .background(Color(hex: "1A1A2E")).clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.06), lineWidth: 1))
    }

    private func settlementRow(_ s: Settlement) -> some View {
        HStack(spacing: 14) {
            // Ícone
            Image(systemName: s.isEquilibrado ? "checkmark.circle.fill" : "arrow.left.arrow.right.circle.fill")
                .font(.title3)
                .foregroundStyle(s.isEquilibrado ? Color(hex: "22C55E") : Color(hex: "FFE66D"))

            VStack(alignment: .leading, spacing: 3) {
                Text(longDate(s.date))
                    .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                Group {
                    if s.isEquilibrado {
                        Text("Contas equilibradas")
                    } else if let d = s.devedorKey, let c = s.creditorKey {
                        Text("\(vm.userName(for: d)) pagou \(vm.formatCurrency(s.balance)) a \(vm.userName(for: c))")
                    }
                }
                .font(.caption).foregroundStyle(.white.opacity(0.45))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(vm.formatCurrency(s.totalConjunto))
                    .font(.subheadline.weight(.bold)).foregroundStyle(.white.opacity(0.6))
                Text("total")
                    .font(.caption2).foregroundStyle(.white.opacity(0.3))
            }
        }
        .padding()
    }

    // MARK: - Linha de despesa
    private func expenseRow(_ e: Expense) -> some View {
        HStack(spacing: 14) {
            Image(systemName: e.categoryEnum.icon)
                .font(.system(size: 16))
                .foregroundStyle(e.categoryEnum.color)
                .frame(width: 40, height: 40)
                .background(e.categoryEnum.color.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 3) {
                Text(e.title)
                    .font(.subheadline.weight(.semibold)).foregroundStyle(.white).lineLimit(1)
                HStack(spacing: 4) {
                    Circle().fill(Color(hex: vm.userColor(for: e.userName))).frame(width: 6, height: 6)
                    Text(vm.userName(for: e.userName)).font(.caption).foregroundStyle(.white.opacity(0.45))
                    if !e.note.isEmpty {
                        Text("· \(e.note)").font(.caption).foregroundStyle(.white.opacity(0.3)).lineLimit(1)
                    }
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(vm.formatCurrency(e.amount))
                    .font(.subheadline.weight(.bold)).foregroundStyle(.white)
                Text(shortDate(e.date)).font(.caption2).foregroundStyle(.white.opacity(0.35))
            }
            Image(systemName: "pencil").font(.caption).foregroundStyle(.white.opacity(0.2))
        }
        .padding(.vertical, 6).contentShape(Rectangle())
    }

    // MARK: - Formatação de datas
    private func shortDate(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "d MMM"; f.locale = Locale(identifier: "pt_PT")
        return f.string(from: d)
    }
    private func longDate(_ d: Date) -> String {
        let f = DateFormatter(); f.dateStyle = .medium; f.locale = Locale(identifier: "pt_PT")
        return f.string(from: d)
    }
}

// MARK: - Sheet de Confirmação do Fecho
struct SettleConfirmSheet: View {
    let vm:        ExpenseViewModel
    let totalUser1: Double
    let totalUser2: Double
    let onConfirm:  () -> Void

    @Environment(\.dismiss) private var dismiss

    private var totalJuntos: Double { totalUser1 + totalUser2 }
    private var balance:     Double { abs(totalUser1 - totalUser2) / 2 }
    private var isBalanced:  Bool   { balance < 0.01 }

    private var creditorKey: String? {
        if isBalanced { return nil }
        return totalUser1 > totalUser2 ? "user1" : "user2"
    }
    private var devedorKey: String? {
        creditorKey.map { $0 == "user1" ? "user2" : "user1" }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0F0F1A").ignoresSafeArea()

                VStack(spacing: 0) {
                    // Ícone
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(Color(hex: "22C55E"))
                        .shadow(color: Color(hex: "22C55E").opacity(0.4), radius: 20)
                        .padding(.top, 36)
                        .padding(.bottom, 20)

                    // Títulos
                    Text("Fechar Contas")
                        .font(.title2.weight(.bold)).foregroundStyle(.white)
                    Text("Confirma antes de finalizar")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.45))
                        .padding(.top, 4)
                        .padding(.bottom, 28)

                    // Resumo dos dois utilizadores
                    HStack(spacing: 0) {
                        userSummary(name: vm.user1Name, photo: "UserDavid",
                                    amount: totalUser1, color: "D97706")
                        Divider().frame(height: 60).background(.white.opacity(0.1))
                        userSummary(name: vm.user2Name, photo: "UserAna",
                                    amount: totalUser2, color: "34D399")
                    }
                    .padding(.vertical, 20)
                    .background(Color(hex: "1A1A2E"))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)

                    // Quem paga a quem
                    Group {
                        if isBalanced {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color(hex: "22C55E"))
                                Text("Contas equilibradas — ninguém deve nada!")
                                    .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                            }
                            .padding()
                        } else if let d = devedorKey, let c = creditorKey {
                            VStack(spacing: 6) {
                                HStack(spacing: 4) {
                                    Text(vm.userName(for: d))
                                        .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                                    Text("paga a").font(.subheadline).foregroundStyle(.white.opacity(0.5))
                                    Text(vm.userName(for: c))
                                        .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                                }
                                Text(vm.formatCurrency(balance))
                                    .font(.system(size: 36, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                            }
                            .padding(.vertical, 20)
                        }
                    }

                    Spacer()

                    // Botões
                    VStack(spacing: 12) {
                        PrimaryButton(
                            title: "Confirmar Fecho",
                            color: Color(hex: "22C55E"),
                            icon: "checkmark.seal.fill"
                        ) {
                            onConfirm()
                        }
                        .padding(.horizontal)

                        Button("Cancelar") { dismiss() }
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.4))
                    }
                    .padding(.bottom, 36)
                }
            }
            .navigationBarHidden(true)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func userSummary(name: String, photo: String, amount: Double, color: String) -> some View {
        VStack(spacing: 8) {
            Image(photo).resizable().scaledToFill()
                .frame(width: 48, height: 48).clipShape(Circle())
                .overlay(Circle().stroke(Color(hex: color), lineWidth: 2))
            Text(name).font(.caption.weight(.semibold)).foregroundStyle(.white.opacity(0.6))
            Text(vm.formatCurrency(amount))
                .font(.headline.weight(.bold)).foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
    }
}
