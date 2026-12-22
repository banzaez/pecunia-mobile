import Flutter
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var privacyCoverView: UIView?
  private let scannerQueue = DispatchQueue(label: "com.banzaez.pecunia.scanner", qos: .userInitiated)

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "pecunia/shopping",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        self?.handleShoppingMethod(call: call, result: result)
      }
    }
    excludeDatabaseDirectoriesFromBackup()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func handleShoppingMethod(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "receipt" || call.method == "barcode" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let data = Self.extractImageData(from: call.arguments), !data.isEmpty else {
      result(
        FlutterError(
          code: "INVALID_ARGS",
          message: "Expected image bytes (Uint8List or Map with 'bytes')",
          details: nil
        )
      )
      return
    }
    let localeHint = (call.arguments as? [String: Any])?["locale"] as? String

    scannerQueue.async {
      guard let image = UIImage(data: data), let cgImage = image.cgImage else {
        DispatchQueue.main.async { result(nil) }
        return
      }
      let orientation = Self.cgOrientation(from: image.imageOrientation)
      let scanned: String?
      if call.method == "barcode" {
        scanned = Self.scanBarcode(cgImage: cgImage, orientation: orientation)
      } else {
        if #available(iOS 13.0, *) {
          scanned = Self.scanReceiptText(
            cgImage: cgImage,
            orientation: orientation,
            localeHint: localeHint
          )
        } else {
          DispatchQueue.main.async { result(FlutterMethodNotImplemented) }
          return
        }
      }
      DispatchQueue.main.async { result(scanned) }
    }
  }

  private static func extractImageData(from arguments: Any?) -> Data? {
    if let typed = arguments as? FlutterStandardTypedData {
      return typed.data
    }
    if let map = arguments as? [String: Any],
       let typed = map["bytes"] as? FlutterStandardTypedData {
      return typed.data
    }
    return nil
  }

  private static func cgOrientation(from orientation: UIImage.Orientation) -> CGImagePropertyOrientation {
    switch orientation {
    case .up: return .up
    case .down: return .down
    case .left: return .left
    case .right: return .right
    case .upMirrored: return .upMirrored
    case .downMirrored: return .downMirrored
    case .leftMirrored: return .leftMirrored
    case .rightMirrored: return .rightMirrored
    @unknown default: return .up
    }
  }

  private static func scanBarcode(
    cgImage: CGImage,
    orientation: CGImagePropertyOrientation
  ) -> String? {
    let request = VNDetectBarcodesRequest()
    request.symbologies = [.ean8, .ean13, .upce, .code128]
    let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])
    do {
      try handler.perform([request])
    } catch {
      return nil
    }
    return request.results?.compactMap { $0.payloadStringValue }.first
  }

  @available(iOS 13.0, *)
  private static func scanReceiptText(
    cgImage: CGImage,
    orientation: CGImagePropertyOrientation,
    localeHint: String?
  ) -> String? {
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true
    var languages = ["en-US", "ru-RU", "uk-UA"]
    if let hint = localeHint, !hint.isEmpty {
      let normalized = hint.replacingOccurrences(of: "_", with: "-")
      if !languages.contains(normalized) {
        languages.insert(normalized, at: 0)
      }
    }
    request.recognitionLanguages = languages
    let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])
    do {
      try handler.perform([request])
    } catch {
      return nil
    }
    let lines = request.results?.compactMap { $0.topCandidates(1).first?.string } ?? []
    let joined = lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
    return joined.isEmpty ? nil : joined
  }

  override func applicationWillResignActive(_ application: UIApplication) {
    super.applicationWillResignActive(application)
    showPrivacyCover()
  }

  override func applicationDidBecomeActive(_ application: UIApplication) {
    super.applicationDidBecomeActive(application)
    hidePrivacyCover()
  }

  private func excludeDatabaseDirectoriesFromBackup() {
    let fm = FileManager.default
    let candidates = [
      fm.urls(for: .documentDirectory, in: .userDomainMask).first,
      fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first,
    ].compactMap { $0 }

    for dir in candidates {
      var url = dir
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      try? url.setResourceValues(values)
    }
  }

  private func showPrivacyCover() {
    guard privacyCoverView == nil,
          let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }) else {
      return
    }
    let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
    blur.frame = window.bounds
    blur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    window.addSubview(blur)
    privacyCoverView = blur
  }

  private func hidePrivacyCover() {
    privacyCoverView?.removeFromSuperview()
    privacyCoverView = nil
  }
}
