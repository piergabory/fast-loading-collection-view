import Foundation
//
//actor PhotoStore {
//    private let directory: URL
//
//    init(
//        directory: URL = URL.documentsDirectory.appending(
//            path: "CapturedPhotos",
//            directoryHint: .isDirectory,
//        )
//    ) {
//        self.directory = directory
//    }
//
//    func load() throws -> [CapturedPhoto] {
//        try createDirectory()
//        let urls = try FileManager.default.contentsOfDirectory(
//            at: directory,
//            includingPropertiesForKeys: nil,
//            options: [.skipsHiddenFiles],
//        )
//
//        return urls.compactMap(photo(from:))
//            .sorted { first, second in
//                first.date < second.date
//            }
//    }
//
//    func save(_ data: Data) throws -> CapturedPhoto {
//        try createDirectory()
//        let id = UUID()
//        let date = Date()
//        let filename = "\(date.timeIntervalSince1970)-\(id.uuidString).jpg"
//        let photo = CapturedPhoto(
//            id: id,
//            url: directory.appending(path: filename),
//            date: date,
//        )
//        try data.write(to: photo.url, options: .atomic)
//        return photo
//    }
//
//    private func createDirectory() throws {
//        try FileManager.default.createDirectory(
//            at: directory,
//            withIntermediateDirectories: true,
//        )
//    }
//
//    private func photo(from url: URL) -> CapturedPhoto? {
//        let components = url.deletingPathExtension().lastPathComponent
//            .split(
//                separator: "-",
//                maxSplits: 1,
//            )
//        guard
//            components.count == 2,
//            let timestamp = TimeInterval(components[0]),
//            let id = UUID(uuidString: String(components[1]))
//        else {
//            return nil
//        }
//
//        return CapturedPhoto(
//            id: id,
//            url: url,
//            date: Date(timeIntervalSince1970: timestamp),
//        )
//    }
//}
