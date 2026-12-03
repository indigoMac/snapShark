import PhotosUI
import SwiftData
import SwiftUI

@MainActor
struct DiveDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(ProStore.self) private var store
    @Query private var storedPhotos: [DivePhoto]
    @Bindable var dive: DiveEntry

    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var isWorking = false
    @State private var message: String?
    @State private var showPaywall = false

    private var photos: [DivePhoto] {
        dive.photos.sorted { $0.takenAt > $1.takenAt }
    }

    var body: some View {
        List {
            Section {
                if photos.isEmpty {
                    Text("No photos on this dive yet.")
                        .foregroundStyle(.secondary)
                        .seaRow()
                }
                ForEach(photos) { photo in
                    if let image = PhotoIO.displayImage(from: photo.imageData) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .accessibilityLabel(photo.caption.isEmpty ? "Dive photo" : photo.caption)
                            .seaRow()
                    }
                }
                .onDelete(perform: deletePhotos)
            } footer: {
                if !photos.isEmpty {
                    Text("Swipe a photo to remove it. The dive stays.")
                }
            }

            Section("Dive") {
                LabeledContent("Date", value: dive.diveDate.formatted(date: .abbreviated, time: .omitted))
                    .seaRow()
                LabeledContent("Type", value: dive.kindTitle)
                    .seaRow()
                if let depth = dive.depthMeters {
                    LabeledContent("Depth", value: "\(depth.formatted()) m")
                        .seaRow()
                }
                if let minutes = dive.bottomTimeMinutes {
                    LabeledContent("Bottom time", value: "\(minutes) min")
                        .seaRow()
                }
                if !dive.buddy.isEmpty {
                    LabeledContent("Buddy", value: dive.buddy)
                        .seaRow()
                }
                if let visibility = dive.visibilityMeters {
                    LabeledContent("Visibility", value: "\(visibility.formatted()) m")
                        .seaRow()
                }
                if let temperature = dive.waterTempC {
                    LabeledContent("Water", value: "\(temperature.formatted()) °C")
                        .seaRow()
                }
                if !dive.notes.isEmpty {
                    Text(dive.notes)
                        .seaRow()
                }
            }
        }
        .scrollContentBackground(.hidden)
        .seaScreen()
        .navigationTitle(dive.diveDate.formatted(date: .abbreviated, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            VStack(alignment: .leading, spacing: 8) {
                if let message {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                PhotosPicker(selection: $pickerItems, maxSelectionCount: 10, matching: .images) {
                    Label(isWorking ? "Adding photos" : "Add a photo", systemImage: "photo.badge.plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(isWorking)
                .accessibilityIdentifier("addDivePhotoButton")
            }
            .padding(16)
            .background(Sea.deep)
        }
        .onChange(of: pickerItems) { _, items in
            guard !items.isEmpty else { return }
            Task { await add(items) }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    private func add(_ items: [PhotosPickerItem]) async {
        isWorking = true
        message = nil
        defer {
            isWorking = false
            pickerItems = []
        }
        if !store.isPro, storedPhotos.count + items.count > PlanLimits.freeLogbookPhotos {
            message = "Free keeps \(PlanLimits.freeLogbookPhotos) logbook photos."
            showPaywall = true
            return
        }
        for item in items {
            do {
                guard let data = try await item.loadTransferable(type: Data.self) else {
                    throw PhotoIOError.unreadable
                }
                let jpeg = try PhotoIO.logbookJPEG(from: data, isPro: store.isPro)
                let photo = DivePhoto(imageData: jpeg, takenAt: dive.diveDate)
                photo.dive = dive
                modelContext.insert(photo)
            } catch {
                message = error.localizedDescription
            }
        }
    }

    private func deletePhotos(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(photos[index])
        }
    }
}
