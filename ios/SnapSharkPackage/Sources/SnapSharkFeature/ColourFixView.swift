import PhotosUI
import SwiftUI

@MainActor
struct ColourFixView: View {
    @Environment(ProStore.self) private var store
    @State private var pickerItem: PhotosPickerItem?
    @State private var source: RGBAImage?
    @State private var corrected: RGBAImage?
    @State private var intensity = 100.0
    @State private var isWorking = false
    @State private var message: String?
    @State private var showLogbook = false
    @State private var savedJPEG: Data?

    var body: some View {
        NavigationStack {
            Group {
                if source == nil {
                    empty
                } else {
                    result
                }
            }
            .navigationTitle("Colour")
            .navigationBarTitleDisplayMode(.inline)
            .seaScreen()
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task { await load(item) }
            }
            .sheet(isPresented: $showLogbook) {
                if let savedJPEG {
                    DiveEditorView(photoJPEG: savedJPEG)
                }
            }
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Colour fix")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Sea.teal)
                Text("Restore the reds")
                    .font(.largeTitle.weight(.semibold))
                Text("Bring back the colour the water took. The photo stays on this \(ThisDevice.name).")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }

            photoPicker
            if let message {
                Text(message)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityIdentifier("colourEmptyState")
    }

    private var result: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Correction intensity")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Text("\(Int(intensity))%")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(Sea.teal)
                    }
                    Slider(value: $intensity, in: 0...150, step: 5) {
                        Text("Correction intensity")
                    }
                    .accessibilityIdentifier("strengthSlider")
                    HStack {
                        Text("0%")
                        Spacer()
                        Text("150%")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                if isWorking {
                    ProgressView("Restoring reds")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if let message {
                    Text(message)
                        .foregroundStyle(.secondary)
                }

                if let source {
                    photoStage(source, title: "Original", emphasized: false)
                }
                if let corrected {
                    photoStage(corrected, title: "Corrected", emphasized: true)
                }
            }
            .padding(16)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                Button("Save photo") { Task { await save() } }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .frame(maxWidth: .infinity)
                    .disabled(corrected == nil || isWorking)
                    .accessibilityIdentifier("savePhotoButton")
                Button("Log this dive") { prepareLogbook() }
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity)
                    .disabled(corrected == nil || isWorking)
                    .accessibilityIdentifier("logDiveButton")
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Text("Choose another photo")
                }
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("chooseAnotherPhotoButton")
            }
            .padding(16)
            .background(Sea.deep)
        }
        .task(id: intensity) {
            await correct()
        }
    }

    private var photoPicker: some View {
        PhotosPicker(selection: $pickerItem, matching: .images) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: "photo.badge.plus")
                    .font(.title2)
                    .foregroundStyle(Sea.teal)
                Text("Choose a photo")
                    .font(.headline)
                Text("JPG, PNG, or HEIC. The correction runs on this \(ThisDevice.name).")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Sea.teal.opacity(0.55), style: StrokeStyle(lineWidth: 1, dash: [7, 6]))
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Choose a photo")
        .accessibilityIdentifier("choosePhotoButton")
    }

    private func photoStage(_ image: RGBAImage, title: String, emphasized: Bool) -> some View {
        ZStack(alignment: .topLeading) {
            if let uiImage = PhotoIO.uiImage(from: image) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .background(Sea.card)
            }
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(emphasized ? Sea.deep : Color.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(emphasized ? Sea.teal : Color.black.opacity(0.72), in: Capsule())
                .padding(8)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityLabel(title == "Original" ? "Original photo" : "Corrected photo")
    }

    private func load(_ item: PhotosPickerItem) async {
        isWorking = true
        message = nil
        corrected = nil
        defer { isWorking = false }
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                throw PhotoIOError.unreadable
            }
            let edge = PlanLimits.exportLongEdge(isPro: store.isPro, sourceLongEdge: 12_000)
            source = try PhotoIO.rgbaImage(from: data, maxEdge: max(edge, PlanLimits.freeExportLongEdge))
            await correct()
        } catch {
            source = nil
            message = error.localizedDescription
        }
    }

    private func correct() async {
        guard let source else { return }
        let amount = intensity / 100
        let working = source
        let result = await Task.detached(priority: .userInitiated) {
            UnderwaterCorrection.correct(working, intensity: amount)
        }.value
        guard !Task.isCancelled else { return }
        corrected = result
    }

    private func save() async {
        guard let corrected else { return }
        guard let data = PhotoIO.jpegData(from: corrected) else {
            message = PhotoIOError.exportFailed.localizedDescription
            return
        }
        do {
            try await PhotoIO.saveToLibrary(data)
            savedJPEG = data
            message = "Saved to your library."
        } catch {
            message = error.localizedDescription
        }
    }

    private func prepareLogbook() {
        guard let corrected, let data = PhotoIO.jpegData(from: corrected) else { return }
        savedJPEG = data
        showLogbook = true
    }
}
