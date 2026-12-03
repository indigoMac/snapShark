import Foundation

struct RGBAImage: Sendable, Equatable {
    var width: Int
    var height: Int
    var pixels: [UInt8]

    var pixelCount: Int { width * height }

    func red(at pixel: Int) -> UInt8 { pixels[pixel * 4] }
}

/// Same red-restoration matrix the website uses. Intensity 0 is the original
/// photo. Intensity 1 is the full correction. The slider allows 1.5, matching
/// the website's 150% setting.
enum UnderwaterCorrection {
    static func correct(_ image: RGBAImage, intensity: Double) -> RGBAImage {
        guard image.width > 0, image.height > 0, image.pixels.count == image.pixelCount * 4 else {
            return image
        }
        let amount = min(max(intensity, 0), 1.5)
        let matrix = colorFilterMatrix(pixels: image.pixels, width: image.width, height: image.height)
        return apply(scaleColorMatrix(matrix, intensity: amount), to: image)
    }

    static func scaleColorMatrix(_ matrix: [Double], intensity: Double) -> [Double] {
        matrix.enumerated().map { index, value in
            if index % 5 == 4 {
                return value * intensity
            }
            let identity: Double = index % 6 == 0 ? 1 : 0
            return identity + (value - identity) * intensity
        }
    }

    private static func colorFilterMatrix(pixels: [UInt8], width: Int, height: Int) -> [Double] {
        let pixelCount = width * height
        let thresholdLevel = Double(pixelCount) / 2000
        let average = averageColor(pixels: pixels, count: pixelCount)

        var hueShift = 0
        var newAverageRed = average.r
        while newAverageRed < 60 {
            let shifted = hueShiftRed(r: average.r, g: average.g, b: average.b, h: Double(hueShift))
            newAverageRed = shifted.r + shifted.g + shifted.b
            hueShift += 1
            if hueShift > 120 {
                newAverageRed = 60
            }
        }

        var redHistogram = [Int](repeating: 0, count: 256)
        var greenHistogram = [Int](repeating: 0, count: 256)
        var blueHistogram = [Int](repeating: 0, count: 256)

        for pixel in 0..<pixelCount {
            let index = pixel * 4
            let red = Double(pixels[index])
            let green = Int(pixels[index + 1])
            let blue = Int(pixels[index + 2])
            let shifted = hueShiftRed(r: red, g: Double(green), b: Double(blue), h: Double(hueShift))
            let shiftedRed = min(255, max(0, Int((shifted.r + shifted.g + shifted.b).rounded())))
            redHistogram[shiftedRed] += 1
            greenHistogram[green] += 1
            blueHistogram[blue] += 1
        }

        var redLevels = [0]
        var greenLevels = [0]
        var blueLevels = [0]
        for value in 0..<256 {
            if Double(redHistogram[value]) - thresholdLevel < 2 { redLevels.append(value) }
            if Double(greenHistogram[value]) - thresholdLevel < 2 { greenLevels.append(value) }
            if Double(blueHistogram[value]) - thresholdLevel < 2 { blueLevels.append(value) }
        }
        redLevels.append(255)
        greenLevels.append(255)
        blueLevels.append(255)

        let redRange = normalizingInterval(redLevels)
        let greenRange = normalizingInterval(greenLevels)
        let blueRange = normalizingInterval(blueLevels)
        let shiftedWhite = hueShiftRed(r: 1, g: 1, b: 1, h: Double(hueShift))

        let redGain = 256 / Double(redRange.high - redRange.low)
        let greenGain = 256 / Double(greenRange.high - greenRange.low)
        let blueGain = 256 / Double(blueRange.high - blueRange.low)

        return [
            shiftedWhite.r * redGain,
            shiftedWhite.g * redGain,
            shiftedWhite.b * redGain * 1.2,
            0,
            (-Double(redRange.low) / 256) * redGain,
            0,
            greenGain,
            0,
            0,
            (-Double(greenRange.low) / 256) * greenGain,
            0,
            0,
            blueGain,
            0,
            (-Double(blueRange.low) / 256) * blueGain,
            0,
            0,
            0,
            1,
            0,
        ]
    }

    private static func apply(_ matrix: [Double], to image: RGBAImage) -> RGBAImage {
        var output = image.pixels
        let count = image.pixelCount
        for pixel in 0..<count {
            let index = pixel * 4
            let red = Double(image.pixels[index])
            let green = Double(image.pixels[index + 1])
            let blue = Double(image.pixels[index + 2])
            output[index] = channel(
                matrix[0] * red + matrix[1] * green + matrix[2] * blue + matrix[4] * 255
            )
            output[index + 1] = channel(
                matrix[5] * red + matrix[6] * green + matrix[7] * blue + matrix[9] * 255
            )
            output[index + 2] = channel(
                matrix[10] * red + matrix[11] * green + matrix[12] * blue + matrix[14] * 255
            )
        }
        return RGBAImage(width: image.width, height: image.height, pixels: output)
    }

    private static func channel(_ value: Double) -> UInt8 {
        UInt8(min(max(value, 0), 255).rounded())
    }

    private static func averageColor(pixels: [UInt8], count: Int) -> (r: Double, g: Double, b: Double) {
        var red = 0.0
        var green = 0.0
        var blue = 0.0
        for pixel in 0..<count {
            let index = pixel * 4
            red += Double(pixels[index])
            green += Double(pixels[index + 1])
            blue += Double(pixels[index + 2])
        }
        let total = Double(count)
        return (red / total, green / total, blue / total)
    }

    private static func hueShiftRed(r: Double, g: Double, b: Double, h: Double) -> (r: Double, g: Double, b: Double) {
        let u = cos(h * .pi / 180)
        let w = sin(h * .pi / 180)
        return (
            (0.299 + 0.701 * u + 0.168 * w) * r,
            (0.587 - 0.587 * u + 0.33 * w) * g,
            (0.114 - 0.114 * u - 0.497 * w) * b
        )
    }

    private static func normalizingInterval(_ values: [Int]) -> (low: Int, high: Int) {
        var high = 255
        var low = 0
        var maxDistance = 0
        for index in 1..<values.count {
            let distance = values[index] - values[index - 1]
            if distance > maxDistance {
                maxDistance = distance
                high = values[index]
                low = values[index - 1]
            }
        }
        return (low, high)
    }
}
