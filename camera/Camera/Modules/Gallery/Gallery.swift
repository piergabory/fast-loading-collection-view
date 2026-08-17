import AVFoundation
import UIKit.UIImage
import Dispatch

actor Gallery {
    struct Photo: Identifiable {
        let file: URL
        let postID: UUID
        let tag: String
        let preview: UIImage

        var id: URL { file }

        init?(file: URL, preview: UIImage) {
            guard
                let postID = UUID(uuidString: file.lastPathComponent),
                let tag = file.pathComponents.dropLast().last
            else { return nil }

            self.file = file
            self.preview = preview
            self.postID = postID
            self.tag = tag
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

    func save(
        photo: CameraSession.Camera.Photo,
        tag: String,
        id: UUID
    ) throws -> Photo {
        guard let fileData = photo.fileDataRepresentation() else {
            throw Failure.cannotCreatePhotoFile
        }
        let directory = self.directory.appending(component: tag)
        try fileManager.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        let fileURL = directory.appending(component: id.uuidString)
        let preview = if let cgImage = photo.previewCGImageRepresentation() {
            UIImage(cgImage: cgImage)
        } else {
            throw Failure.invalidImageData
        }

        fileManager.createFile(atPath: fileURL.path(), contents: fileData)
        return Photo(
            file: fileURL,
            preview: preview
        )!
    }
}
