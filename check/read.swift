// Reads the codes that `codes.blood` prints with the decoder of macOS: read < CODES.
import CoreImage
import Foundation

let quiet = 4, scale = 6
let detector = CIDetector(ofType: CIDetectorTypeQRCode, context: nil, options: [CIDetectorAccuracy: CIDetectorAccuracyHigh])!

func read(_ rows: [[UInt8]]) -> String? {
    let side = (rows.count + 2 * quiet) * scale
    var gray = [UInt8](repeating: 255, count: side * side)
    for y in 0..<rows.count * scale {
        for x in 0..<rows.count * scale where rows[y / scale][x / scale] == 49 {
            gray[(y + quiet * scale) * side + x + quiet * scale] = 0
        }
    }
    let provider = CGDataProvider(data: Data(gray) as CFData)!
    let image = CGImage(width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: side,
        space: CGColorSpaceCreateDeviceGray(), bitmapInfo: [], provider: provider, decode: nil, shouldInterpolate: false,
        intent: .defaultIntent)!
    return (detector.features(in: CIImage(cgImage: image)).first as? CIQRCodeFeature)?.messageString
}

let lines = String(decoding: FileHandle.standardInput.readDataToEndOfFile(), as: UTF8.self).components(separatedBy: "\n")
var at = 0, good = 0, bad = 0
var sides: [Int: Int] = [:]
while at < lines.count, !lines[at].isEmpty {
    let head = lines[at].split(separator: " ", maxSplits: 2, omittingEmptySubsequences: false)
    guard head.count == 3, head[0] == "=", let side = Int(head[1]) else { print("no code: \(lines[at])"); exit(1) }
    var rows = lines[at + 1..<at + 1 + side].map { Array($0.utf8) }
    at += 1 + side
    if read(rows) == String(head[2]) { good += 1; sides[side, default: 0] += 1 } else { bad += 1; print("wrong: side \(side): \(head[2])") }
    if at >= lines.count || lines[at].isEmpty {
        // Without the upper left mark nothing may be read, or this check says nothing.
        for r in 0..<8 { for c in 0..<8 { rows[r][c] = 48 } }
        if read(rows) != nil { print("the check reads a broken code"); bad += 1 }
    }
}
print("\(good) read, \(bad) wrong, sizes \(sides.sorted { $0.key < $1.key }.map { "\($0.key): \($0.value)" }.joined(separator: ", "))")
exit(bad == 0 && sides.count == 10 ? 0 : 1)
