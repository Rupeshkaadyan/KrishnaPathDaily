import XCTest
@testable import KrishnaPathDaily

/// Every `kpd://` URL the app emits — from widgets, Control Center controls,
/// the Live Activity, or Siri — must parse to a real route, and every route
/// must be consumed somewhere. A widget tap that routes to nowhere reads to
/// the user as a dead button, so this is a correctness surface, not trivia.
final class DeepLinkRoutingTests: XCTestCase {

    /// The exact URL strings emitted across the widget extension and app.
    /// If someone adds a new emitted URL, it belongs in this list — and then
    /// in `Route.parse`.
    private let emittedURLs = [
        "kpd://verse",
        "kpd://daily-verse",
        "kpd://meditate",
        "kpd://breathe",
        "kpd://journal",
        "kpd://mala",
        "kpd://library",
        "kpd://gita",
        "kpd://gratitude",
        "kpd://progress",
        "kpd://karma",
        "kpd://step",
        "kpd://mood?name=Sad",
        "kpd://mood?name=Peaceful",
        "kpd://mood?name=Excited",
    ]

    @MainActor
    func testEveryEmittedURLParsesToARoute() {
        for urlString in emittedURLs {
            let url = URL(string: urlString)!
            let route = DeepLink.Route.parse(url)
            XCTAssertNotNil(route, "\(urlString) parses to no route — a widget tap would do nothing")
        }
    }

    @MainActor
    func testMoodWithoutNameIsRejected() {
        // A bare kpd://mood used to parse to nil silently; the picker's
        // auto-present used it as an automation trigger and never fired.
        XCTAssertNil(DeepLink.Route.parse(URL(string: "kpd://mood")!))
    }

    @MainActor
    func testUnknownHostIsRejected() {
        XCTAssertNil(DeepLink.Route.parse(URL(string: "kpd://nonsense")!))
        XCTAssertNil(DeepLink.Route.parse(URL(string: "https://example.com")!))
    }

    @MainActor
    func testMoodRouteCarriesTheMood() {
        if case .mood(let name)? = DeepLink.Route.parse(URL(string: "kpd://mood?name=Sad")!) {
            XCTAssertEqual(name, "Sad")
        } else {
            XCTFail("mood route lost its payload")
        }
    }

    @MainActor
    func testHandleSetsPendingStateForEveryRoute() {
        let link = DeepLink.shared
        // Routes that must set pendingHomeNav (HomeView consumes them).
        for urlString in ["kpd://verse", "kpd://daily-verse", "kpd://mala", "kpd://library", "kpd://gratitude", "kpd://progress"] {
            link.open(URL(string: urlString)!)
            XCTAssertEqual(link.pendingHomeNav, DeepLink.Route.parse(URL(string: urlString)!),
                           "\(urlString) must land in pendingHomeNav — HomeView never sees it otherwise")
        }
        // Mood routes must set pendingMood for the picker.
        link.open(URL(string: "kpd://mood?name=Sad")!)
        XCTAssertEqual(link.pendingMood, "Sad")
    }

    @MainActor
    func testAlarmDailyVerseRouteIsConsumedByHome() {
        let link = DeepLink.shared
        let url = URL(string: "kpd://daily-verse")!
        XCTAssertEqual(DeepLink.Route.parse(url), .dailyVerse)
        link.open(url)
        XCTAssertEqual(link.pendingHomeNav, .dailyVerse)
        XCTAssertEqual(link.pendingRoute, .dailyVerse)
        link.pendingHomeNav = nil
        link.pendingRoute = nil
    }

    @MainActor
    func testJarDeepLinksParseToTheJarRoute() {
        // Both hosts the app documents for the Wisdom Jar. Siri's "draw a card"
        // intent and (later) any Jar widget land on the ritual through these.
        for urlString in ["kpd://jar", "kpd://wisdom"] {
            XCTAssertEqual(DeepLink.Route.parse(URL(string: urlString)!), .jar,
                           "\(urlString) must open the Wisdom Jar ritual")
        }
    }

    @MainActor
    func testJarRouteIsConsumedByPendingRoute() {
        let link = DeepLink.shared
        link.open(URL(string: "kpd://jar")!)
        XCTAssertEqual(link.pendingRoute, .jar)
        link.pendingRoute = nil
        link.open(URL(string: "kpd://wisdom")!)
        XCTAssertEqual(link.pendingRoute, .jar)
        link.pendingRoute = nil
    }

    @MainActor
    func testWidgetControlURLsMatchParseableRoutes() {
        // The three Control Center controls + live activity + practice widgets
        // emit these exact strings (Sources/Widget/*.swift).
        let controlURLs = ["kpd://breathe", "kpd://verse", "kpd://karma", "kpd://progress", "kpd://meditate"]
        for urlString in controlURLs {
            XCTAssertNotNil(DeepLink.Route.parse(URL(string: urlString)!),
                            "Control/widget URL \(urlString) is dead")
        }
    }
}
