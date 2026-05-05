import SwiftUI

// 원본: 화면 중앙 팝업 다이얼로그 (바텀 시트 아님)
struct EditPriceView: View {
    let currentPrice: Int
    let onCancel: () -> Void
    let onConfirm: (Int) -> Void

    @State private var priceText: String
    @FocusState private var isFocused: Bool

    init(currentPrice: Int, onCancel: @escaping () -> Void, onConfirm: @escaping (Int) -> Void) {
        self.currentPrice = currentPrice
        self.onCancel = onCancel
        self.onConfirm = onConfirm
        _priceText = State(initialValue: "\(currentPrice)")
    }

    private var priceValue: Int? {
        let digits = priceText.filter { $0.isNumber }
        return Int(digits)
    }

    private var formattedDisplay: String {
        guard let value = priceValue, value > 0 else { return "" }
        return value.formatted()
    }

    private var isValid: Bool { (priceValue ?? 0) > 0 }

    var body: some View {
        // 센터 팝업 카드 (280pt 고정폭)
        VStack(alignment: .leading, spacing: 0) {
            // 제목
            Text("금액 수정")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color(hex: "F5F5F0"))
                .padding(.bottom, 16)

            // 가격 입력
            HStack(alignment: .bottom, spacing: 4) {
                Text("₩")
                    .font(.system(size: 17))
                    .foregroundColor(Color(hex: "F5F5F0"))

                ZStack(alignment: .leading) {
                    if formattedDisplay.isEmpty {
                        Text("0")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color(hex: "F5F5F0").opacity(0.3))
                    }
                    TextField("", text: $priceText)
                        .keyboardType(.numberPad)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "F5F5F0"))
                        .focused($isFocused)
                        .onChange(of: priceText) { new in
                            priceText = new.filter { $0.isNumber }
                        }
                        .opacity(formattedDisplay.isEmpty ? 0 : 1)

                    if !formattedDisplay.isEmpty {
                        Text(formattedDisplay)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color(hex: "F5F5F0"))
                            .allowsHitTesting(false)
                    }
                }
            }
            .padding(.bottom, 8)

            Rectangle()
                .fill(Color(hex: "F5F5F0").opacity(0.2))
                .frame(height: 1)
                .padding(.bottom, 24)

            // 취소 / 확인 버튼
            HStack(spacing: 12) {
                Button(action: onCancel) {
                    Text("취소")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color(hex: "F5F5F0"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color(hex: "303030"))
                        .cornerRadius(12)
                }

                Button {
                    if let value = priceValue, value > 0 { onConfirm(value) }
                } label: {
                    Text("확인")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color(hex: "0F0F0F"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(isValid ? Color(hex: "89E900") : Color(hex: "89E900").opacity(0.3))
                        .cornerRadius(12)
                }
                .disabled(!isValid)
            }
        }
        .padding(24)
        .frame(width: 280)
        .background(Color(hex: "1A1A1A"))
        .cornerRadius(16)
        .onAppear { isFocused = true }
    }
}
