import SwiftUI

struct SplashView: View {
    var onFinish: () -> Void

    @State private var scaleLeft: CGFloat = 0.5
    @State private var scaleRight: CGFloat = 0.5
    @State private var opacityLeft: Double = 0
    @State private var opacityRight: Double = 0
    @State private var offsetLeft: CGFloat = -30
    @State private var offsetRight: CGFloat = 30
    @State private var titleOpacity: Double = 0
    @State private var taglineOpacity: Double = 0
    @State private var glowScale: CGFloat = 0.4
    @State private var glowOpacity: Double = 0

    var body: some View {
        ZStack {
            Color(hex: "0F0F1A").ignoresSafeArea()

            // Fundo com brilho suave
            ZStack {
                Circle()
                    .fill(Color(hex: "D97706").opacity(0.18))
                    .frame(width: 320, height: 320)
                    .blur(radius: 90)
                    .offset(x: -70, y: 20)
                    .scaleEffect(glowScale)
                    .opacity(glowOpacity)

                Circle()
                    .fill(Color(hex: "34D399").opacity(0.14))
                    .frame(width: 320, height: 320)
                    .blur(radius: 90)
                    .offset(x: 70, y: 20)
                    .scaleEffect(glowScale)
                    .opacity(glowOpacity)
            }

            VStack(spacing: 0) {
                Spacer()

                // Ícones das carteiras
                ZStack {
                    Image(systemName: "wallet.bifold.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(Color(hex: "D97706"))
                        .rotationEffect(.degrees(-14))
                        .scaleEffect(scaleLeft)
                        .opacity(opacityLeft)
                        .offset(x: offsetLeft - 28, y: 8)

                    Image(systemName: "wallet.bifold.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(Color(hex: "34D399"))
                        .rotationEffect(.degrees(14))
                        .scaleEffect(scaleRight)
                        .opacity(opacityRight)
                        .offset(x: offsetRight + 28, y: 8)
                }
                .frame(height: 130)

                Spacer().frame(height: 40)

                // Título e tagline
                VStack(spacing: 10) {
                    Text("As nossas Carteiras")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(.white)
                        .opacity(titleOpacity)

                    Text("Juntos, a gerir melhor")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.45))
                        .opacity(taglineOpacity)
                }

                Spacer()
                Spacer()
            }
        }
        .onAppear {
            // Carteira esquerda
            withAnimation(.spring(response: 0.55, dampingFraction: 0.65).delay(0.1)) {
                scaleLeft = 1.0
                opacityLeft = 1.0
                offsetLeft = 0
            }
            // Carteira direita
            withAnimation(.spring(response: 0.55, dampingFraction: 0.65).delay(0.22)) {
                scaleRight = 1.0
                opacityRight = 1.0
                offsetRight = 0
            }
            // Brilho
            withAnimation(.easeOut(duration: 0.9).delay(0.15)) {
                glowScale = 1.0
                glowOpacity = 1.0
            }
            // Título
            withAnimation(.easeOut(duration: 0.5).delay(0.55)) {
                titleOpacity = 1.0
            }
            // Tagline
            withAnimation(.easeOut(duration: 0.5).delay(0.75)) {
                taglineOpacity = 1.0
            }
            // Auto-fechar
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
                onFinish()
            }
        }
    }
}
