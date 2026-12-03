enum PlanLimits {
    static let freeLogbookPhotos = 25
    static let freeExportLongEdge = 2048

    static func canStoreAnotherPhoto(isPro: Bool, photoCount: Int) -> Bool {
        isPro || photoCount < freeLogbookPhotos
    }

    static func exportLongEdge(isPro: Bool, sourceLongEdge: Int) -> Int {
        if isPro { return sourceLongEdge }
        return min(sourceLongEdge, freeExportLongEdge)
    }
}
