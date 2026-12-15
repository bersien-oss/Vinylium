import Foundation
import MusicKit
import Capacitor

/// Apple Music über MusicKit: anmelden, Alben suchen, abspielen und steuern.
/// Gespielt wird in der Musik-App (SystemMusicPlayer) – läuft also weiter, wenn iNyl geschlossen ist.
@objc(InylAppleMusicPlugin)
public class InylAppleMusicPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "InylAppleMusicPlugin"
    public let jsName = "InylAppleMusic"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "status", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "authorize", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "searchAlbums", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "albumTracks", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "playAlbum", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "play", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "pause", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "next", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "previous", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "seek", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "nowPlaying", returnType: CAPPluginReturnPromise)
    ]

    private func statusText(_ s: MusicAuthorization.Status) -> String {
        switch s {
        case .authorized: return "authorized"
        case .denied: return "denied"
        case .restricted: return "restricted"
        case .notDetermined: return "notDetermined"
        @unknown default: return "unknown"
        }
    }

    private func run(_ call: CAPPluginCall, _ work: @escaping () async throws -> [String: Any]) {
        Task { @MainActor in
            do { call.resolve(try await work()) } catch { call.reject(error.localizedDescription) }
        }
    }

    private func albumDict(_ a: Album) -> [String: Any] {
        var d: [String: Any] = ["id": a.id.rawValue, "title": a.title, "artist": a.artistName]
        if let date = a.releaseDate { d["year"] = Calendar.current.component(.year, from: date) }
        if let url = a.artwork?.url(width: 600, height: 600) { d["artwork"] = url.absoluteString }
        d["tracks"] = a.trackCount
        return d
    }

    @objc func status(_ call: CAPPluginCall) {
        run(call) {
            let auth = MusicAuthorization.currentStatus
            var canPlay = false
            if auth == .authorized, let sub = try? await MusicSubscription.current { canPlay = sub.canPlayCatalogContent }
            return ["status": self.statusText(auth), "canPlay": canPlay]
        }
    }

    @objc func authorize(_ call: CAPPluginCall) {
        run(call) {
            let auth = await MusicAuthorization.request()
            var canPlay = false
            if auth == .authorized, let sub = try? await MusicSubscription.current { canPlay = sub.canPlayCatalogContent }
            return ["status": self.statusText(auth), "canPlay": canPlay]
        }
    }

    @objc func searchAlbums(_ call: CAPPluginCall) {
        let term = call.getString("term") ?? ""
        let limit = call.getInt("limit") ?? 8
        run(call) {
            var req = MusicCatalogSearchRequest(term: term, types: [Album.self])
            req.limit = max(1, min(25, limit))
            let res = try await req.response()
            return ["albums": res.albums.map { self.albumDict($0) }]
        }
    }

    private func album(_ id: String) async throws -> Album {
        let req = MusicCatalogResourceRequest<Album>(matching: \.id, equalTo: MusicItemID(id))
        guard let a = try await req.response().items.first else {
            throw NSError(domain: "iNyl", code: 404, userInfo: [NSLocalizedDescriptionKey: "Album nicht gefunden"])
        }
        return a
    }

    @objc func albumTracks(_ call: CAPPluginCall) {
        let id = call.getString("id") ?? ""
        run(call) {
            let a = try await self.album(id).with([.tracks])
            var list: [[String: Any]] = []
            for t in a.tracks ?? [] {
                var d: [String: Any] = ["title": t.title]
                if case .song(let s) = t {
                    if let n = s.trackNumber { d["number"] = n }
                    if let disc = s.discNumber { d["disc"] = disc }
                    if let dur = s.duration { d["ms"] = Int(dur * 1000) }
                }
                list.append(d)
            }
            return ["album": self.albumDict(a), "tracks": list]
        }
    }

    @objc func playAlbum(_ call: CAPPluginCall) {
        let id = call.getString("id") ?? ""
        let index = call.getInt("track") ?? 0
        run(call) {
            let player = SystemMusicPlayer.shared
            if index > 0 {
                let a = try await self.album(id).with([.tracks])
                let tracks = a.tracks ?? []
                if index < tracks.count {
                    player.queue = MusicPlayer.Queue(for: tracks, startingAt: tracks[index])
                } else {
                    player.queue = MusicPlayer.Queue(for: [a])
                }
            } else {
                player.queue = MusicPlayer.Queue(for: [try await self.album(id)])
            }
            try await player.play()
            return [:]
        }
    }

    @objc func play(_ call: CAPPluginCall) { run(call) { try await SystemMusicPlayer.shared.play(); return [:] } }
    @objc func pause(_ call: CAPPluginCall) { run(call) { SystemMusicPlayer.shared.pause(); return [:] } }
    @objc func next(_ call: CAPPluginCall) { run(call) { try await SystemMusicPlayer.shared.skipToNextEntry(); return [:] } }
    @objc func previous(_ call: CAPPluginCall) { run(call) { try await SystemMusicPlayer.shared.skipToPreviousEntry(); return [:] } }

    @objc func seek(_ call: CAPPluginCall) {
        let ms = call.getDouble("ms") ?? 0
        run(call) { SystemMusicPlayer.shared.playbackTime = ms / 1000.0; return [:] }
    }

    @objc func nowPlaying(_ call: CAPPluginCall) {
        run(call) {
            let player = SystemMusicPlayer.shared
            guard let entry = player.queue.currentEntry else { return ["playing": false] }
            var d: [String: Any] = [
                "playing": player.state.playbackStatus == .playing,
                "title": entry.title,
                "artist": entry.subtitle ?? "",
                "ms": Int(player.playbackTime * 1000)
            ]
            if let url = entry.artwork?.url(width: 600, height: 600) { d["artwork"] = url.absoluteString }
            if let item = entry.item, case .song(let s) = item {
                d["id"] = s.id.rawValue
                if let dur = s.duration { d["duration"] = Int(dur * 1000) }
                if let al = s.albumTitle { d["album"] = al }
                if let n = s.trackNumber { d["number"] = n }
            }
            return d
        }
    }
}
