/// The Switch-style full-screen menu: a row of big rounded tiles, plus the Controllers screen.
import SwiftUI

struct MenuView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        ZStack {
            Color(white: 0.93).ignoresSafeArea()
            switch model.screen {
            case .home: home
            case .controllers: ControllersView(hub: model.hub, pairer: model.pairer)
            }
        }
        .foregroundStyle(.black)
        .onExitCommand { model.screen == .home ? model.hide() : model.handle(.b) }
    }

    private var home: some View {
        VStack(spacing: 0) {
            HStack {
                Text(Date.now, style: .time).font(.system(size: 22, weight: .medium))
                Spacer()
                ForEach(model.hub.controllers) { c in
                    Image(systemName: "gamecontroller").help(c.name)
                }
            }
            .padding(.horizontal, 60).padding(.top, 40)
            Spacer()
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 18) {
                        ForEach(Array(model.tiles.enumerated()), id: \.element.id) { i, tile in
                            TileView(tile: tile, isSelected: i == model.selected)
                                .id(i)
                                .onTapGesture { model.selected = i; model.open(tile) }
                        }
                    }
                    .padding(.horizontal, 60).padding(.vertical, 20)
                }
                .onChange(of: model.selected) { _, i in withAnimation { proxy.scrollTo(i, anchor: .center) } }
            }
            Text(model.tiles.indices.contains(model.selected) ? model.tiles[model.selected].name : "")
                .font(.system(size: 26, weight: .semibold)).padding(.top, 8)
            Spacer()
            Divider()
            HStack(spacing: 28) {
                Spacer()
                Label("Open", systemImage: "a.circle.fill")
                Label("Close", systemImage: "b.circle.fill")
                Label("Move", systemImage: "dpad.left.filled")
            }
            .font(.system(size: 17)).padding(.horizontal, 60).padding(.vertical, 22)
        }
    }
}

struct TileView: View {
    let tile: Tile
    let isSelected: Bool

    var body: some View {
        Image(nsImage: tile.icon)
            .resizable().scaledToFit()
            .padding(tile.url == nil ? 70 : 40)
            .frame(width: 256, height: 256)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(isSelected ? Color.cyan : .clear, lineWidth: 5).padding(-6))
            .scaleEffect(isSelected ? 1.04 : 1)
            .animation(.easeOut(duration: 0.12), value: isSelected)
            .accessibilityLabel(tile.name)
    }
}

struct ControllersView: View {
    @ObservedObject var hub: ControllerHub
    @ObservedObject var pairer: BluetoothPairer

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Controllers").font(.system(size: 36, weight: .bold))
            Text("Connected").font(.title2.bold())
            if hub.controllers.isEmpty { Text("None yet").foregroundStyle(.secondary) }
            ForEach(hub.controllers) { c in
                HStack {
                    Image(systemName: "gamecontroller.fill")
                    Text(c.name)
                    if let b = c.battery { Text("\(Int(b * 100))%").foregroundStyle(.secondary) }
                }.font(.title3)
            }
            Text("Nearby").font(.title2.bold()).padding(.top, 12)
            Text(pairer.status).foregroundStyle(.secondary)
            ForEach(pairer.devices) { d in
                HStack {
                    Text(d.name).font(.title3)
                    Spacer()
                    if d.isPaired { Text("Paired").foregroundStyle(.green) }
                    else { Button("Pair") { pairer.pair(d) } }
                }
            }
            Spacer()
            HStack(spacing: 28) {
                Spacer()
                Label(pairer.isScanning ? "Stop searching" : "Search", systemImage: "a.circle.fill")
                Label("Back", systemImage: "b.circle.fill")
            }.font(.system(size: 17))
        }
        .padding(60)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
