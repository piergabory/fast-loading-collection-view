import AVFoundation
import UIKit.UIImage
import Dispatch

actor Gallery {
    struct Photo: Identifiable {
        let file: URL
        let preview: UIImage

        var id: URL { file }

        var timestamp: Int {
            Int(file.lastPathComponent)!
        }

        var tag: String {
            file.pathComponents.dropLast().last!
        }
    }

    enum Failure: Error {
        case cannotCreatePhotoFile
        case invalidImageData
    }

    static let shared = try! Gallery()

    private let fileManager = FileManager.default
    private let directory: URL

    // TODO: Serial? You sure?
    private let executor = DispatchSerialQueue(label: "net.piergabory.gallery")
    nonisolated var unownedExecutor: UnownedSerialExecutor {
        executor.asUnownedSerialExecutor()
    }

    init() throws {
        directory = fileManager.temporaryDirectory.appendingPathComponent(
            "gallery"
        )
        try fileManager.createDirectory(
            at: directory,
            withIntermediateDirectories: true,
        )
    }

    func list(tag: String) throws -> [Photo.ID] {
        let directory = directory.appending(component: tag)
        let contents = try fileManager.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        )
        return contents
    }

    // TODO: Use NSCache to avoid reading the disk
    func load(_ id: Photo.ID) throws -> Photo? {
        let url = id
        let data = try Data(contentsOf: url)

        guard let preview = UIImage(data: data) else {
            throw Failure.invalidImageData
        }
        return Photo(file: url, preview: preview)
    }

    func save(photo: CameraSession.Camera.Photo, tag: String) throws -> Photo {
        guard let fileData = photo.fileDataRepresentation() else {
            throw Failure.cannotCreatePhotoFile
        }
        let directory = self.directory.appending(component: tag)
        try fileManager.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        let timestamp = Int(photo.timestamp.seconds)
        let fileURL = directory.appending(component: String(timestamp))
        let preview = if let cgImage = photo.previewCGImageRepresentation() {
            UIImage(cgImage: cgImage)
        } else {
            throw Failure.invalidImageData
        }

        fileManager.createFile(atPath: fileURL.path(), contents: fileData)
        return Photo(
            file: fileURL,
            preview: preview
        )
    }
}
