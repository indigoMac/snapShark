import Testing
@testable import SnapSharkFeature

@Test("Zero strength leaves the photo unchanged")
func identityIntensity() {
    let original = RGBAImage(width: 1, height: 1, pixels: [20, 120, 140, 255])
    let corrected = UnderwaterCorrection.correct(original, intensity: 0)
    #expect(corrected == original)
}

@Test("Full strength lifts red across a blue-green gradient")
func restoresRed() {
    var pixels: [UInt8] = []
    for y in 0..<32 {
        for x in 0..<32 {
            pixels.append(UInt8(x * 4))
            pixels.append(UInt8(80 + y))
            pixels.append(140)
            pixels.append(255)
        }
    }
    let original = RGBAImage(width: 32, height: 32, pixels: pixels)
    let corrected = UnderwaterCorrection.correct(original, intensity: 1)
    let before = original.pixels.enumerated().reduce(0) { $1.offset % 4 == 0 ? $0 + Int($1.element) : $0 }
    let after = corrected.pixels.enumerated().reduce(0) { $1.offset % 4 == 0 ? $0 + Int($1.element) : $0 }
    #expect(after > before)
}

@Test("Strength blends toward the full correction")
func scalesOffsets() {
    let scaled = UnderwaterCorrection.scaleColorMatrix(
        [2, 0, 0, 0, 0.5, 0, 2, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 1, 0],
        intensity: 0
    )
    #expect(scaled[0] == 1)
    #expect(scaled[6] == 1)
    #expect(scaled[12] == 1)
    #expect(scaled[4] == 0)
}

@Test("Free logbook holds 25 photos")
func freePhotoCap() {
    #expect(PlanLimits.canStoreAnotherPhoto(isPro: false, photoCount: 24))
    #expect(!PlanLimits.canStoreAnotherPhoto(isPro: false, photoCount: 25))
    #expect(PlanLimits.canStoreAnotherPhoto(isPro: true, photoCount: 25))
}

@Test("A paid website account unlocks the phone without a second purchase")
func websiteProUnlocksPhone() {
    let account = ProAccess.Account(isPro: true, billing: "website")
    let access = ProAccess.combine(storeKitPro: false, account: account)
    #expect(access.isPro)
    #expect(access.billing == .website)
}

@Test("An App Store subscription and a website subscription are both recorded")
func bothPlansStayVisible() {
    let account = ProAccess.Account(isPro: true, billing: "website")
    let access = ProAccess.combine(storeKitPro: true, account: account)
    #expect(access.isPro)
    #expect(access.billing == .both)
}

@Test("Signing out leaves only the App Store subscription")
func signedOutUsesStoreKit() {
    let access = ProAccess.combine(storeKitPro: true, account: nil)
    #expect(access.isPro)
    #expect(access.billing == .apple)
    let free = ProAccess.combine(storeKitPro: false, account: nil)
    #expect(!free.isPro)
}

@Test("Free export caps the long edge")
func exportCap() {
    #expect(PlanLimits.exportLongEdge(isPro: false, sourceLongEdge: 4000) == 2048)
    #expect(PlanLimits.exportLongEdge(isPro: true, sourceLongEdge: 4000) == 4000)
    #expect(PlanLimits.exportLongEdge(isPro: false, sourceLongEdge: 1000) == 1000)
}
