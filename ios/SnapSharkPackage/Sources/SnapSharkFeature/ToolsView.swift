import PhotosUI
import SwiftUI

@MainActor
struct ToolsView: View {
    @Environment(ProStore.self) private var store
    @State private var cutoutItem: PhotosPickerItem?
    @State private var convertItem: PhotosPickerItem?
    @State private var preview: UIImage?
    @State private var exportData: Data?
    @State private var format = ExportFormat.png
    @State private var isWorking = false
    @State private var message: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    PhotosPicker(selection: $cutoutItem, matching: .images) {
                        Label("Remove the background", systemImage: "person.and.background.dotted")
                    }
                    .accessibilityIdentifier("cutoutPicker")
                    .seaRow()
                    PhotosPicker(selection: $convertItem, matching: .images) {
                        Label("Convert a photo", systemImage: "arrow.triangle.2.circlepath")
                    }
                    .accessibilityIdentifier("convertPicker")
                    .seaRow()
                } footer: {
                    Text("Both run on this \(ThisDevice.name). Free export is \(PlanLimits.freeExportLongEdge)px on the long edge.")
                }

                if isWorking {
                    Section {
                        ProgressView("Working on the photo")
                            .seaRow()
                    }
                }

                if let preview {
                    Section("Result") {
                        Image(uiImage: preview)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .seaRow()
                        Picker("Format", selection: $format) {
                            ForEach(ExportFormat.allCases) { format in
                                Text(format.title).tag(format)
                            }
                        }
                        .disabled(cutoutItem != nil && convertItem == nil)
                        .seaRow()
                        Button("Save photo") { Task { await save() } }
                            .disabled(exportData == nil)
                            .accessibilityIdentifier("saveToolPhotoButton")
                            .seaRow()
                    }
                }

                if let message {
                    Section {
                        Text(message)
                            .foregroundStyle(.secondary)
                            .seaRow()
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .seaScreen()
            .navigationTitle("Tools")
            .onChange(of: cutoutItem) { _, item in
                guard let item else { return }
                convertItem = nil
                Task { await cutout(item) }
            }
            .onChange(of: convertItem) { _, item in
                guard let item else { return }
                cutoutItem = nil
                Task { await convert(item) }
            }
            .onChange(of: format) { _, _ in
                guard convertItem != nil else { return }
                Task { await reconvert() }
            }
        }
    }

    private func cutout(_ item: PhotosPickerItem) async {
        await run(item) { image in
            let data = try SubjectCutout.pngData(from: image)
            format = .png
            return data
        }
    }

    private func convert(_ item: PhotosPickerItem) async {
        await run(item) { image in
            PhotoIO.encodedData(from: image, format: format)
        }
    }

    private func reconvert() async {
        guard let convertItem else { return }
        await convert(convertItem)
    }

    private func run(_ item: PhotosPickerItem, work: @escaping (RGBAImage) throws -> Data?) async {
        isWorking = true
        message = nil
        defer { isWorking = false }
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                throw PhotoIOError.unreadable
            }
            let edge = PlanLimits.exportLongEdge(isPro: store.isPro, sourceLongEdge: 12_000)
            let image = try PhotoIO.rgbaImage(from: data, maxEdge: edge)
            let output = try work(image)
            guard let output else { throw PhotoIOError.exportFailed }
            exportData = output
            preview = PhotoIO.uiImage(from: try PhotoIO.rgbaImage(from: output, maxEdge: 1600))
        } catch {
            preview = nil
            exportData = nil
            message = error.localizedDescription
        }
    }

    private func save() async {
        guard let exportData else { return }
        do {
            try await PhotoIO.saveToLibrary(exportData)
            message = "Saved to your library."
        } catch {
            message = error.localizedDescription
        }
    }
}
