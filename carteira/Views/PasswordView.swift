import SwiftUI
import LocalAuthentication

// MARK: - Modo do PIN
private enum PinMode {
    case criar
    case confirmar(String)
    case verificar
}

struct PasswordView: View {
    @Bindable var vm: ExpenseViewModel
    var onSwitchUser: () -> Void

    @State private var mode:         PinMode   = .criar
    @State private var pin           = ""
    @State private var shakeOffset:  CGFloat   = 0
    @State private var errorMessage  = ""
    @State private var biometryType: LABiometryType = .none

    private var color: Color { Color(hex: vm.currentUserColor) }

    private var titulo: String {
        switch mode {
        case .criar:     return "Criar PIN de segurança"
        case .confirmar: return "Confirmar PIN"
        case .verificar: return "Introduz o teu PIN"
        }
    }

    private var subtitulo: String {
        switch mode {
        case .criar:     return "Escolhe um PIN de 4 dígitos"
        case .confirmar: return "Repete o PIN para confirmar"
        case .verificar: return "Bem-vindo, \(vm.currentUserName)"
        }
    }

    var body: some View {
        ZStack {
            Color(hex: "0F0F1A").ignoresSafeArea()

            // Brilho de fundo
            Circle()
                .fill(color.opacity(0.12))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(y: -60)

            VStack(spacing: 0) {
                Spacer()

                // Foto do utilizador
                Image(vm.currentUserPhoto)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 84, height: 84)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(color, lineWidth: 2.5))
                    .shadow(color: color.opacity(0.35), radius: 12, x: 0, y: 6)
                    .padding(.bottom, 24)

                // Títulos
                Text(subtitulo)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)

                Text(titulo)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.45))
                    .padding(.top, 4)

                // Pontos do PIN
                HStack(spacing: 18) {
                    ForEach(0..<4, id: \.self) { i in
                        ZStack {
                            Circle().stroke(color.opacity(0.3), lineWidth: 1.5).frame(width: 16, height: 16)
                            Circle().fill(i < pin.count ? color : Color.clear).frame(width: 16, height: 16)
                        }
                    }
                }
                .padding(.top, 36)
                .offset(x: shakeOffset)

                // Mensagem de erro
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(Color(hex: "FF6B6B"))
                    .frame(height: 20)
                    .padding(.top, 10)

                Spacer()

                // Teclado numérico
                numPad
                    .padding(.horizontal, 44)

                // Opções inferiores
                VStack(spacing: 14) {
                    if case .criar = mode {
                        Button {
                            vm.isAuthenticated = true
                        } label: {
                            Text("Continuar sem PIN")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.35))
                        }
                    }

                    Button { onSwitchUser() } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.left.arrow.right").font(.caption)
                            Text("Trocar utilizador").font(.subheadline)
                        }
                        .foregroundStyle(.white.opacity(0.4))
                    }
                }
                .padding(.top, 16)
                .padding(.bottom, 44)
            }
        }
        .onAppear {
            checkBiometryType()
            mode = vm.hasPassword(for: vm.currentUser) ? .verificar : .criar
            pin  = ""
            errorMessage = ""

            // Ativa Face ID automaticamente no modo verificar
            if vm.hasPassword(for: vm.currentUser) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    authenticateWithBiometrics()
                }
            }
        }
    }

    // MARK: - Teclado Numérico
    private var numPad: some View {
        VStack(spacing: 14) {
            ForEach([[1, 2, 3], [4, 5, 6], [7, 8, 9]], id: \.self) { row in
                HStack(spacing: 14) {
                    ForEach(row, id: \.self) { digit in
                        numKey(label: "\(digit)") { appendDigit("\(digit)") }
                    }
                }
            }
            HStack(spacing: 14) {
                // Face ID / Touch ID (lado esquerdo do zero)
                if case .verificar = mode, biometryType != .none {
                    Button { authenticateWithBiometrics() } label: {
                        Image(systemName: biometryType == .faceID ? "faceid" : "touchid")
                            .font(.system(size: 26))
                            .foregroundStyle(color)
                            .frame(width: 82, height: 82)
                            .background(Color(hex: "1A1A2E"))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(color.opacity(0.25), lineWidth: 1))
                    }
                    .buttonStyle(ScaleButtonStyle())
                } else {
                    Color.clear.frame(width: 82, height: 82)
                }

                numKey(label: "0") { appendDigit("0") }

                // Apagar
                Button {
                    guard !pin.isEmpty else { return }
                    pin.removeLast()
                    errorMessage = ""
                } label: {
                    Image(systemName: "delete.backward")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(.white.opacity(0.75))
                        .frame(width: 82, height: 82)
                        .background(Color(hex: "1A1A2E"))
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.white.opacity(0.06), lineWidth: 1))
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
    }

    private func numKey(label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 26, weight: .regular, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 82, height: 82)
                .background(Color(hex: "1A1A2E"))
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.06), lineWidth: 1))
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Lógica do PIN
    private func appendDigit(_ digit: String) {
        guard pin.count < 4 else { return }
        errorMessage = ""
        pin += digit
        if pin.count == 4 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { handlePinComplete() }
        }
    }

    private func handlePinComplete() {
        switch mode {
        case .criar:
            let entered = pin
            pin = ""
            withAnimation(.spring(response: 0.3)) { mode = .confirmar(entered) }

        case .confirmar(let primeiro):
            if pin == primeiro {
                vm.setPassword(pin, for: vm.currentUser)
                vm.isAuthenticated = true
            } else {
                errorMessage = "Os PINs não coincidem. Tenta de novo."
                triggerShake()
                pin = ""
                withAnimation(.spring(response: 0.3)) { mode = .criar }
            }

        case .verificar:
            if vm.verifyPassword(pin, for: vm.currentUser) {
                vm.isAuthenticated = true
            } else {
                errorMessage = "PIN incorreto. Tenta de novo."
                triggerShake()
                pin = ""
            }
        }
    }

    // MARK: - Biometria (Face ID / Touch ID)
    private func checkBiometryType() {
        let ctx = LAContext()
        var error: NSError?
        if ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            biometryType = ctx.biometryType
        }
    }

    private func authenticateWithBiometrics() {
        guard biometryType != .none else { return }
        guard case .verificar = mode else { return }

        let ctx    = LAContext()
        let reason = biometryType == .faceID
            ? "Usa o Face ID para entrar na tua carteira"
            : "Usa o Touch ID para entrar na tua carteira"

        ctx.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, _ in
            DispatchQueue.main.async {
                if success {
                    vm.isAuthenticated = true
                } else {
                    errorMessage = biometryType == .faceID ? "Face ID falhou. Usa o PIN." : "Touch ID falhou. Usa o PIN."
                }
            }
        }
    }

    // MARK: - Animação de erro
    private func triggerShake() {
        withAnimation(.spring(response: 0.07, dampingFraction: 0.3).repeatCount(4, autoreverses: true)) {
            shakeOffset = -10
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { shakeOffset = 0 }
    }
}
