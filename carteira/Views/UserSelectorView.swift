import SwiftUI

private struct UserNumber: Identifiable {
    let id: Int
}

struct UserSelectorView: View {
    @Bindable var vm: ExpenseViewModel
    var onSelect: (() -> Void)? = nil

    @State private var editingUser: UserNumber? = nil
    @State private var tempName = ""

    var body: some View {
        ZStack {
            Color(hex: "0F0F1A").ignoresSafeArea()

            VStack(spacing: 52) {
                VStack(spacing: 12) {
                    Image(systemName: "wallet.bifold.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(Color(hex: "D97706"))
                        .padding(.top, 60)

                    Text("As nossas Carteiras")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(.white)

                    Text(vm.currentUser.isEmpty ? "Seleciona o teu perfil" : "Trocar utilizador")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.5))
                }

                HStack(spacing: 16) {
                    userCard(number: 1, name: vm.user1Name, color: "D97706")
                    userCard(number: 2, name: vm.user2Name, color: "34D399")
                }
                .padding(.horizontal, 24)

                Spacer()
            }
        }
        .sheet(item: $editingUser) { userNum in
            editNameSheet(userNum: userNum.id)
        }
    }

    private func userCard(number: Int, name: String, color: String) -> some View {
        let symbolName = number == 1 ? "person.circle.fill" : "person.circle"
        return ZStack(alignment: .topTrailing) {
            // Main selectable card
            VStack(spacing: 20) {
                Image(systemName: symbolName)
                    .font(.system(size: 90))
                    .foregroundStyle(Color(hex: color))
                    .frame(width: 90, height: 90)

                Text(name)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .padding(.bottom, 8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 36)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(hex: "1A1A2E"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                vm.currentUser == "user\(number)"
                                    ? Color(hex: color)
                                    : Color(hex: color).opacity(0.3),
                                lineWidth: vm.currentUser == "user\(number)" ? 2 : 1
                            )
                    )
            )
            .onTapGesture {
                withAnimation(.spring(duration: 0.3)) {
                    vm.isAuthenticated = false
                    vm.currentUser = "user\(number)"
                    onSelect?()
                }
            }

            // Edit name button
            Button {
                tempName = name
                editingUser = UserNumber(id: number)
            } label: {
                Image(systemName: "pencil.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Color(hex: color))
                    .background(
                        Circle().fill(Color(hex: "0F0F1A")).padding(3)
                    )
            }
            .padding(10)
        }
    }

    private func editNameSheet(userNum: Int) -> some View {
        let color = userNum == 1 ? "D97706" : "34D399"
        let symbolName = userNum == 1 ? "person.circle.fill" : "person.circle"
        return NavigationStack {
            ZStack {
                Color(hex: "0F0F1A").ignoresSafeArea()

                VStack(spacing: 24) {
                    Spacer()

                    Image(systemName: symbolName)
                        .font(.system(size: 72))
                        .foregroundStyle(Color(hex: color))
                        .frame(width: 72, height: 72)

                    TextField("Nome", text: $tempName)
                        .font(.title3)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                        .background(Color(hex: "1A1A2E"))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)

                    PrimaryButton(title: "Guardar", color: Color(hex: color), icon: "checkmark") {
                        let name = tempName.trimmingCharacters(in: .whitespaces)
                        if !name.isEmpty {
                            if userNum == 1 { vm.user1Name = name }
                            else { vm.user2Name = name }
                        }
                        editingUser = nil
                    }
                    .padding(.horizontal)

                    Spacer()
                }
            }
            .navigationTitle("Editar Nome")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { editingUser = nil }
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
        }
        .presentationDetents([.height(320)])
    }
}
