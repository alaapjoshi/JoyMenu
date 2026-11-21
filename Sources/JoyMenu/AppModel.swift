/// Menu state: which tiles exist, which is selected, which screen is showing, and what inputs do.
import AppKit
import JoyMenuCore

struct Tile: Identifiable {
    let id: String
    let name: String
    let icon: NSImage
    let url: URL?  // nil = the built-in Controllers tile
}

@MainActor final class AppModel: ObservableObject {
    enum Screen { case home, controllers }

    @Published var tiles: [Tile] = []
    @Published var selected = 0
    @Published var screen = Screen.home
    let hub = ControllerHub()
    let pairer = BluetoothPairer()
    var setVisible: (Bool) -> Void = { _ in }
    private(set) var isVisible = false

    init() {
        hub.onInput = { [weak self] in self?.handle($0) }
    }

    func show() {
        tiles = loadTiles()
        selected = min(selected, tiles.count - 1)
        screen = .home
        isVisible = true
        setVisible(true)
    }

    func hide() {
        pairer.stopScan()
        isVisible = false
        setVisible(false)
    }

    func handle(_ input: MenuInput) {
        if input == .home { return isVisible ? hide() : show() }
        guard isVisible else { return }
        switch (screen, input) {
        case (.home, .left): selected = move(selected, .left, count: tiles.count)
        case (.home, .right): selected = move(selected, .right, count: tiles.count)
        case (.home, .a): open(tiles[selected])
        case (.home, .b): hide()
        case (.controllers, .a): pairer.isScanning ? pairer.stopScan() : pairer.startScan()
        case (.controllers, .b): pairer.stopScan(); screen = .home
        default: break
        }
    }

    func open(_ tile: Tile) {
        guard let url = tile.url else { screen = .controllers; pairer.startScan(); return }
        NSWorkspace.shared.openApplication(at: url, configuration: .init())
        hide()
    }

    // MARK: Favorites file

    /// ~/Library/Application Support/JoyMenu/apps.json — a JSON array of app paths, in tile order.
    static let configURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("JoyMenu/apps.json")

    static let defaultApps = ["/Applications/Steam.app", "/System/Applications/Games.app", "/Applications/Safari.app",
                              "/System/Applications/App Store.app", "/System/Applications/System Settings.app"]

    /// Writes the default favorites so the file exists to be edited.
    static func seedConfigIfMissing() {
        guard !FileManager.default.fileExists(atPath: configURL.path) else { return }
        try? FileManager.default.createDirectory(at: configURL.deletingLastPathComponent(),
                                                 withIntermediateDirectories: true)
        try? JSONEncoder().encode(defaultApps).write(to: configURL)
    }

    private func loadTiles() -> [Tile] {
        Self.seedConfigIfMissing()
        let paths = (try? JSONDecoder().decode([String].self, from: Data(contentsOf: Self.configURL)))
            ?? Self.defaultApps  // unreadable/invalid JSON: fall back rather than show an empty menu
        let apps = paths.filter { FileManager.default.fileExists(atPath: $0) }.map { path in
            let url = URL(fileURLWithPath: path)
            return Tile(id: path, name: url.deletingPathExtension().lastPathComponent,
                        icon: NSWorkspace.shared.icon(forFile: path), url: url)
        }
        let controllers = Tile(id: "controllers", name: "Controllers",
                               icon: NSImage(systemSymbolName: "gamecontroller.fill", accessibilityDescription: nil)!,
                               url: nil)
        return apps + [controllers]
    }
}
