import CoreImage
import Foundation
import Vision

enum SubjectCutoutError: LocalizedError {
    case noSubject

    var errorDescription: String? {
        "SnapShark couldn't find a subject in that photo. Try one where the subject is clearer against the background."
    }
}

enum SubjectCutout {
    static func pngData(from image: RGBAImage) throws -> Data {
        guard let source = PhotoIO.cgImage(from: image) else {
            throw PhotoIOError.unreadable
        }
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: source)
        try handler.perform([request])
        guard let result = request.results?.first else {
            throw SubjectCutoutError.noSubject
        }
        let mask = try result.generateScaledMaskForImage(forInstances: result.allInstances, from: handler)
        let input = CIImage(cgImage: source)
        let maskImage = CIImage(cvPixelBuffer: mask)
        guard let filter = CIFilter(name: "CIBlendWithMask") else {
            throw PhotoIOError.exportFailed
        }
        filter.setValue(input, forKey: kCIInputImageKey)
        filter.setValue(CIImage(color: .clear).cropped(to: input.extent), forKey: kCIInputBackgroundImageKey)
        filter.setValue(maskImage, forKey: kCIInputMaskImageKey)
        guard let output = filter.outputImage,
              let cutout = CIContext().createCGImage(output, from: input.extent) else {
            throw PhotoIOError.exportFailed
        }
        let rgba = PhotoIO.rgbaImage(from: cutout)
        guard let data = PhotoIO.encodedData(from: rgba, format: .png) else {
            throw PhotoIOError.exportFailed
        }
        return data
    }
}
