import CoreLocation
import MapboxCommon_Private
@testable import MapboxSearch
import XCTest

final class EventsServiceMock: EventsServiceProtocol {
    var events: [Event] = []

    func sendEvent(for event: Event, callback: EventsServiceResponseCallback?) {
        events.append(event)
        callback?(.init(value: NSNull()))
    }
}

final class EventsManagerTests: XCTestCase {
    var eventsManager: EventsManager!
    var eventsService: EventsServiceMock!

    override func setUp() {
        super.setUp()

        eventsService = EventsServiceMock()
        eventsManager = EventsManager(eventsService: eventsService)
    }

    func testUserAgent() {
        XCTAssertEqual(eventsManager.userAgentName, "search-sdk-ios/\(mapboxSearchSDKVersion)")
    }

    func testPrepareEventTemplate() {
        let event = eventsManager.prepareEventTemplate(for: "templateEvent")
        XCTAssertEqual(event["userAgent"] as? String, "search-sdk-ios/\(mapboxSearchSDKVersion)")
    }

    func testSendEvent() {
        let attributes = ["a": "b", "mapboxId": "value"]
        let expectedAttributes = ["a": "b", "event": "search.feedback"]

        eventsManager.sendEvent(.feedback, attributes: attributes, autoFlush: true)
        let sentEvent1 = eventsService.events[0]
        XCTAssertEqual(sentEvent1.priority, .immediate)
        XCTAssertEqual(sentEvent1.attributes as? [String: String], expectedAttributes)
        XCTAssertNil(sentEvent1.deferredOptions)

        eventsManager.sendEvent(.feedback, attributes: attributes, autoFlush: false)
        let sentEvent2 = eventsService.events[1]
        XCTAssertEqual(sentEvent2.priority, .queued)
    }

    func testFeedbackAttributesOmitLocation() throws {
        let feedbackManager = FeedbackManager(eventsManager: eventsManager)
        let event = FeedbackEvent(userRecord: IndexableRecordStub(), reason: "test", text: nil)
        event.viewPort = CoreBoundingBox(
            min: CLLocationCoordinate2D(latitude: 37.76, longitude: -122.45),
            max: CLLocationCoordinate2D(latitude: 37.80, longitude: -122.39)
        )

        let template: [String: Any] = ["lat": 37.78, "lng": -122.42, "mapCenterLat": 37.78, "mapCenterLng": -122.42]

        let attributes = try feedbackManager.buildFeedbackAttributes(template, event: event)

        for key in ["lat", "lng", "mapCenterLat", "mapCenterLng", "mapCenterLatitude", "mapCenterLongitude"] {
            XCTAssertNil(attributes[key], "Unexpected key \(key)")
        }
        XCTAssertNotNil(attributes["mapZoom"])
    }
}
