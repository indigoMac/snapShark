import PhotosUI
import MapKit
import SwiftData
import SwiftUI

private struct PendingPhoto: Identifiable {
    let id = UUID()
    let jpeg: Data
}

@MainActor
struct DiveEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(ProStore.self) private var store
    @Query private var photos: [DivePhoto]

    var photoJPEG: Data?

    @State private var siteName = ""
    @State private var diveDate = Date.now
    @State private var kind = DiveKind.recreational
    @State private var depth = ""
    @State private var bottomTime = ""
    @State private var buddy = ""
    @State private var visibility = ""
    @State private var temperature = ""
    @State private var notes = ""
    @State private var pin: CLLocationCoordinate2D?
    @State private var camera: MapCameraPosition = .automatic
    @State private var locator = SiteLocator()
    @State private var message: String?
    @State private var showPaywall = false
    @State private var pickedItems: [PhotosPickerItem] = []
    @State private var pending: [PendingPhoto] = []
    @State private var isLoadingPhotos = false

    private var locationToken: String {
        guard let coordinate = locator.coordinate else { return "" }
        return "\(coordinate.latitude),\(coordinate.longitude)"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Site") {
                    TextField("Site name", text: $siteName)
                        .accessibilityIdentifier("siteNameField")
                    MapReader { proxy in
                        Map(position: $camera) {
                            if let pin {
                                Marker(siteName.isEmpty ? "Site" : siteName, coordinate: pin)
                            }
                        }
                        .frame(height: 180)
                        .onTapGesture { location in
                            pin = proxy.convert(location, from: .local)
                        }
                    }
                    Button("Use my location") {
                        locator.requestCurrentLocation()
                    }
                    if locator.isDenied {
                        Text("Location is off. You can still tap the map to pin the site.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Text("Tap the map to drop the pin. Leave it blank if you don't want a map point.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .seaRow()

                Section("Dive") {
                    DatePicker("Date", selection: $diveDate, displayedComponents: .date)
                    Picker("Type", selection: $kind) {
                        ForEach(DiveKind.allCases) { kind in
                            Text(kind.title).tag(kind)
                        }
                    }
                    TextField("Depth, metres", text: $depth)
                        .keyboardType(.decimalPad)
                    TextField("Bottom time, minutes", text: $bottomTime)
                        .keyboardType(.numberPad)
                    TextField("Buddy", text: $buddy)
                    TextField("Visibility, metres", text: $visibility)
                        .keyboardType(.decimalPad)
                    TextField("Water temperature, °C", text: $temperature)
                        .keyboardType(.decimalPad)
                }
                .seaRow()

                Section {
                    if let photoJPEG, let image = PhotoIO.displayImage(from: photoJPEG) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .accessibilityLabel("Colour fix photo")
                    }
                    ForEach(pending) { item in
                        if let image = PhotoIO.displayImage(from: item.jpeg) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: .infinity)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .accessibilityLabel("Photo to add")
                        }
                    }
                    .onDelete { pending.remove(atOffsets: $0) }
                    PhotosPicker(selection: $pickedItems, maxSelectionCount: 10, matching: .images) {
                        Label("Add a photo", systemImage: "photo.badge.plus")
                    }
                    .accessibilityIdentifier("editorAddPhotoButton")
                    if isLoadingPhotos {
                        ProgressView("Adding the photo")
                    }
                } header: {
                    Text("Photos")
                } footer: {
                    Text("Open the dive from the map to see them. Photos stay on this iPhone.")
                }
                .seaRow()

                Section("Notes") {
                    TextField("What you saw", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                .seaRow()

                if let message {
                    Section {
                        Text(message)
                            .foregroundStyle(.secondary)
                    }
                    .seaRow()
                }
            }
            .scrollContentBackground(.hidden)
            .seaScreen()
            .navigationTitle("Log a dive")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button("Save dive") { save() }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(Sea.deep)
                    .accessibilityIdentifier("saveDiveButton")
            }
            .onChange(of: locationToken) { _, token in
                guard !token.isEmpty, let coordinate = locator.coordinate else { return }
                pin = coordinate
                camera = .region(MKCoordinateRegion(center: coordinate, latitudinalMeters: 4_000, longitudinalMeters: 4_000))
            }
            .onChange(of: pickedItems) { _, items in
                guard !items.isEmpty else { return }
                Task { await loadPicked(items) }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private func save() {
        let name = siteName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            message = "Add the site name so you can find this dive later."
            return
        }
        if photoJPEG != nil || !pending.isEmpty {
            let incoming = pending.count + (photoJPEG == nil ? 0 : 1)
            let room = store.isPro ? incoming : max(0, PlanLimits.freeLogbookPhotos - photos.count)
            if incoming > room {
                message = "Free keeps \(PlanLimits.freeLogbookPhotos) logbook photos."
                showPaywall = true
                return
            }
        }

        let site = DiveSite(
            name: name,
            latitude: pin?.latitude,
            longitude: pin?.longitude
        )
        let dive = DiveEntry(
            diveDate: diveDate,
            diveType: kind.rawValue,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            depthMeters: Double(depth),
            bottomTimeMinutes: Int(bottomTime),
            buddy: buddy.trimmingCharacters(in: .whitespacesAndNewlines),
            visibilityMeters: Double(visibility),
            waterTempC: Double(temperature)
        )
        dive.site = site
        if let photoJPEG {
            insert(photoJPEG, on: dive, caption: "Colour fix")
        }
        for item in pending {
            insert(item.jpeg, on: dive, caption: "")
        }
        modelContext.insert(site)
        modelContext.insert(dive)
        dismiss()
    }

    private func insert(_ jpeg: Data, on dive: DiveEntry, caption: String) {
        let photo = DivePhoto(imageData: jpeg, caption: caption, takenAt: diveDate)
        photo.dive = dive
        modelContext.insert(photo)
    }

    private func loadPicked(_ items: [PhotosPickerItem]) async {
        isLoadingPhotos = true
        defer {
            isLoadingPhotos = false
            pickedItems = []
        }
        for item in items {
            do {
                guard let data = try await item.loadTransferable(type: Data.self) else {
                    throw PhotoIOError.unreadable
                }
                let jpeg = try PhotoIO.logbookJPEG(from: data, isPro: store.isPro)
                pending.append(PendingPhoto(jpeg: jpeg))
            } catch {
                message = error.localizedDescription
            }
        }
    }
}
