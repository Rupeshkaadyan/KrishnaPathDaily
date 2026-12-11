import XCTest

/// Drives the word-by-word learning screen on a booted simulator, so the claims
/// the unit tests make about presentation are checked against what is actually
/// rendered — chip geometry, both gloss languages, the step boundaries, and the
/// live accessibility tree.
///
/// Kept out of the default scheme deliberately (`KrishnaPathDailyUITests`): the
/// unit suite stays fast and headless, while these checks need a device, drive
/// real taps and take minutes.
///
/// Each check attaches screenshots and an accessibility hierarchy dump to the
/// result bundle, so the evidence travels with the run:
///   xcrun xcresulttool export attachments --path X.xcresult --output-path out/
final class WordByWordUITests: XCTestCase {

    /// Chapter 9, verse 23 prints two multi-word chunks and six single words,
    /// so one screen exercises both kinds. Its gloss is verified and free.
    private let glossedVerse = "9.23"
    private let expectedChunks = 8

    override func setUp() {
        continueAfterFailure = false
    }

    // MARK: - Launch and navigation

    private func launch(contentSize: String? = nil) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--seed-onboarded", "-app.language", "en"]
        if let contentSize {
            // UIKit's documented launch override; SwiftUI's Dynamic Type
            // environment follows it, which is what the chip layout reads.
            app.launchArguments += ["-UIPreferredContentSizeCategoryName", contentSize]
        }
        app.launch()
        return app
    }

    /// Home → More → Gita Library → search "9.23" → verse detail, with the
    /// word-by-word chips scrolled into view.
    ///
    /// The More button sits under the status bar on a compact phone (its frame
    /// starts at y≈0), so it is tapped near its lower edge; a plain element tap
    /// lands on the status bar and does nothing.
    private func openGlossedVerse(_ app: XCUIApplication) {
        openVerse(app, number: glossedVerse, rowLabel: "Ch. 9 · Verse 23")
    }

    /// The same route for any verse: Home → More → Gita Library → search → detail.
    private func openVerse(_ app: XCUIApplication, number: String, rowLabel: String) {
        let more = app.buttons["More menu"]
        XCTAssertTrue(more.waitForExistence(timeout: 25), "Home must offer the More menu")
        more.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9)).tap()

        let libraryRow = app.buttons["Gita Library"]
        scroll(to: libraryRow, in: app, limit: 10)
        XCTAssertTrue(libraryRow.waitForExistence(timeout: 5), "More must link to the Gita Library")
        libraryRow.tap()

        let search = app.textFields["Search the Gita"]
        XCTAssertTrue(search.waitForExistence(timeout: 10), "the library must offer search")
        search.tap()
        search.typeText(number)

        let row = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", rowLabel)).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 10), "search must find \(number)")
        row.tap()

        // Scroll to the section header rather than to a chip: a chip can scroll
        // past the top while still "existing", which would leave the loop
        // swiping forever.
        let header = app.staticTexts["WORD BY WORD"]
        scroll(to: header, in: app, limit: 10)
        XCTAssertTrue(header.waitForExistence(timeout: 10),
                      "the word-by-word section must render for \(number)")
        let firstChip = allChips(app).firstMatch
        XCTAssertTrue(firstChip.waitForExistence(timeout: 5), "the section must print chips")
        if !firstChip.isHittable { app.swipeUp() }
    }

    private func scroll(to element: XCUIElement, in app: XCUIApplication, limit: Int) {
        var attempts = 0
        while !(element.exists && element.isHittable), attempts < limit {
            app.swipeUp()
            attempts += 1
        }
    }

    /// Every chip is one accessibility element whose label names the Devanagari
    /// and the IAST, so a device query can find them by their own contract
    /// instead of by a test-only identifier.
    private func allChips(_ app: XCUIApplication) -> XCUIElementQuery {
        app.buttons.matching(NSPredicate(format: "label MATCHES %@ AND label CONTAINS %@",
                                         ".*[\u{0900}-\u{097F}].*", ", "))
    }

    private func phraseChips(_ app: XCUIApplication) -> XCUIElementQuery {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "a phrase of"))
    }

    private func wordChips(_ app: XCUIApplication) -> XCUIElementQuery {
        app.buttons.matching(NSPredicate(format: "label MATCHES %@ AND label CONTAINS %@ AND NOT (label CONTAINS %@)",
                                         ".*[\u{0900}-\u{097F}].*", ", ", "a phrase of"))
    }

    // MARK: - Shared words on an unglossed verse

    /// Chapter 11, verse 32 has no gloss of its own, but it prints `त्वां`, `न`
    /// and `सर्वे`, which are glossed elsewhere. The section must say so, and a
    /// tapped word must name the verse the meaning was checked in — never show a
    /// meaning without a citation.
    func testUnglossedVerseOffersWordsAlreadyKnown() {
        let app = launch()
        openVerse(app, number: "11.32", rowLabel: "Ch. 11 · Verse 32")

        let header = app.staticTexts["WORD BY WORD"]
        scroll(to: header, in: app, limit: 10)
        XCTAssertTrue(header.waitForExistence(timeout: 10))

        let notGlossed = app.staticTexts["Word by word isn't ready for this verse yet."]
        XCTAssertTrue(notGlossed.waitForExistence(timeout: 5),
                      "11.32 must still say honestly that it has no gloss of its own")

        let sharedHeader = app.staticTexts["WORDS ALREADY KNOWN"]
        scroll(to: sharedHeader, in: app, limit: 8)
        XCTAssertTrue(sharedHeader.exists, "the verse's already-glossed words must be offered")

        let words = allChips(app)
        XCTAssertGreaterThan(words.count, 0, "at least one word of the shloka is glossed elsewhere")
        let word = words.firstMatch
        scroll(to: word, in: app, limit: 6)
        XCTAssertTrue(word.isHittable)
        word.tap()

        let citation = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "Seen in ")).firstMatch
        XCTAssertTrue(citation.waitForExistence(timeout: 5),
                      "a looked-up word must name where it was seen")
        attachScreenshot(app, named: "shared-words-unglossed-verse")
        attachHierarchy(app, named: "hierarchy-shared-words")
    }

    // MARK: - Evidence

    private func attachScreenshot(_ app: XCUIApplication, named name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    private func attachHierarchy(_ app: XCUIApplication, named name: String) {
        let dump = XCTAttachment(string: app.debugDescription)
        dump.name = name
        dump.lifetime = .keepAlways
        add(dump)
    }

    /// A chip that runs past the window edge is clipped, whatever it looks like
    /// in a thumbnail, and two chips sharing space are an overlap. Both are
    /// failures here rather than something a reviewer has to spot.
    private func assertChipsFitInsideTheWindow(_ app: XCUIApplication, chips: [XCUIElement]) {
        let window = app.windows.firstMatch.frame
        for chip in chips {
            let frame = chip.frame
            XCTAssertGreaterThan(frame.width, 0, "\(chip.label) has no width")
            XCTAssertGreaterThan(frame.height, 0, "\(chip.label) has no height")
            XCTAssertGreaterThanOrEqual(frame.minX, window.minX - 1,
                                        "\(chip.label) starts \(window.minX - frame.minX)pt left of the screen")
            XCTAssertLessThanOrEqual(frame.maxX, window.maxX + 1,
                                     "\(chip.label) runs \(frame.maxX - window.maxX)pt past the screen edge")
        }
        for (i, a) in chips.enumerated() {
            for b in chips[(i + 1)...] {
                XCTAssertFalse(a.frame.intersects(b.frame),
                               "'\(a.label)' overlaps '\(b.label)' at \(a.frame) / \(b.frame)")
            }
        }
    }

    // MARK: - 1. Word versus phrase chips

    /// The two kinds are distinguishable by what they print, both scripts are
    /// inside the chip, and nothing is clipped or overlapping on a compact
    /// 375pt-wide screen.
    func testWordAndPhraseChipsAreDistinctAndUnclipped() {
        let app = launch()
        openGlossedVerse(app)
        attachScreenshot(app, named: "chips-compact-default")
        attachHierarchy(app, named: "hierarchy-compact-default")

        XCTAssertEqual(phraseChips(app).count, 2, "9.23 prints two multi-word chunks")
        XCTAssertEqual(wordChips(app).count, 6, "and six single words")

        let chips = allChips(app).allElementsBoundByIndex
        XCTAssertEqual(chips.count, expectedChunks)
        for chip in chips {
            let label = chip.label
            XCTAssertTrue(label.range(of: "[\u{0900}-\u{097F}]", options: .regularExpression) != nil,
                          "'\(label)' must name Devanagari")
            XCTAssertTrue(label.contains(", "), "'\(label)' must carry the IAST after a comma")
            if label.contains("a phrase of") {
                XCTAssertTrue(label.contains("words"),
                              "'\(label)' must say how many words the chunk covers")
            }
        }
        assertChipsFitInsideTheWindow(app, chips: chips)
    }

    // MARK: - 2. Both languages and stepping

    /// Tapping a chunk shows the English and Hindi glosses together, and the
    /// Previous/Next controls walk every chunk and stop at both ends.
    func testFocusShowsBothLanguagesAndStepsThroughEveryChunk() {
        let app = launch()
        openGlossedVerse(app)

        let phrase = phraseChips(app).firstMatch
        XCTAssertTrue(phrase.waitForExistence(timeout: 5))
        let phraseLabel = phrase.label
        phrase.tap()

        // The gloss block opens below the grid, so bring it into view before
        // judging it — a screenshot of a half-scrolled block proves nothing.
        let englishRowProbe = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", "English, ")).firstMatch
        scroll(to: englishRowProbe, in: app, limit: 4)

        // Both languages, tagged, for the same chunk.
        let rows = app.descendants(matching: .any)
        let englishRow = rows.matching(NSPredicate(format: "label BEGINSWITH %@", "English, ")).firstMatch
        let hindiRow = rows.matching(NSPredicate(format: "label BEGINSWITH %@", "Hindi, ")).firstMatch
        XCTAssertTrue(englishRow.waitForExistence(timeout: 5),
                      "the focus line must tag the English gloss")
        XCTAssertTrue(hindiRow.exists, "the focus line must tag the Hindi gloss for the same chunk")
        XCTAssertEqual(rows.matching(NSPredicate(format: "label BEGINSWITH %@", "English, ")).count, 1,
                       "one English row, never duplicated")
        XCTAssertEqual(rows.matching(NSPredicate(format: "label BEGINSWITH %@", "Hindi, ")).count, 1,
                       "one Hindi row, never duplicated")
        // Each row is filled: a bare label with no gloss after it would be an
        // orphan, so the label must be longer than the tag alone.
        XCTAssertGreaterThan(englishRow.label.count, "English, ".count,
                             "the English row must carry the gloss, not just its tag")
        XCTAssertGreaterThan(hindiRow.label.count, "Hindi, ".count,
                             "the Hindi row must carry the gloss, not just its tag")
        XCTAssertNotNil(hindiRow.label.range(of: "[\u{0900}-\u{097F}]", options: .regularExpression),
                        "the Hindi gloss must be rendered in Devanagari: \(hindiRow.label)")
        XCTAssertTrue(app.staticTexts["printed as one chunk, not a single word"].exists,
                      "a phrase chunk must say why it is one chip: \(phraseLabel)")
        attachScreenshot(app, named: "focus-both-languages")

        // Step forward through every chunk.
        let next = app.buttons["next chunk"]
        let previous = app.buttons["previous chunk"]
        XCTAssertTrue(next.waitForExistence(timeout: 5))
        XCTAssertTrue(previous.exists)
        XCTAssertFalse(previous.isEnabled, "there is nothing before the first chunk")

        for index in 2...expectedChunks {
            XCTAssertTrue(next.isEnabled, "next must work up to chunk \(index)")
            next.tap()
            XCTAssertTrue(app.staticTexts["chunk \(index) of \(expectedChunks)"].waitForExistence(timeout: 5),
                          "the counter must read chunk \(index) of \(expectedChunks)")
        }
        XCTAssertFalse(next.isEnabled, "the controls stop at the last chunk instead of wrapping")
        attachScreenshot(app, named: "stepper-at-last-chunk")

        // And back to the start.
        for index in stride(from: expectedChunks - 1, through: 1, by: -1) {
            previous.tap()
            XCTAssertTrue(app.staticTexts["chunk \(index) of \(expectedChunks)"].waitForExistence(timeout: 5),
                          "the counter must read chunk \(index) of \(expectedChunks) on the way back")
        }
        XCTAssertFalse(previous.isEnabled, "the controls stop at the first chunk")
        XCTAssertTrue(next.isEnabled)
        attachHierarchy(app, named: "hierarchy-focus-first-chunk")
    }

    // MARK: - 3. Accessibility tree

    /// Elements are grouped as the design says: one element per chip carrying
    /// its label and gloss, with the decorative phrase tag and the chevrons kept
    /// out of the tree.
    func testAccessibilityTreeGroupsChipsAndHidesDecoration() {
        let app = launch()
        openGlossedVerse(app)

        let phrase = phraseChips(app).firstMatch
        XCTAssertTrue(phrase.waitForExistence(timeout: 5))
        XCTAssertEqual(phrase.elementType, .button, "a chip must be actionable, not decoration")
        XCTAssertTrue(phrase.label.contains("a phrase of 2 words"),
                      "the phrase's word count belongs in the label: \(phrase.label)")
        XCTAssertFalse(phrase.value as? String == "", "a visible chip must expose its gloss as the value")

        // The visible tag is decoration for sighted readers; the same fact is in
        // the label ("a phrase of 2 words"). It may be *drawn inside* the chip's
        // element, but it must never be a sibling element VoiceOver stops on —
        // that is what the ancestor check below proves.
        let tag = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "phrase · ")).firstMatch
        if tag.exists {
            let tagsInsideChip = phrase.descendants(matching: .staticText)
                .matching(NSPredicate(format: "label CONTAINS %@", "phrase · ")).count
            XCTAssertGreaterThan(tagsInsideChip, 0,
                                 "the phrase tag must live inside the chip element, not beside it")
        }
        XCTAssertEqual(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "chevron")).count, 0,
                       "chevron glyphs must not be announced")
        attachHierarchy(app, named: "hierarchy-accessibility-contract")
    }

    // MARK: - 5. A bottom chip reveals its own gloss

    /// Tapping a chunk at the bottom of the grid must show that chunk's English
    /// and Hindi rows on screen with no further scrolling: the block reveals
    /// itself, at default and accessibility text sizes, and keeps doing so while
    /// Previous/Next walk the verse.
    func testBottomChipRevealsItsGlossWithoutScrolling() {
        for size in [nil, "UICTContentSizeCategoryAccessibilityL", "UICTContentSizeCategoryAccessibilityXXXL"] {
            let suffix = size.map { $0.hasSuffix("XXXL") ? "ax5" : "ax3" } ?? "default"
            let app = launch(contentSize: size)
            openGlossedVerse(app)

            let chips = allChips(app).allElementsBoundByIndex
            XCTAssertEqual(chips.count, expectedChunks, "\(suffix): every chunk must render")
            let bottomChip = chips[chips.count - 1]
            scroll(to: bottomChip, in: app, limit: 14)
            XCTAssertTrue(bottomChip.isHittable, "\(suffix): the last chip must be reachable")

            bottomChip.tap()
            // No scrolling from here on: the block must reveal itself.

            let rows = app.descendants(matching: .any)
            let english = rows.matching(NSPredicate(format: "label BEGINSWITH %@", "English, ")).firstMatch
            let hindi = rows.matching(NSPredicate(format: "label BEGINSWITH %@", "Hindi, ")).firstMatch
            XCTAssertTrue(english.waitForExistence(timeout: 5), "\(suffix): the English row must appear")
            XCTAssertTrue(hindi.exists, "\(suffix): the Hindi row must appear")
            XCTAssertTrue(waitUntilHittable(english, timeout: 4),
                          "\(suffix): the English row for the bottom chunk must be on screen without scrolling")
            XCTAssertTrue(waitUntilHittable(hindi, timeout: 4),
                          "\(suffix): the Hindi row for the bottom chunk must be on screen without scrolling")
            XCTAssertTrue(app.staticTexts["chunk \(expectedChunks) of \(expectedChunks)"].exists,
                          "\(suffix): the counter must name the chunk that was tapped")

            let window = app.windows.firstMatch.frame
            for row in [english, hindi] {
                XCTAssertGreaterThanOrEqual(row.frame.minY, window.minY, "\(suffix): a gloss row sits above the screen")
                XCTAssertLessThanOrEqual(row.frame.maxY, window.maxY, "\(suffix): a gloss row sits below the screen")
            }
            // Captured after the reveal has settled, so the screenshot shows the
            // state the assertions describe.
            attachScreenshot(app, named: "reveal-bottom-chip-\(suffix)")
            attachHierarchy(app, named: "hierarchy-reveal-\(suffix)")

            // Stepping must keep the selected chunk's gloss on screen too. The
            // control is reached by scrolling (a reader would do the same); the
            // assertion is about where the gloss lands *after* the tap.
            let previous = app.buttons["previous chunk"]
            scroll(to: previous, in: app, limit: 4)
            XCTAssertTrue(previous.isEnabled)
            previous.tap()
            XCTAssertTrue(app.staticTexts["chunk \(expectedChunks - 1) of \(expectedChunks)"].waitForExistence(timeout: 5),
                          "\(suffix): stepping back must move the counter")
            let hindiAfterStep = rows.matching(NSPredicate(format: "label BEGINSWITH %@", "Hindi, ")).firstMatch
            XCTAssertTrue(waitUntilHittable(hindiAfterStep, timeout: 4),
                          "\(suffix): stepping back must keep the gloss on screen")
            attachScreenshot(app, named: "reveal-step-back-\(suffix)")

            app.terminate()
        }
    }

    private func waitUntilHittable(_ element: XCUIElement, timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if element.exists, element.isHittable { return true }
            Thread.sleep(forTimeInterval: 0.1)
        }
        return element.exists && element.isHittable
    }

    // MARK: - 4. Accessibility text sizes

    /// At accessibility sizes the chips degrade to one full-width column and
    /// every one still fits, unclipped, with its three lines intact.
    func testChipsStayLegibleAtAccessibilityTextSizes() {
        for size in ["UICTContentSizeCategoryAccessibilityL",
                     "UICTContentSizeCategoryAccessibilityXXXL"] {
            let app = launch(contentSize: size)
            openGlossedVerse(app)
            let suffix = size.hasSuffix("XXXL") ? "ax5" : "ax3"
            attachScreenshot(app, named: "chips-\(suffix)")
            attachHierarchy(app, named: "hierarchy-\(suffix)")

            let chips = allChips(app).allElementsBoundByIndex
            XCTAssertEqual(chips.count, expectedChunks, "\(size): every chunk must still render")
            assertChipsFitInsideTheWindow(app, chips: chips)

            // Single column: each chip takes the width the section is given, so
            // the three lines keep the room they need instead of colliding.
            let window = app.windows.firstMatch.frame
            for chip in chips {
                XCTAssertGreaterThanOrEqual(chip.frame.width, window.width * 0.6,
                                            "\(size): '\(chip.label)' is \(chip.frame.width)pt wide, not a full-width chip")
            }
            app.terminate()
        }
    }

    // MARK: - 6. The accessibility contract, chip by chip

    /// The two chip kinds are told apart by what VoiceOver hears, not only by
    /// how they are drawn: a phrase must name itself and its word count in the
    /// label, a single word must never claim to be a phrase, and both must carry
    /// their gloss as the value — and the value must be the gloss the tap shows.
    func testChipAccessibilityContractForWordsAndPhrases() {
        let app = launch()
        openGlossedVerse(app)

        let phrases = phraseChips(app).allElementsBoundByIndex
        XCTAssertEqual(phrases.count, 2, "9.23 prints two multi-word chunks")
        for phrase in phrases {
            let label = phrase.label
            XCTAssertTrue(label.contains("a phrase of"), "a phrase must say so: \(label)")
            XCTAssertTrue(label.range(of: "a phrase of [2-9] words", options: .regularExpression) != nil,
                          "the label must give the word count: \(label)")
            XCTAssertFalse((phrase.value as? String ?? "").isEmpty,
                           "'\(label)' must expose its gloss as the value")
            XCTAssertTrue(phrase.isHittable, "'\(label)' must be tappable")
            XCTAssertTrue(phrase.elementType == .button, "'\(label)' must be a button")
            XCTAssertNotEqual(phrase.value as? String, label,
                              "'\(label)' must not repeat its label as the value")
        }

        let words = wordChips(app).allElementsBoundByIndex
        XCTAssertEqual(words.count, 6, "9.23 prints six single words")
        for word in words {
            let label = word.label
            XCTAssertFalse(label.contains("phrase"), "a single word must not claim to be a phrase: \(label)")
            XCTAssertTrue(label.range(of: "[\u{0900}-\u{097F}]", options: .regularExpression) != nil,
                          "the label must name the Devanagari: \(label)")
            XCTAssertTrue(label.contains(", "), "the label must carry the IAST after a comma: \(label)")
            XCTAssertFalse((word.value as? String ?? "").isEmpty,
                           "'\(label)' must expose its gloss as the value")
            XCTAssertTrue(word.elementType == .button, "'\(label)' must be a button")
        }

        // The gloss the chip announces is the one the tap shows.
        let firstWord = words[0]
        let announced = firstWord.value as? String ?? ""
        firstWord.tap()
        let englishRow = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", "English, ")).firstMatch
        scroll(to: englishRow, in: app, limit: 4)
        XCTAssertTrue(englishRow.waitForExistence(timeout: 5), "the tap must reveal the English gloss")
        XCTAssertTrue(englishRow.label.contains(announced),
                      "the revealed gloss must be the one the chip announced: '\(announced)' vs '\(englishRow.label)'")
        attachHierarchy(app, named: "hierarchy-chip-contract")
    }
}
