import SwiftUI

struct CompletionView: View {
    let price: Int
    let count: Int
    let totalAmount: Int
    let onViewList: () -> Void

    @State private var bagAppeared = false
    @State private var coinAnimating = false
    @State private var contentAppeared = false

    var body: some View {
        ZStack {
            Color(hex: "0F0F0F").ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Money Bag (원본 SVG 구조 SwiftUI로 재현)
                MoneyBagView(coinAnimating: $coinAnimating)
                    .frame(width: 100, height: 100)
                    .scaleEffect(bagAppeared ? 1 : 0.9)
                    .opacity(bagAppeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.4), value: bagAppeared)
                    .padding(.bottom, 32)

                // Price
                Text("₩\(price.formatted())")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(Color(hex: "F5F5F0"))
                    .opacity(contentAppeared ? 1 : 0)
                    .offset(y: contentAppeared ? 0 : 20)
                    .animation(.easeOut(duration: 0.4).delay(0.1), value: contentAppeared)
                    .padding(.bottom, 24)

                // Stats
                VStack(spacing: 4) {
                    Text("이번 달 \(count)번째")
                        .font(.system(size: 16))
                        .foregroundColor(Color(hex: "F5F5F0").opacity(0.6))
                    Text("누적 ₩\(totalAmount.formatted())")
                        .font(.system(size: 16))
                        .foregroundColor(Color(hex: "F5F5F0").opacity(0.6))
                }
                .opacity(contentAppeared ? 1 : 0)
                .animation(.easeIn(duration: 0.4).delay(0.2), value: contentAppeared)

                Spacer()

                // CTA
                Button(action: onViewList) {
                    Text("목록 보기")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color(hex: "0F0F0F"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(hex: "89E900"))
                        .cornerRadius(16)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 48)
                .opacity(contentAppeared ? 1 : 0)
                .animation(.easeIn(duration: 0.3).delay(0.4), value: contentAppeared)
            }
        }
        .onAppear {
            bagAppeared = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { coinAnimating = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { contentAppeared = true }
        }
    }
}

// MARK: - Money Bag (원본 SVG → SwiftUI Canvas)
struct MoneyBagView: View {
    @Binding var coinAnimating: Bool

    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            let scaleX = w / 100
            let scaleY = h / 100

            // Bag body (rounded rect)
            let bagRect = CGRect(
                x: 25 * scaleX, y: 45 * scaleY,
                width: 50 * scaleX, height: 40 * scaleY
            )
            let bagPath = Path(roundedRect: bagRect, cornerRadius: 8 * scaleX)
            ctx.fill(bagPath, with: .linearGradient(
                Gradient(colors: [Color(hex: "A8FF3D"), Color(hex: "89E900")]),
                startPoint: CGPoint(x: w / 2, y: 45 * scaleY),
                endPoint: CGPoint(x: w / 2, y: h)
            ))

            // Bag neck arc
            var neckPath = Path()
            neckPath.move(to: CGPoint(x: 35 * scaleX, y: 45 * scaleY))
            neckPath.addQuadCurve(
                to: CGPoint(x: 65 * scaleX, y: 45 * scaleY),
                control: CGPoint(x: 50 * scaleX, y: 33 * scaleY)
            )
            ctx.stroke(neckPath, with: .linearGradient(
                Gradient(colors: [Color(hex: "A8FF3D"), Color(hex: "89E900")]),
                startPoint: CGPoint(x: 35 * scaleX, y: 45 * scaleY),
                endPoint: CGPoint(x: 65 * scaleX, y: 45 * scaleY)
            ), style: StrokeStyle(lineWidth: 3 * scaleX, lineCap: .round))
        }
        .overlay(
            // Coin (애니메이션)
            CoinView()
                .frame(width: 20, height: 20)
                .offset(y: coinAnimating ? -18 : -30)
                .opacity(coinAnimating ? 0 : 1)
                .animation(.timingCurve(0.34, 1.56, 0.64, 1, duration: 0.8).delay(0.2), value: coinAnimating)
        )
    }
}

struct CoinView: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(
                    colors: [Color(hex: "A8FF3D"), Color(hex: "89E900")],
                    startPoint: .top,
                    endPoint: .bottom
                ))
            Text("₩")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(Color(hex: "0F0F0F"))
        }
    }
}
