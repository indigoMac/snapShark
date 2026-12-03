import CoreGraphics
import Foundation
import ImageIO
import Photos
import UIKit
import UniformTypeIdentifiers

enum PhotoIOError: LocalizedError {
    case unreadable
    case exportFailed
    case saveFailed

    var errorDescription: String? {
        switch self {
        case .unreadable:
            "SnapShark couldn't read that photo. Try another one from your library."
        case .exportFailed:
            "SnapShark couldn't prepare that photo to save."
        case .saveFailed:
            "SnapShark couldn't add the photo to your library."
        }
    }
}

enum PhotoIO {
    static func rgbaImage(from data: Data, maxEdge: Int) throws -> RGBAImage {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            throw PhotoIOError.unreadable
        }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: max(1, maxEdge),
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            throw PhotoIOError.unreadable
        }
        return rgbaImage(from: image)
    }

    static func rgbaImage(from image: CGImage) -> RGBAImage {
        let width = image.width
        let height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        pixels.withUnsafeMutableBytes { raw in
            guard let context = CGContext(
                data: raw.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return RGBAImage(width: width, height: height, pixels: pixels)
    }

    static func cgImage(from image: RGBAImage) -> CGImage? {
        let data = Data(image.pixels) as CFData
        guard let provider = CGDataProvider(data: data) else { return nil }
        return CGImage(
            width: image.width,
            height: image.height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: image.width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        )
    }

    static func uiImage(from image: RGBAImage) -> UIImage? {
        guard let cgImage = cgImage(from: image) else { return nil }
        return UIImage(cgImage: cgImage)
    }

    static func displayImage(from data: Data, maxEdge: Int = 1600) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return UIImage(data: data)
        }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: max(1, maxEdge),
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return UIImage(data: data)
        }
        return UIImage(cgImage: image)
    }

    static func logbookJPEG(from data: Data, isPro: Bool) throws -> Data {
        let edge = PlanLimits.exportLongEdge(isPro: isPro, sourceLongEdge: 12_000)
        let image = try rgbaImage(from: data, maxEdge: max(edge, PlanLimits.freeExportLongEdge))
        guard let jpeg = jpegData(from: image) else { throw PhotoIOError.exportFailed }
        return jpeg
    }

    static func jpegData(from image: RGBAImage, quality: CGFloat = 0.92) -> Data? {
        guard let cgImage = cgImage(from: image) else { return nil }
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil) else {
            return nil
        }
        CGImageDestinationAddImage(
            destination,
            cgImage,
            [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary
        )
        guard CGImageDestinationFinalize(destination) else { return nil }
        return output as Data
    }

    static func encodedData(from image: RGBAImage, format: ExportFormat) -> Data? {
        guard let cgImage = cgImage(from: image) else { return nil }
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, format.type.identifier as CFString, 1, nil) else {
            return nil
        }
        var properties: [CFString: Any] = [:]
        if format == .jpeg {
            properties[kCGImageDestinationLossyCompressionQuality] = 0.92
        }
        CGImageDestinationAddImage(destination, cgImage, properties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return output as Data
    }

    static func saveToLibrary(_ data: Data) async throws {
        do {
            try await PHPhotoLibrary.shared().performChanges {
                let request = PHAssetCreationRequest.forAsset()
                request.addResource(with: .photo, data: data, options: nil)
            }
        } catch {
            throw PhotoIOError.saveFailed
        }
    }
}

enum ExportFormat: String, CaseIterable, Identifiable {
    case jpeg
    case png
    case heic

    var id: String { rawValue }

    var title: String {
        switch self {
        case .jpeg: "JPEG"
        case .png: "PNG"
        case .heic: "HEIC"
        }
    }

    var type: UTType {
        switch self {
        case .jpeg: .jpeg
        case .png: .png
        case .heic: .heic
        }
    }
}
