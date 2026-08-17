import Foundation

struct PostRepository {
    
}

/*
actor PostRepository {
    static let global = try! PostRepository()

    private let fileManager = FileManager.default
    private let timestampGranularity = 1000.0
    private let frontFileName = "front.jpg"
    private let backFileName = "back.jpg"

    private var posts: [Post] = []
    private let postDirectory: URL

    init() throws {
        postDirectory = fileManager
            .temporaryDirectory
            .appending(component: "posts")
        try fileManager.createDirectory(
            at: postDirectory,
            withIntermediateDirectories: true
        )
    }

    func createPost(front frontCapture: Data, back backCapture: Data) throws {
        let captureTimestamp = Int(
            Date.now.timeIntervalSinceReferenceDate * timestampGranularity
        )
        let directory = postDirectory.appending(path: "\(captureTimestamp)")
        let frontURL = directory.appending(component: frontFileName)
        let backURL = directory.appending(component: backFileName)

        try fileManager.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        fileManager.createFile(
            atPath: frontURL.path(),
            contents: frontCapture
        )
        fileManager.createFile(
            atPath: backURL.path(),
            contents: backCapture
        )
    }

    func loadPosts() throws -> [Post] {
        return try fileManager.contentsOfDirectory(
            at: postDirectory,
            includingPropertiesForKeys: [.isDirectoryKey]
        )
        .compactMap { subDirectory in
            loadPost(from: subDirectory)
        }
    }

    private func loadPost(from directory: URL) -> Post? {
        guard
            directory.hasDirectoryPath,
            let timestamp = Double(directory.lastPathComponent)
        else {
            print("Invalid post directory: \(directory)")
            return nil
        }

        return Post(
            frontPhoto: directory.appending(component: frontFileName),
            backPhoto: directory.appending(component: backFileName),
            captureDate: Date(
                timeIntervalSinceReferenceDate: timestamp / timestampGranularity
            )
        )
    }
}
*/
