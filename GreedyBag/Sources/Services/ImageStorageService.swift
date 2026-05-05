import UIKit
import Foundation

struct ImageStorageService {
    private static let directory: URL = {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("GreedyBagImages", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    // Save UIImage to app sandbox, return local path string
    static func save(_ image: UIImage) -> String? {
        let filename = UUID().uuidString + ".jpg"
        let url = directory.appendingPathComponent(filename)
        guard let data = image.jpegData(compressionQuality: 0.85) else { return nil }
        do {
            try data.write(to: url)
            return url.path
        } catch {
            print("ImageStorageService save error: \(error)")
            return nil
        }
    }

    // Load UIImage from local path
    static func load(path: String) -> UIImage? {
        UIImage(contentsOfFile: path)
    }

    // Delete image file
    static func delete(path: String) {
        try? FileManager.default.removeItem(atPath: path)
    }
}
