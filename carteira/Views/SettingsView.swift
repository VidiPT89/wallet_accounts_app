import SwiftUI

// MARK: - Ecrã de Definições
struct SettingsView: View {
    @Bindable var vm: ExpenseViewModel

    @State private var editingUserItem:      UserEditItem? = nil
    @State private var tempName              = ""
    @State private var showRemovePinConfirm  = false

    private var color: Color { Color(hex: vm.currentUserColor) }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0F0F1A").ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        profileCard
                        securitySection
                        aboutSection
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Definições")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $editingUserItem) { item in editNameSheet(userNum: item.id) }
            .confirmationDialog("Remover PIN?", isPresented: $showRemovePinConfirm, titleVisibility: .visible) {
                Button("Remover", role: .destructive) { vm.removePassword(for: vm.currentUser) }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("O teu perfil ficará sem proteção por PIN.")
            }
        }
    }

    // MARK: - Perfil
    private var profileCard: some View {
        VStack(spacing: 0) {
            sectionHeader("O meu perfil")

            VStack(spacing: 20) {
                // Foto + botão editar
                ZStack(alignment: .bottomTrailing) {
                    Image(vm.currentUserPhoto)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 96, height: 96)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(color, lineWidth: 2.5))
                        .shadow(color: color.opacity(0.4), radius: 14, x: 0, y: 6)

                    Button {
                        let num = vm.currentUser == "user1" ? 1 : 2
                        tempName = vm.currentUserName
                        editingUserItem = UserEditItem(id: num)
                    } label: {
                        Image(systemName: "pencil.circle.fill")
                            .font(.title3)
                            .foregroundStyle(color)
                            .background(Circle().fill(Color(hex: "0F0F1A")).padding(2))
                    }
                }

                VStack(spacing: 4) {
                    Text(vm.currentUserName)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                    Text(vm.currentUser == "user1" ? "Utilizador 1" : "Utilizador 2")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.4))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32)
            .background(
                LinearGradient(
                    colors: [Color(hex: "1A1A2E"), Color(hex: "16213E")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(color.opacity(0.25), lineWidth: 1)
            )
        }
    }

    // MARK: - Segurança
    private var securitySection: some View {
        VStack(spacing: 0) {
            sectionHeader("Segurança")

            VStack(spacing: 0) {
                if vm.hasPassword(for: vm.currentUser) {
                    settingsRow(
                        icon: "lock.rotation",
                        label: "Alterar PIN",
                        tint: color
                    ) {
                        vm.removePassword(for: vm.currentUser)
                        vm.isAuthenticated = false
                    }

                    dividerRow

                    settingsRow(
                        icon: "lock.open",
                        label: "Remover PIN",
                        tint: Color(hex: "FF6B6B"),
                        isDestructive: true
                    ) {
                        showRemovePinConfirm = true
                    }
                } else {
                    settingsRow(
                        icon: "lock.fill",
                        label: "Definir PIN de segurança",
                        tint: color
                    ) {
                        vm.isAuthenticated = false
                    }
                }
            }
            .background(Color(hex: "1A1A2E"))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
            )
        }
    }

    // MARK: - Sobre
    private var aboutSection: some View {
        VStack(spacing: 0) {
            sectionHeader("Sobre")

            VStack(spacing: 0) {
                // App name row
                HStack(spacing: 14) {
                    Image(systemName: "wallet.bifold.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(color)
                        .frame(width: 32, height: 32)
                        .background(color.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    Text("As nossas Carteiras")
                        .font(.subheadline)
                        .foregroundStyle(.white)

                    Spacer()
                }
                .padding()

                dividerRow

                // Versão row
                HStack(spacing: 14) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.5))
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    Text("Versão")
                        .font(.subheadline)
                        .foregroundStyle(.white)

                    Spacer()

                    Text("1.0.1")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.4))
                }
                .padding()
            }
            .background(Color(hex: "1A1A2E"))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
            )
        }
    }

    // MARK: - Componentes reutilizáveis
    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white.opacity(0.5))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 8)
    }

    private var dividerRow: some View {
        Divider()
            .background(Color.white.opacity(0.08))
            .padding(.horizontal)
    }

    private func settingsRow(
        icon: String,
        label: String,
        tint: Color,
        isDestructive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(isDestructive ? Color(hex: "FF6B6B") : tint)
                    .frame(width: 32, height: 32)
                    .background((isDestructive ? Color(hex: "FF6B6B") : tint).opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(isDestructive ? Color(hex: "FF6B6B") : .white)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white.opacity(0.2))
            }
            .padding()
        }
        .buttonStyle(ScaleButtonStyle(scale: 0.98))
    }

    // MARK: - Folha de edição de nome
    private func editNameSheet(userNum: Int) -> some View {
        let color     = userNum == 1 ? "D97706" : "34D399"
        let photoName = userNum == 1 ? "UserDavid" : "UserAna"
        return NavigationStack {
            ZStack {
                Color(hex: "0F0F1A").ignoresSafeArea()
                VStack(spacing: 24) {
                    Spacer()
                    Image(photoName).resizable().scaledToFill()
                        .frame(width: 72, height: 72).clipShape(Circle())
                        .overlay(Circle().stroke(Color(hex: color), lineWidth: 2))

                    TextField("Nome", text: $tempName)
                        .font(.title3).foregroundStyle(.white).multilineTextAlignment(.center)
                        .padding().background(Color(hex: "1A1A2E"))
                        .clipShape(RoundedRectangle(cornerRadius: 16)).padding(.horizontal)

                    PrimaryButton(title: "Guardar", color: Color(hex: color), icon: "checkmark") {
                        let name = tempName.trimmingCharacters(in: .whitespaces)
                        if !name.isEmpty {
                            if userNum == 1 { vm.user1Name = name } else { vm.user2Name = name }
                        }
                        editingUserItem = nil
                    }
                    .padding(.horizontal)
                    Spacer()
                }
            }
            .navigationTitle("Editar Nome")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { editingUserItem = nil }
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
        }
        .presentationDetents([.height(320)])
    }
}

private struct UserEditItem: Identifiable {
    let id: Int
}
