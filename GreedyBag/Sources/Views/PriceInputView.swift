import SwiftUI

struct PriceInputView: View {
    let image: UIImage
    let onSave: (Int) -> Void
    let onBack: () -> Void

    @State private var priceText = ""
    @FocusState private var isFocused: Bool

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
        ZStack {
            Color(hex: "0F0F0F").ignoresSafeArea()

            VStack(spacing: 0) {
                // Back button
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(Color(hex: "F5F5F0"))
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 56)
                .padding(.bottom, 24)

                Spacer()

                // Preview image
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 240, height: 240)
                    .clipped()
                    .cornerRadius(16)
                    .padding(.bottom, 32)

                // Price input
                VStack(alignment: .leading, spacing: 8) {
                    Text("얼마인가요?")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "F5F5F0").opacity(0.5))

                    HStack(alignment: .bottom, spacing: 4) {
                        Text("₩")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color(hex: "F5F5F0"))

                        ZStack(alignment: .leading) {
                            if formattedDisplay.isEmpty {
                                Text("0")
                                    .font(.system(size: 40, weight: .bold))
                                    .foregroundColor(Color(hex: "F5F5F0").opacity(0.3))
                            }
                            TextField("", text: $priceText)
                                .keyboardType(.numberPad)
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(Color(hex: "F5F5F0"))
                                .focused($isFocused)
                                .onChange(of: priceText) { new in
                                    // Only digits
                                    let digits = new.filter { $0.isNumber }
                                    priceText = digits
                                }
                                .opacity(formattedDisplay.isEmpty ? 0 : 1)

                            // Show formatted value as overlay
                            if !formattedDisplay.isEmpty {
                                Text(formattedDisplay)
                                    .font(.system(size: 40, weight: .bold))
                                    .foregroundColor(Color(hex: "F5F5F0"))
                                    .allowsHitTesting(false)
                            }
                        }
                    }

                    Divider()
                        .background(Color(hex: "F5F5F0").opacity(0.2))
                }
                .padding(.horizontal, 20)

                Spacer()

                // Save button
                Button {
                    if let value = priceValue, value > 0 {
                        onSave(value)
                    }
                } label: {
                    Text("저장")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color(hex: "0F0F0F"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(isValid ? Color(hex: "89E900") : Color(hex: "89E900").opacity(0.3))
                        .cornerRadius(14)
                }
                .disabled(!isValid)
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
        .onAppear { isFocused = true }
    }
}
