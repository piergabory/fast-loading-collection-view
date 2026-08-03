import ImageIO
import UIKit.UIImage

@concurrent
nonisolated func downsample(imageFile url: URL, maxPixelSize: Int) async -> UIImage? {
    let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
    let source = CGImageSourceCreateWithURL(url as CFURL, sourceOptions)
    guard let source else { return nil }

    let thumbnailOptions = [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true,
        kCGImageSourceShouldCacheImmediately: true,
        kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
    ] as CFDictionary
    let image = CGImageSourceCreateThumbnailAtIndex(
        source,
        0,
        thumbnailOptions,
    )
    guard let image else { return nil }

    return UIImage(cgImage: image)
}
