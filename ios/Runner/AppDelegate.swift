import Flutter
import UIKit
import UserNotifications
import CoreNFC
import CryptoKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let nfc = MoneyFlowNfcReader()
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "MoneyFlowNFC") else { return }
    let channel = FlutterMethodChannel(name: "moneyflow/nfc", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(FlutterError(code: "UNAVAILABLE", message: nil, details: nil)); return
      }
      switch call.method {
      case "status": result(self.nfc.available ? "available" : "unsupported")
      case "scan":
        let english = (call.arguments as? [String: Any])?["english"] as? Bool ?? false
        self.nfc.scan(english: english, result: result)
      case "cancel": self.nfc.cancel(); result(nil)
      default: result(FlutterMethodNotImplemented)
      }
    }
  }
}

 
/// Foreground NFC tag identification. No proprietary APDUs or card writes.
private final class MoneyFlowNfcReader: NSObject, NFCTagReaderSessionDelegate {
  private var session: NFCTagReaderSession?
  private var pending: FlutterResult?
  private var english = false
  var available: Bool { NFCTagReaderSession.readingAvailable }

  func scan(english: Bool, result: @escaping FlutterResult) {
    guard available else {
      result(FlutterError(code: "UNAVAILABLE", message: nil, details: nil)); return
    }
    guard pending == nil && session == nil else {
      result(FlutterError(code: "BUSY", message: nil, details: nil)); return
    }
    guard let reader = NFCTagReaderSession(pollingOption: [.iso14443],
      delegate: self, queue: DispatchQueue.main) else {
      result(FlutterError(code: "SCAN_FAILED", message: nil, details: nil)); return
    }
    self.english = english
    pending = result
    session = reader
    reader.alertMessage = english ? "Hold one card near the top of your iPhone."
      : "Dekatkan satu kartu ke bagian atas iPhone."
    reader.begin()
  }

  func cancel() {
    guard pending != nil else { return }
    finish(error: "CANCELLED")
  }
  func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {}

  func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: Error) {
    guard self.session === session else { return }
    let reply = pending
    pending = nil
    self.session = nil
    let code: String
    if let nfcError = error as? NFCReaderError {
      switch nfcError.code {
      case .readerSessionInvalidationErrorUserCanceled: code = "CANCELLED"
      case .readerSessionInvalidationErrorSessionTimeout: code = "TIMEOUT"
      default: code = "SCAN_FAILED"
      }
    } else {
      code = "SCAN_FAILED"
    }
    reply?(FlutterError(code: code, message: nil, details: nil))
  }

  func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
    guard self.session === session, pending != nil else { return }
    guard tags.count == 1, let tag = tags.first else {
      session.alertMessage = english ? "Use only one card." : "Tempelkan satu kartu saja."
      session.restartPolling()
      return
    }
    let identifier: Data
    switch tag {
    case .miFare(let card): identifier = card.identifier
    case .iso7816(let card): identifier = card.identifier
    default: finish(error: "UNKNOWN_TAG"); return
    }
    guard !identifier.isEmpty else { finish(error: "UNKNOWN_TAG"); return }
    let fingerprint = SHA256.hash(data: identifier).map { String(format: "%02x", $0) }.joined()
    session.alertMessage = english ? "Tag identified." : "Tag berhasil dikenali."
    finish(value: fingerprint)
  }

  private func finish(value: String? = nil, error: String? = nil) {
    guard let reply = pending else { return }
    pending = nil
    let reader = session
    session = nil
    reader?.invalidate()
    if let error = error {
      reply(FlutterError(code: error, message: nil, details: nil))
    } else {
      reply(value)
    }
  }
}
