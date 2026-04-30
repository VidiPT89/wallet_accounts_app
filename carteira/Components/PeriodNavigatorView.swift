import SwiftUI

/// Seletor de período (Dia/Semana/Mês/Ano) + navegação manual com setas
struct PeriodNavigatorView: View {
    @Bindable var vm: ExpenseViewModel

    var body: some View {
        VStack(spacing: 8) {
            periodPicker
            periodNavigator
        }
    }

    // MARK: - Picker (Dia / Semana / Mês / Ano)
    private var periodPicker: some View {
        HStack(spacing: 0) {
            ForEach(PeriodFilter.allCases, id: \.self) { period in
                Button {
                    withAnimation(.spring(duration: 0.3)) {
                        vm.selectedPeriod = period
                    }
                } label: {
                    Text(period.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(vm.selectedPeriod == period ? .black : .white.opacity(0.6))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(
                            vm.selectedPeriod == period
                                ? Color(hex: vm.currentUserColor)
                                : Color.clear
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .shadow(
                            color: vm.selectedPeriod == period
                                ? Color(hex: vm.currentUserColor).opacity(0.5) : .clear,
                            radius: 6, x: 0, y: 3
                        )
                }
                .buttonStyle(ScaleButtonStyle(scale: 0.96))
            }
        }
        .padding(4)
        .background(Color(hex: "1A1A2E"))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
    }

    // MARK: - Navegador (← label →)
    private var periodNavigator: some View {
        HStack(spacing: 0) {
            // Botão anterior
            Button {
                withAnimation(.spring(duration: 0.3)) {
                    vm.goToPreviousPeriod()
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
                    .frame(width: 44, height: 36)
                    .background(Color(hex: "1A1A2E"))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(ScaleButtonStyle(scale: 0.9))

            // Label do período atual
            Text(vm.currentPeriodLabel)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            // Botão seguinte (desativado se for o período atual)
            Button {
                withAnimation(.spring(duration: 0.3)) {
                    vm.goToNextPeriod()
                }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(vm.isCurrentPeriod ? .white.opacity(0.2) : .white.opacity(0.8))
                    .frame(width: 44, height: 36)
                    .background(Color(hex: "1A1A2E"))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(ScaleButtonStyle(scale: 0.9))
            .disabled(vm.isCurrentPeriod)
        }
        .padding(.horizontal, 4)
        .background(Color(hex: "16213E"))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
