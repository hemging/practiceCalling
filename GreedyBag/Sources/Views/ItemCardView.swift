import SwiftUI

struct ItemCardView: View {
    let item: GreedyBagItem
    let isHighlight: Bool
    let onTap: () -> Void
    let onSwipeRight: () -> Void
    let onDelete: () -> Void
    let onEdit: () -> Void

    @State private var dragX: CGFloat = 0
    @State private var image: UIImage? = nil

    var body: some View {
        VStack(spacing: 0) {
            // ── 이미지 (패딩 없이 카드 끝까지) ──
            ZStack {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .aspectRatio(1, contentMode: .fit)
                        .clipped()
                        .grayscale(item.isPurchased ? 1 : 0)
                } else {
                    Rectangle()
                        .fill(Color(hex: "1E1E1E"))
                        .aspectRatio(1, contentMode: .fit)
                }

                // 구매 완료 오버레이
                if item.isPurchased {
                    Rectangle()
                        .fill(Color.black.opacity(0.45))
                        .aspectRatio(1, contentMode: .fit)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(Color(hex: "89E900"))
                }

                // 스와이프 인디케이터
                if dragX > 50 {
                    Rectangle()
                        .fill(Color.black.opacity(0.2))
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(
                            Text("✓")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(Color(hex: "89E900"))
                        )
                }
            }

            // ── 가격 + 날짜 + 메뉴 ──
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("₩\(item.price.formatted())")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(hex: "F5F5F0"))
                        .lineLimit(1)

                    Text(item.displayDate)
                        .font(.system(size: 11))
                        .foregroundColor(Color(hex: "F5F5F0").opacity(0.4))
                }

                Spacer()

                Menu {
                    Button("수정", action: onEdit)
                    Button("삭제", role: .destructive, action: onDelete)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "F5F5F0").opacity(0.4))
                        .frame(width: 28, height: 28)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)
            .padding(.bottom, 12)
            .background(Color(hex: "303030"))
        }
        // 전체 카드 클리핑 — 이미지 상단 모서리도 함께 처리
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    isHighlight ? Color(hex: "89E900") : Color.clear,
                    lineWidth: 1.5
                )
        )
        .shadow(
            color: isHighlight ? Color(hex: "89E900").opacity(0.25) : .clear,
            radius: 10
        )
        .offset(x: dragX * 0.3)
        .gesture(
            DragGesture()
                .onChanged { value in
                    if value.translation.width > 0 {
                        dragX = value.translation.width
                    }
                }
                .onEnded { value in
                    if value.translation.width > 100 && !item.isPurchased {
                        withAnimation(.spring()) { dragX = 0 }
                        onSwipeRight()
                    } else {
                        withAnimation(.spring()) { dragX = 0 }
                    }
                }
        )
        .onTapGesture { if dragX < 5 { onTap() } }
        .onAppear { loadImage() }
        .onChange(of: item.imagePath) { loadImage() }
        .animation(.spring(duration: 0.3), value: isHighlight)
    }

    private func loadImage() {
        DispatchQueue.global(qos: .userInitiated).async {
            let loaded = ImageStorageService.load(path: item.imagePath)
            DispatchQueue.main.async { image = loaded }
        }
    }
}
