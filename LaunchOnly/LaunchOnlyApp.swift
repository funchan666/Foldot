import SwiftUI

@main
struct LaunchOnlyApp: App {
    var body: some Scene {
        WindowGroup {
            LaunchScreen()
        }
    }
}

private struct LaunchScreen: View {
    private let markSize = CGSize(width: 112, height: 112)

    var body: some View {
        GeometryReader { proxy in
            let area = availableArea(in: proxy)
            let scale = min(1, area.width / markSize.width, area.height / markSize.height)

            Image("PulsePlayerLaunchMark")
                .resizable()
                .scaledToFit()
                .frame(width: markSize.width * scale, height: markSize.height * scale)
                .accessibilityLabel(Text(verbatim: "PulsePlayer"))
                .position(x: area.midX, y: area.midY)
        }
        .background(Color("StartupBackground").ignoresSafeArea())
    }

    // Keep the launch artwork together when a fold or camera crosses its center.
    private func availableArea(in proxy: GeometryProxy) -> CGRect {
        var area = CGRect(origin: .zero, size: proxy.size)
        guard #available(iOS 27.1, *) else { return area }

        let regions = proxy.reservedRegions(kind: .division) + proxy.reservedRegions(kind: .occlusion)
        for region in regions where region.isActive {
            let cut = area.intersection(region.frame)
            let artwork = CGRect(x: area.midX - markSize.width / 2,
                                 y: area.midY - markSize.height / 2,
                                 width: markSize.width, height: markSize.height)
            guard !cut.isEmpty, artwork.intersects(cut) else { continue }

            let panes = [
                area.divided(atDistance: cut.minY - area.minY, from: .minYEdge).slice,
                area.divided(atDistance: area.maxY - cut.maxY, from: .maxYEdge).slice,
                area.divided(atDistance: cut.minX - area.minX, from: .minXEdge).slice,
                area.divided(atDistance: area.maxX - cut.maxX, from: .maxXEdge).slice
            ]
            if let largest = panes.max(by: { $0.width * $0.height < $1.width * $1.height }), !largest.isEmpty {
                area = largest
            }
        }
        return area
    }
}
