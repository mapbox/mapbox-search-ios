import CoreLocation
@testable import MapboxSearch
import XCTest

class CategorySearchEngineTests: XCTestCase {
    var provider: ServiceProviderStub!
    let timeout: TimeInterval = 0.5

    private var categorySearchEngine: CategorySearchEngine!

    override func setUp() {
        super.setUp()

        provider = ServiceProviderStub()
        provider.localHistoryProvider.clearData()
        provider.localFavoritesProvider.clearData()
        categorySearchEngine = CategorySearchEngine(
            accessToken: "mapbox-access-token",
            serviceProvider: provider,
            locationProvider: DefaultLocationProvider(),
            apiType: .searchBox
        )
    }

    private var engine: CoreSearchEngineStub {
        get throws {
            try XCTUnwrap(categorySearchEngine.engine as? CoreSearchEngineStub)
        }
    }

    func testEmptySearch() throws {
        let engine = try engine
        let expectedResults = [CoreSearchResultStub]()
        let response = CoreSearchResponseStub.successSample(results: expectedResults)
        engine.searchResponse = response

        let expectation = XCTestExpectation(description: "Expecting results")
        var results: [SearchResult] = []
        categorySearchEngine.search(categoryName: "ATM") { result in
            switch result {
            case .success(let searchResults):
                results = searchResults
                expectation.fulfill()
            case .failure:
                assertionFailure("Error not expected")
            }
        }
        wait(for: [expectation], timeout: timeout)
        XCTAssertEqual(results.map(\.id), expectedResults.map(\.id))
    }

    func testCategorySearch() throws {
        let engine = try engine
        let expectedResults = CoreSearchResultStub.makeCategoryResultsSet()
        let response = CoreSearchResponseStub.successSample(results: expectedResults)
        engine.searchResponse = response
        let expectation = XCTestExpectation(description: "Expecting results")
        var results: [SearchResult] = []
        categorySearchEngine.search(categoryName: "ATM") { result in
            switch result {
            case .success(let searchResults):
                results = searchResults
                let matchingNames = searchResults.compactMap(\.matchingName)
                XCTAssertTrue(matchingNames.isEmpty)
                expectation.fulfill()
            case .failure:
                assertionFailure("Error not expected")
            }
        }
        wait(for: [expectation], timeout: 10)
        XCTAssertEqual(results.map(\.id), expectedResults.map(\.id))
    }

    func testCategorySearchPassesSearchBoxLimitUpToTwentyFive() throws {
        let engine = try engine
        engine.searchResponse = CoreSearchResponseStub.successSample(results: [])
        var options = SearchOptions()
        options.limit = 25

        let expectation = XCTestExpectation(description: "Expecting results")
        categorySearchEngine.search(categoryName: "ATM", options: options) { _ in
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: timeout)
        XCTAssertEqual(engine.searchOptions?.limit, 25)
    }

    func testErrorSearch() throws {
        let engine = try engine
        let response = CoreSearchResponseStub.failureSample
        engine.searchResponse = response
        let expectation = XCTestExpectation(description: "Expecting error")
        var error: SearchError?
        categorySearchEngine.search(categoryName: "ATM") { result in
            switch result {
            case .success:
                assertionFailure("Error not expected")
            case .failure(let searchError):
                error = searchError
                expectation.fulfill()
            }
        }
        wait(for: [expectation], timeout: timeout)
        switch error! {
        case .generic:
            XCTAssert(true)
        default:
            assertionFailure("Not expected")
        }
    }

    func testCategorySearchFailedNoResponse() throws {
        let engine = try engine
        engine.callbackWrapper = { [weak self] callback in
            callback()

            var error: SearchError?
            let expectation = XCTestExpectation(description: "Expecting results")

            self?.categorySearchEngine.search(categoryName: "ATM") { result in
                switch result {
                case .success:
                    assertionFailure("Error expected")
                case .failure(let searchError):
                    error = searchError
                    expectation.fulfill()
                }
            }

            self?.wait(for: [expectation], timeout: 10)

            XCTAssertEqual(
                error,
                SearchError.categorySearchRequestFailed(reason: SearchError.responseProcessingFailed)
            )
        }
    }

    func testRequestOptionsInit() throws {
        let requestOptions = SearchOptions(
            proximity: .sample1,
            boundingBox: .sample1,
            origin: .sample2,
            navigationOptions: .init(profile: .driving, etaType: .navigation),
            routeOptions: .init(route: .sample1, time: 150)
        )
        XCTAssertEqual(requestOptions.proximity, .sample1)
        XCTAssertEqual(requestOptions.boundingBox, .sample1)
        XCTAssertEqual(requestOptions.origin, .sample2)
        XCTAssertEqual(requestOptions.navigationOptions?.profile, .driving)
        XCTAssertEqual(requestOptions.navigationOptions?.etaType, .navigation)
        XCTAssertEqual(requestOptions.routeOptions?.route, .sample1)
        XCTAssertEqual(requestOptions.routeOptions?.deviation.time, 150)
    }
}
