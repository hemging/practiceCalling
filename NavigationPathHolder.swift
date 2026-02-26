import SwiftUI

/// NavigationStack의 path를 앱 전체에서 공유하기 위한 ObservableObject
class NavigationPathHolder: ObservableObject {
    @Published var path = NavigationPath()
    @Published var shouldGoHome = false
}
