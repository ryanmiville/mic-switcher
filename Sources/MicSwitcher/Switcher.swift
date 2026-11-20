import CoreAudio
import Foundation

struct PriorityEntry: Codable, Identifiable, Equatable {
    var uid: String
    var name: String
    var id: String { uid }
}

/// Keeps the default input set to the highest-priority connected device.
///
/// Rules:
/// - When a device is plugged in or unplugged, switch to the top connected device in `priority`.
/// - If macOS itself changes the input shortly after a plug event (it does this for AirPods),
///   switch back.
/// - Any other input change is treated as a manual pick and left alone until the next plug event.
final class Switcher: ObservableObject {
    @Published var priority: [PriorityEntry] { didSet { save() } }
    @Published var autoSwitch: Bool { didSet { defaults.set(autoSwitch, forKey: Keys.autoSwitch); if autoSwitch { apply() } } }
    @Published private(set) var connected: [AudioDevice] = []
    @Published private(set) var currentID: AudioDeviceID = 0

    /// How long after a plug event an input change is still blamed on macOS rather than the user.
    private let systemSwitchWindow: TimeInterval = 3
    private var lastDeviceChange = Date.distantPast
    private let defaults = UserDefaults.standard

    private enum Keys {
        static let priority = "priority"
        static let autoSwitch = "autoSwitch"
    }

    init() {
        if let data = defaults.data(forKey: Keys.priority),
           let saved = try? JSONDecoder().decode([PriorityEntry].self, from: data) {
            priority = saved
        } else {
            priority = []
        }
        autoSwitch = defaults.object(forKey: Keys.autoSwitch) as? Bool ?? true

        refresh()
        if priority.isEmpty { seedPriority() }
        mergeNewDevices()
        apply()

        Audio.listen(kAudioHardwarePropertyDevices) { [weak self] in self?.devicesChanged() }
        Audio.listen(kAudioHardwarePropertyDefaultInputDevice) { [weak self] in self?.defaultInputChanged() }
    }

    var connectedByPriority: [AudioDevice] {
        let rank = Dictionary(uniqueKeysWithValues: priority.enumerated().map { ($1.uid, $0) })
        return connected.sorted { (rank[$0.uid] ?? .max) < (rank[$1.uid] ?? .max) }
    }

    var current: AudioDevice? { connected.first { $0.id == currentID } }

    func isConnected(_ entry: PriorityEntry) -> Bool { connected.contains { $0.uid == entry.uid } }

    /// Manual pick from the menu. Left alone until the next plug event.
    func select(_ device: AudioDevice) {
        Audio.setDefaultInput(device.id)
    }

    func apply() {
        guard autoSwitch else { return }
        refresh()
        let target = priority.lazy.compactMap { entry in self.connected.first { $0.uid == entry.uid } }.first
        if let target, target.id != currentID {
            Audio.setDefaultInput(target.id)
            currentID = target.id
        }
    }

    // MARK: - Events

    private func devicesChanged() {
        lastDeviceChange = Date()
        refresh()
        mergeNewDevices()
        apply()
        // Some devices aren't ready the instant they appear; try once more.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in self?.apply() }
    }

    private func defaultInputChanged() {
        refresh()
        if Date().timeIntervalSince(lastDeviceChange) < systemSwitchWindow {
            apply()
        }
    }

    // MARK: - State

    private func refresh() {
        connected = Audio.inputDevices()
        currentID = Audio.defaultInputID
    }

    /// First run: current input first, then the built-in mic, then everything else.
    private func seedPriority() {
        let ordered = connected.sorted { a, b in
            func score(_ d: AudioDevice) -> Int { d.id == currentID ? 0 : d.isBuiltIn ? 1 : 2 }
            return score(a) < score(b)
        }
        priority = ordered.map { PriorityEntry(uid: $0.uid, name: $0.name) }
    }

    /// Newly seen devices go to the bottom; known devices get their name refreshed.
    private func mergeNewDevices() {
        var updated = priority
        for device in connected {
            if let i = updated.firstIndex(where: { $0.uid == device.uid }) {
                updated[i].name = device.name
            } else {
                updated.append(PriorityEntry(uid: device.uid, name: device.name))
            }
        }
        if updated != priority { priority = updated }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(priority) {
            defaults.set(data, forKey: Keys.priority)
        }
    }
}
