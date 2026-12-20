import AVFoundation
import UIKit

/// The app's own camera screen for a TV's pairing QR (the `scanCode` call of
/// the `prayer_tv/platform` channel). It reads the first QR it sees and closes;
/// the ✕ button closes it without one. `done` is called exactly once with
/// "found" (and the text), "cancelled" or "unavailable" (no camera, or the
/// camera permission was refused).
final class QrScannerController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
  private let session = AVCaptureSession()
  private var done: ((String, String?) -> Void)?

  /// Asks for the camera when needed, then shows the scanner over `host`.
  static func present(over host: UIViewController?, done: @escaping (String, String?) -> Void) {
    guard let host else {
      done("unavailable", nil)
      return
    }
    AVCaptureDevice.requestAccess(for: .video) { granted in
      DispatchQueue.main.async {
        guard granted, AVCaptureDevice.default(for: .video) != nil else {
          done("unavailable", nil)
          return
        }
        let scanner = QrScannerController()
        scanner.done = done
        scanner.modalPresentationStyle = .fullScreen
        host.present(scanner, animated: true)
      }
    }
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .black
    guard let camera = AVCaptureDevice.default(for: .video),
      let input = try? AVCaptureDeviceInput(device: camera),
      session.canAddInput(input)
    else {
      finish("unavailable", nil)
      return
    }
    session.addInput(input)
    let output = AVCaptureMetadataOutput()
    guard session.canAddOutput(output) else {
      finish("unavailable", nil)
      return
    }
    session.addOutput(output)
    output.setMetadataObjectsDelegate(self, queue: .main)
    output.metadataObjectTypes = [.qr]

    let preview = AVCaptureVideoPreviewLayer(session: session)
    preview.videoGravity = .resizeAspectFill
    preview.frame = view.layer.bounds
    view.layer.addSublayer(preview)

    let frame = UIView()
    frame.layer.borderColor = UIColor(red: 0.91, green: 0.72, blue: 0.32, alpha: 1).cgColor
    frame.layer.borderWidth = 3
    frame.layer.cornerRadius = 16
    frame.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(frame)

    let close = UIButton(type: .system)
    close.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
    close.tintColor = .white
    close.contentVerticalAlignment = .fill
    close.contentHorizontalAlignment = .fill
    close.translatesAutoresizingMaskIntoConstraints = false
    close.addTarget(self, action: #selector(cancel), for: .touchUpInside)
    view.addSubview(close)

    NSLayoutConstraint.activate([
      frame.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      frame.centerYAnchor.constraint(equalTo: view.centerYAnchor),
      frame.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.7),
      frame.heightAnchor.constraint(equalTo: frame.widthAnchor),
      close.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
      close.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
      close.widthAnchor.constraint(equalToConstant: 44),
      close.heightAnchor.constraint(equalToConstant: 44),
    ])
    DispatchQueue.global(qos: .userInitiated).async { [session] in session.startRunning() }
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    view.layer.sublayers?.compactMap { $0 as? AVCaptureVideoPreviewLayer }.forEach {
      $0.frame = view.layer.bounds
    }
  }

  func metadataOutput(
    _ output: AVCaptureMetadataOutput,
    didOutput metadataObjects: [AVMetadataObject],
    from connection: AVCaptureConnection
  ) {
    guard let code = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
      let text = code.stringValue, !text.isEmpty
    else { return }
    finish("found", text)
  }

  @objc private func cancel() {
    finish("cancelled", nil)
  }

  private func finish(_ result: String, _ text: String?) {
    guard let done else { return }
    self.done = nil
    let session = self.session
    DispatchQueue.global(qos: .userInitiated).async { session.stopRunning() }
    if presentingViewController != nil {
      dismiss(animated: true) { done(result, text) }
    } else {
      done(result, text)
    }
  }
}
