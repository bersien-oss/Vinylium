import Foundation
import UIKit
import AVFoundation
import MediaPlayer
import Capacitor

/// Handy-Lautstärke lesen und einstellen – gilt für Lautsprecher, Kopfhörer, Bluetooth und AirPlay (HomePod).
@objc(InylVolumePlugin)
public class InylVolumePlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "InylVolumePlugin"
    public let jsName = "InylVolume"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "getVolume", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "setVolume", returnType: CAPPluginReturnPromise)
    ]

    private var volumeObserver: NSKeyValueObservation?
    private var volumeView: MPVolumeView?

    override public func load() {
        let session = AVAudioSession.sharedInstance()
        // „ambient“ + mischen: iNyl spielt selbst nichts und unterbricht Spotify/Apple Music nicht
        try? session.setCategory(.ambient, options: [.mixWithOthers])
        try? session.setActive(true)
        volumeObserver = session.observe(\.outputVolume, options: [.new]) { [weak self] _, _ in
            guard let self = self else { return }
            self.notifyListeners("volumeChange", data: self.info())
        }
        NotificationCenter.default.addObserver(self, selector: #selector(routeChanged(_:)),
                                               name: AVAudioSession.routeChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(becameActive(_:)),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
        DispatchQueue.main.async { self.makeVolumeView() }
    }

    @objc private func routeChanged(_ note: Notification) {
        notifyListeners("volumeChange", data: info())
    }

    @objc private func becameActive(_ note: Notification) {
        try? AVAudioSession.sharedInstance().setActive(true)
        notifyListeners("volumeChange", data: info())
    }

    private func info() -> [String: Any] {
        let session = AVAudioSession.sharedInstance()
        let out = session.currentRoute.outputs.first
        return [
            "value": Double(session.outputVolume),
            "route": out?.portName ?? "",
            "port": out?.portType.rawValue ?? ""
        ]
    }

    /// Unsichtbarer Systemregler: nur darüber darf eine App die Lautstärke setzen.
    private func makeVolumeView() {
        guard volumeView == nil, let host = bridge?.viewController?.view else { return }
        let view = MPVolumeView(frame: CGRect(x: -3000, y: -3000, width: 40, height: 40))
        view.alpha = 0.01
        view.isUserInteractionEnabled = false
        host.addSubview(view)
        volumeView = view
    }

    @objc func getVolume(_ call: CAPPluginCall) {
        call.resolve(info())
    }

    @objc func setVolume(_ call: CAPPluginCall) {
        let value = Float(max(0.0, min(1.0, call.getDouble("value") ?? 0.5)))
        DispatchQueue.main.async {
            self.makeVolumeView()
            guard let slider = self.volumeView?.subviews.compactMap({ $0 as? UISlider }).first else {
                call.reject("Lautstärke nicht verfügbar")
                return
            }
            slider.setValue(value, animated: false)
            slider.sendActions(for: .valueChanged)
            call.resolve(["value": Double(value)])
        }
    }
}
