import Foundation
import SwiftData

enum DiveKind: String, CaseIterable, Identifiable {
    case recreational
    case night
    case drift
    case wreck
    case wall
    case reef
    case deep
    case cave
    case training
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .recreational: "Recreational"
        case .night: "Night"
        case .drift: "Drift"
        case .wreck: "Wreck"
        case .wall: "Wall"
        case .reef: "Reef"
        case .deep: "Deep"
        case .cave: "Cave / cavern"
        case .training: "Training / course"
        case .other: "Other"
        }
    }
}

@Model
final class DiveTrip {
    var name: String
    var details: String
    var startDate: Date?
    var endDate: Date?
    @Relationship(deleteRule: .nullify, inverse: \DiveSite.trip)
    var sites: [DiveSite]

    init(name: String, details: String = "", startDate: Date? = nil, endDate: Date? = nil) {
        self.name = name
        self.details = details
        self.startDate = startDate
        self.endDate = endDate
        self.sites = []
    }
}

@Model
final class DiveSite {
    var name: String
    var latitude: Double?
    var longitude: Double?
    var country: String
    var region: String
    var trip: DiveTrip?
    @Relationship(deleteRule: .cascade, inverse: \DiveEntry.site)
    var dives: [DiveEntry]

    init(name: String, latitude: Double? = nil, longitude: Double? = nil, country: String = "", region: String = "") {
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.country = country
        self.region = region
        self.dives = []
    }
}

@Model
final class DiveEntry {
    var diveDate: Date
    var diveType: String
    var notes: String
    var depthMeters: Double?
    var bottomTimeMinutes: Int?
    var buddy: String
    var visibilityMeters: Double?
    var waterTempC: Double?
    var site: DiveSite?
    @Relationship(deleteRule: .cascade, inverse: \DivePhoto.dive)
    var photos: [DivePhoto]

    init(
        diveDate: Date = .now,
        diveType: String = DiveKind.recreational.rawValue,
        notes: String = "",
        depthMeters: Double? = nil,
        bottomTimeMinutes: Int? = nil,
        buddy: String = "",
        visibilityMeters: Double? = nil,
        waterTempC: Double? = nil
    ) {
        self.diveDate = diveDate
        self.diveType = diveType
        self.notes = notes
        self.depthMeters = depthMeters
        self.bottomTimeMinutes = bottomTimeMinutes
        self.buddy = buddy
        self.visibilityMeters = visibilityMeters
        self.waterTempC = waterTempC
        self.photos = []
    }

    var kindTitle: String {
        DiveKind(rawValue: diveType)?.title ?? diveType
    }
}

@Model
final class DivePhoto {
    @Attribute(.externalStorage) var imageData: Data
    var caption: String
    var takenAt: Date
    var dive: DiveEntry?

    init(imageData: Data, caption: String = "", takenAt: Date = .now) {
        self.imageData = imageData
        self.caption = caption
        self.takenAt = takenAt
    }
}
