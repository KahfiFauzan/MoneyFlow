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
      case "readBalance":
        let args = call.arguments as? [String: Any]
        guard args?["issuer"] as? String == "Mandiri e-money" else {
          result(FlutterError(code: "BALANCE_UNSUPPORTED", message: nil, details: nil)); return
        }
        self.nfc.scan(english: args?["english"] as? Bool ?? false, readBalance: true, result: result)
      case "cancel": self.nfc.cancel(); result(nil)
      default: result(FlutterMethodNotImplemented)
      }
    }
  }
}

 
/// Foreground NFC identification and experimental read-only balance queries.
private final class MoneyFlowNfcReader: NSObject, NFCTagReaderSessionDelegate {
  private var session: NFCTagReaderSession?
  private var pending: FlutterResult?
  private var english = false
  private var readBalance = false
  var available: Bool { NFCTagReaderSession.readingAvailable }

  func scan(english: Bool, readBalance: Bool = false, result: @escaping FlutterResult) {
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
    self.readBalance = readBalance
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
      case .readerErrorSecurityViolation: code = "NFC_PERMISSION"
      case .readerTransceiveErrorTagConnectionLost, .readerTransceiveErrorTagNotConnected: code = "TAG_LOST"
      case .readerTransceiveErrorRetryExceeded: code = "NFC_IO"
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
    if !readBalance {
      session.alertMessage = english ? "Tag identified." : "Tag berhasil dikenali."
      finish(value: fingerprint)
      return
    }
    session.connect(to: tag) { [weak self] error in
      guard let self = self, self.session === session, self.pending != nil else { return }
      if let error = error { self.finish(error: self.readErrorCode(error)); return }
      self.readMandiriBalance(tag, in: session, fingerprint: fingerprint)
    }
  }

  private func readErrorCode(_ error: Error) -> String {
    guard let nfcError = error as? NFCReaderError else { return "NFC_IO" }
    switch nfcError.code {
    case .readerErrorSecurityViolation: return "NFC_PERMISSION"
    case .readerTransceiveErrorTagConnectionLost, .readerTransceiveErrorTagNotConnected: return "TAG_LOST"
    default: return "NFC_IO"
    }
  }

  // Only a compatible selection and read-only balance query. No card writes.
  private func readMandiriBalance(_ tag: NFCTag, in reader: NFCTagReaderSession, fingerprint: String) {
    typealias Response = (Data, UInt8, UInt8, Error?) -> Void
    let send: (NFCISO7816APDU, @escaping Response) -> Void
    switch tag {
    case .iso7816(let card):
      send = { command, reply in card.sendCommand(apdu: command, completionHandler: reply) }
    case .miFare(let card):
      guard card.mifareFamily == .plus || card.mifareFamily == .desfire else {
        finish(error: "BALANCE_UNSUPPORTED"); return
      }
      send = { command, reply in card.sendMiFareISO7816Command(command, completionHandler: reply) }
    default:
      finish(error: "BALANCE_UNSUPPORTED"); return
    }
    guard let select = NFCISO7816APDU(data: Data([0, 0xA4, 4, 0, 8, 0, 0, 0, 0, 0, 0, 0, 1])),
          let balance = NFCISO7816APDU(data: Data([0, 0xB5, 0, 0, 10])) else {
      finish(error: "BALANCE_UNSUPPORTED"); return
    }
    send(select) { [weak self] _, sw1, sw2, error in
      guard let self = self, self.session === reader, self.pending != nil else { return }
      if let error = error { self.finish(error: self.readErrorCode(error)); return }
      guard sw1 == 0x90 && sw2 == 0 else {
        self.finish(error: "BALANCE_UNSUPPORTED"); return
      }
      send(balance) { [weak self] data, sw1, sw2, error in
        guard let self = self, self.session === reader, self.pending != nil else { return }
        if let error = error { self.finish(error: self.readErrorCode(error)); return }
        guard sw1 == 0x90 && sw2 == 0 && data.count == 10 else {
          self.finish(error: "BALANCE_UNSUPPORTED"); return
        }
        let bytes = Array(data.prefix(4))
        let amount = Int(bytes[0]) | (Int(bytes[1]) << 8) | (Int(bytes[2]) << 16) | (Int(bytes[3]) << 24)
        guard (0...2000000).contains(amount) else { self.finish(error: "BALANCE_UNSUPPORTED"); return }
        reader.alertMessage = self.english ? "Balance read." : "Saldo berhasil dibaca."
        self.finish(value: ["issuer": "Mandiri e-money", "balance": amount, "fingerprint": fingerprint])
      }
    }
  }

  private func finish(value: Any? = nil, error: String? = nil) {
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
