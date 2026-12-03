import MapKit
import SwiftData
import SwiftUI

@MainActor
struct LogbookView: View {
    @Query(sort: \DiveEntry.diveDate, order: .reverse) private var dives: [DiveEntry]
    @Query private var sites: [DiveSite]
    @State private var showEditor = false
    @State private var camera: MapCameraPosition = .automatic
    @State private var selectedID: PersistentIdentifier?
    @State private var selectedSite: DiveSite?

    private var mappedSites: [DiveSite] {
        sites.filter { $0.latitude != nil && $0.longitude != nil }
    }

    private var siteToken: String {
        mappedSites.map { "\($0.latitude ?? 0),\($0.longitude ?? 0)" }.sorted().joined(separator: "|")
    }

    private var unpinnedCount: Int {
        dives.filter { dive in
            guard let site = dive.site else { return true }
            return site.latitude == nil || site.longitude == nil
        }.count
    }

    var body: some View {
        NavigationStack {
            Map(position: $camera, selection: $selectedID) {
                ForEach(mappedSites) { site in
                    if let latitude = site.latitude, let longitude = site.longitude {
                        Marker(
                            site.name,
                            coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
                        )
                        .tint(Sea.teal)
                        .tag(site.persistentModelID)
                    }
                }
            }
            .mapStyle(.standard(elevation: .realistic, pointsOfInterest: .excludingAll))
            .mapControls {
                MapScaleView()
                MapCompass()
            }
            .overlay(alignment: .top) {
                if mappedSites.isEmpty {
                    emptyCard
                        .padding(16)
                } else if unpinnedCount > 0 {
                    Text("\(unpinnedCount) \(unpinnedCount == 1 ? "dive has" : "dives have") no pin, so \(unpinnedCount == 1 ? "it stays" : "they stay") off the map.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Sea.card, in: RoundedRectangle(cornerRadius: 12))
                        .padding(16)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                Button("Log a dive", systemImage: "plus") { showEditor = true }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(16)
                    .accessibilityIdentifier("logDiveEmptyButton")
            }
            .navigationTitle("Logbook")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear(perform: fitMap)
            .onChange(of: siteToken) { _, _ in fitMap() }
            .onChange(of: selectedID) { _, id in
                selectedSite = sites.first { $0.persistentModelID == id }
            }
            .sheet(isPresented: $showEditor) {
                DiveEditorView(photoJPEG: nil)
            }
            .sheet(item: $selectedSite, onDismiss: { selectedID = nil }) { site in
                SiteSheet(site: site)
            }
        }
    }

    private var emptyCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("No dive sites yet")
                .font(.headline)
            Text("Log a dive and drop a pin. Each site you mark shows up on this map.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Sea.card, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityIdentifier("logbookEmptyState")
    }

    private func fitMap() {
        let coordinates = mappedSites.compactMap { site -> CLLocationCoordinate2D? in
            guard let latitude = site.latitude, let longitude = site.longitude else { return nil }
            return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        }
        guard !coordinates.isEmpty else {
            camera = .automatic
            return
        }
        if coordinates.count == 1, let only = coordinates.first {
            camera = .region(MKCoordinateRegion(center: only, latitudinalMeters: 50_000, longitudinalMeters: 50_000))
            return
        }
        var rect = MKMapRect.null
        for coordinate in coordinates {
            let point = MKMapPoint(coordinate)
            let pointRect = MKMapRect(x: point.x, y: point.y, width: 0, height: 0)
            rect = rect.isNull ? pointRect : rect.union(pointRect)
        }
        let pad = max(rect.size.width, rect.size.height, 20_000) * 0.45
        camera = .rect(rect.insetBy(dx: -pad, dy: -pad))
    }
}

@MainActor
private struct SiteSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var site: DiveSite
    @State private var sheetDetent: PresentationDetent = .large

    private var dives: [DiveEntry] {
        site.dives.sorted { $0.diveDate > $1.diveDate }
    }

    var body: some View {
        NavigationStack {
            List {
                if dives.isEmpty {
                    Text("No dives at this site.")
                        .foregroundStyle(.secondary)
                        .seaRow()
                }
                ForEach(dives) { dive in
                    NavigationLink {
                        DiveDetailView(dive: dive)
                    } label: {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(dive.diveDate.formatted(date: .abbreviated, time: .omitted))
                                    .font(.headline)
                                Text(detail(dive))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 8)
                            if let image = dive.photos.sorted(by: { $0.takenAt > $1.takenAt }).first.flatMap({
                                PhotoIO.displayImage(from: $0.imageData, maxEdge: 200)
                            }) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 56, height: 56)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                    .seaRow()
                }
                .onDelete(perform: delete)
            }
            .scrollContentBackground(.hidden)
            .seaScreen()
            .navigationTitle(site.name)
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium, .large], selection: $sheetDetent)
        .presentationDragIndicator(.visible)
        .presentationBackground(Sea.deep)
    }

    private func detail(_ dive: DiveEntry) -> String {
        var parts = [dive.kindTitle]
        if let depth = dive.depthMeters {
            parts.append("\(depth.formatted()) m")
        }
        if let minutes = dive.bottomTimeMinutes {
            parts.append("\(minutes) min")
        }
        let photoCount = dive.photos.count
        if photoCount == 1 {
            parts.append("1 photo")
        } else if photoCount > 1 {
            parts.append("\(photoCount) photos")
        }
        return parts.joined(separator: " · ")
    }

    private func delete(at offsets: IndexSet) {
        let removing = offsets.map { dives[$0] }
        let remaining = dives.count - removing.count
        for dive in removing {
            modelContext.delete(dive)
        }
        if remaining <= 0 {
            modelContext.delete(site)
            dismiss()
        }
    }
}
