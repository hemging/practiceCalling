import SwiftUI

struct ItemDetailView: View {
    let item: GreedyBagItem
    let onClose: () -> Void
    let onMarkPurchased: () -> Void
    let onDelete: () -> Void

    @State private var image: UIImage? = nil

    var body: some View {
        // 원본: #1A1A1A 배경, 바텀 시트 스타일
        ZStack {
            Color(hex: "1A1A1A").ignoresSafeArea()

            VStack(spacing: 0) {
                // 이미지 (X 버튼 우상단 오버레이)
                ZStack(alignment: .topTrailing) {
                    Group {
                        if let image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .aspectRatio(1, contentMode: .fit)
                                .clipped()
                        } else {
                            Rectangle()
                                .fill(Color(hex: "303030"))
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                    .opacity(item.isPurchased ? 0.4 : 1.0)
                    .grayscale(item.isPurchased ? 1 : 0)
                    .cornerRadius(16)

                    // X 닫기 버튼 (이미지 우상단)
                    Button(action: onClose) {
                        ZStack {
                            Circle()
                                .fill(Color.black.opacity(0.5))
                                .frame(width: 40, height: 40)
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color(hex: "F5F5F0"))
                        }
                    }
                    .padding(16)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 24)

                // 가격 + 날짜
                VStack(alignment: .leading, spacing: 8) {
                    Text("₩\(item.price.formatted())")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(Color(hex: "89E900"))

                    Text(item.displayDate)
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "F5F5F0").opacity(0.6))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)

                // 하단 버튼: 닫기 + 구매함 나란히 (원본과 동일)
                HStack(spacing: 12) {
                    Button(action: onClose) {
                        Text("닫기")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(Color(hex: "F5F5F0"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color(hex: "303030"))
                            .cornerRadius(16)
                    }

                    if !item.isPurchased {
                        Button(action: { onMarkPurchased(); onClose() }) {
                            Text("구매함")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(Color(hex: "0F0F0F"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color(hex: "89E900"))
                                .cornerRadius(16)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 36)
            }
        }
        .onAppear { loadImage() }
    }

    private func loadImage() {
        DispatchQueue.global(qos: .userInitiated).async {
            let loaded = ImageStorageService.load(path: item.imagePath)
            DispatchQueue.main.async { image = loaded }
        }
    }
}
