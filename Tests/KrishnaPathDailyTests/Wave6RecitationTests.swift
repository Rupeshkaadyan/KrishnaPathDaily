import XCTest
@testable import KrishnaPathDaily

@MainActor
final class Wave6RecitationTests: XCTestCase {

    private func freshStore() -> AppStore {
        UserDefaults.standard.removeObject(forKey: "kpd.recitationState")
        return AppStore()
    }

    /// The honest gate: no recitation recordings ship yet, so nothing is
    /// playable.
    func testNoRecordingsAvailable() {
        XCTAssertFalse(RecitationAvailability.anyAvailable)
        XCTAssertEqual(AppStore().playableRecitationChapters.count, 0)
    }

    /// Every chapter honestly reports no audio — the ambient recordings are
    /// never re-labeled as recitations.
    func testEveryChapterReportsHonestEmpty() {
        for chapter in 1...18 {
            XCTAssertFalse(RecitationAvailability.hasAudio(for: chapter), "chapter \(chapter) must not fake recitation audio")
            XCTAssertNil(RecitationAvailability.url(for: chapter))
        }
        XCTAssertEqual(RecitationAvailability.chapters().count, gitaChapterInfos.count)
    }

    /// Loading a chapter without audio fails honestly and clears state.
    func testLoadChapterWithoutAudioFailsHonestly() {
        let store = freshStore()
        XCTAssertFalse(store.loadRecitationChapter(2))
        XCTAssertNil(store.recitationChapter)
        XCTAssertFalse(store.isRecitationLoaded)
        XCTAssertFalse(store.isRecitationPlaying)
    }

    /// Play/pause on an empty state are no-ops.
    func testPlayPauseOnEmptyAreNoOps() {
        let store = freshStore()
        store.playRecitation()
        XCTAssertFalse(store.isRecitationPlaying)
        store.pauseRecitation()
        XCTAssertFalse(store.isRecitationPlaying)
    }

    /// Stop clears everything.
    func testStopClearsState() {
        let store = freshStore()
        store.recitationState = RecitationState(chapter: 2, isPlaying: true)
        store.stopRecitation()
        XCTAssertNil(store.recitationChapter)
        XCTAssertFalse(store.isRecitationPlaying)
    }

    /// State persists through UserDefaults.
    func testRecitationStatePersists() {
        let store = freshStore()
        store.recitationState = RecitationState(chapter: 4, isPlaying: false)
        let data = UserDefaults.standard.data(forKey: "kpd.recitationState")
        XCTAssertNotNil(data)
        let decoded = try? JSONDecoder().decode(RecitationState.self, from: data!)
        XCTAssertEqual(decoded?.chapter, 4)
        XCTAssertEqual(decoded?.isPlaying, false)
    }
}
