import Foundation
import Vision
import AppKit

// Usage: ocr <lang> <image>...  → prints "file\tminY\tminX\ttext" per line (top-down)
let args = CommandLine.arguments
let langs = args[1].split(separator: ",").map(String.init)
for path in args.dropFirst(2) {
    guard let img = NSImage(contentsOfFile: path),
          let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else { continue }
    let req = VNRecognizeTextRequest()
    req.recognitionLevel = .accurate
    req.recognitionLanguages = langs
    req.usesLanguageCorrection = true
    try? VNImageRequestHandler(cgImage: cg).perform([req])
    let obs = (req.results ?? []).sorted { $0.boundingBox.maxY > $1.boundingBox.maxY }
    for o in obs {
        guard let t = o.topCandidates(1).first?.string else { continue }
        let b = o.boundingBox
        print("\((path as NSString).lastPathComponent)\t\(String(format: "%.3f", 1 - b.maxY))\t\(String(format: "%.3f", b.minX))\t\(String(format: "%.3f", b.maxX))\t\(t)")
    }
}
