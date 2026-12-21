import Testing
@testable import HaUIHub

struct DesignTokensTests {
    @Test func hexParsingAndRoundTrip() throws {
        let color = try #require(HaRGB(hex: "#3b35af"))
        #expect(color == HaTokens.Palette.canvas)
        #expect(color.red == 59)
        #expect(color.green == 53)
        #expect(color.blue == 175)
        #expect(color.hex == "#3B35AF")
        #expect(HaRGB(hex: "#000000")?.hex == "#000000")
        #expect(HaRGB(hex: "#FFFFFF") == HaTokens.Palette.white)
    }

    @Test(arguments: ["", "3B35AF", "#ABC", "#12345678", "#GG0000",
                      "#+12345", "#１２３４５６", " #3B35AF", "#3B35AF\n"])
    func malformedHexIsRejected(value: String) {
        #expect(HaRGB(hex: value) == nil)
    }

    @Test func brandColorsMatchStudioPalette() {
        #expect(HaTokens.Palette.canvas.hex == "#3B35AF")
        #expect(HaTokens.Palette.section.hex == "#32288C")
        #expect(HaTokens.Palette.night.hex == "#221C62")
        #expect(HaTokens.Palette.ink.hex == "#1B1740")
        #expect(HaTokens.Palette.periwinkle.hex == "#A39EE0")
        #expect(HaTokens.Palette.mist.hex == "#D9D6F2")
        #expect(HaTokens.Palette.paper.hex == "#F6F3EC")
        #expect(HaTokens.Palette.brass.hex == "#D4A24C")
        #expect(HaTokens.Palette.primaryAction.hex == "#0610FC")
        #expect(HaTokens.Palette.iconTile.hex == "#9DACFB")
    }

    @Test func contrastHasKnownBoundsAndIsSymmetric() {
        let black = HaRGB(red: 0, green: 0, blue: 0)
        let white = HaTokens.Palette.white
        #expect(abs(black.contrastRatio(against: white) - 21.0) < 0.000_001)
        #expect(black.contrastRatio(against: black) == 1.0)
        #expect(white.contrastRatio(against: black) == black.contrastRatio(against: white))
    }

    @Test func recommendedOpaqueColorPairsMeetAA() {
        typealias P = HaTokens.Palette
        let pairs: [(HaRGB, HaRGB)] = [
            (P.canvas, P.paper), (P.section, P.paper),
            (P.night, P.paper), (P.ink, P.paper),
            (P.periwinkle, P.ink), (P.mist, P.ink),
            (P.paper, P.ink), (P.brass, P.ink),
            (P.primaryAction, P.white), (P.iconTile, P.ink)
        ]
        for (background, foreground) in pairs {
            #expect(background.contrastRatio(against: foreground) >= 4.5,
                    "Opaque pair \(background.hex) / \(foreground.hex)")
        }
    }

    @Test func spacingRadiiAndControlSizes() {
        #expect(HaTokens.Spacing.scale == [0, 4, 8, 12, 16, 24, 32, 48, 64])
        #expect(HaTokens.Radius.control < HaTokens.Radius.card)
        #expect(HaTokens.Control.minimumTouchTarget == 44)
        #expect(HaTokens.Control.standardHeight >= HaTokens.Control.minimumTouchTarget)
    }

    @Test func typographyMatchesReferenceRoles() {
        #expect(HaTypeRole.allCases.count == 11)
        #expect(HaTypeRole.allCases.map(\.pointSize) == [64, 48, 36, 28, 22, 18, 16, 14, 12, 13, 15])
        #expect(HaTypeRole.allCases.map(\.weight) == [300, 600, 600, 600, 600, 400, 400, 400, 500, 600, 500])
        #expect(HaTypeRole.body.lineHeightMultiplier == 1.55)
        #expect(HaTypeRole.display.trackingEm == -0.03)
    }

    @Test func shadowRecipes() {
        #expect(HaTokens.Shadow.rest.count == 2)
        #expect(HaTokens.Shadow.lifted.count == 2)
        #expect(HaTokens.Shadow.rest.map(\.radius) == [2, 16])
        #expect(HaTokens.Shadow.lifted.map(\.radius) == [4, 32])
        #expect(HaTokens.Shadow.rest.allSatisfy { $0.opacity == 0.06 })
        #expect(HaTokens.Shadow.lifted.allSatisfy { $0.opacity == 0.12 })
    }

    @Test func buttonAvailability() {
        #expect(HaButtonState(isEnabled: true, isLoading: false).allowsActivation)
        #expect(!HaButtonState(isEnabled: false, isLoading: false).allowsActivation)
        #expect(!HaButtonState(isEnabled: true, isLoading: true).allowsActivation)
        #expect(!HaButtonState(isEnabled: false, isLoading: true).allowsActivation)
    }
}
