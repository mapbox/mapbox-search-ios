import CoreLocation
@testable import MapboxSearch
import XCTest

extension CoreSearchResultStub {
    static let sample1 = CoreSearchResultStub(
        id: "sample-1",
        mapboxId: "sample-1",
        type: .poi,
        distance: 4_200,
        estimatedTime: Measurement(value: 10.5, unit: .minutes)
    )
    static let sample2 = CoreSearchResultStub(
        id: "sample-2",
        mapboxId: "sample-3",
        type: .category
    )

    static let externalRecordSample = CoreSearchResultStub(
        id: "sample-3",
        mapboxId: "sample-3",
        type: .userRecord,
        centerLocation: .sample1,
        layer: FavoritesProvider.providerIdentifier,
        userRecordID: "external-record-1",
        action: .sample1,
        serverIndex: 3,
        distance: 97
    )

    static func makeSuggestionsSet() -> [CoreSearchResultStub] {
        let results = makeMixedResultsSet()
        results.forEach { $0.centerLocation = nil }
        return results
    }

    static func makeSuggestion(
        centerLocation: CLLocation? = .sample1,
        metadata: CoreResultMetadata? = nil
    ) -> CoreSearchResultStub {
        let result = CoreSearchResultStub(
            id: UUID().uuidString,
            mapboxId: "",
            type: .place,
            names: ["Some Place Name"],
            languages: ["en"],
            centerLocation: centerLocation,
            categories: ["cafe"],
            categoryIDs: ["cafe-ID"],
            icon: Maki.alcoholShop.name,
            metadata: metadata,
            boundingBox: .init(min: .sample1, max: .sample2)
        )
        return result
    }

    static func makeMixedResultsSet() -> [CoreSearchResultStub] {
        [
            CoreSearchResultStub.makePlace(),
            CoreSearchResultStub.makeAddress(),
            CoreSearchResultStub.makePOI(),
            CoreSearchResultStub.makeFavorite(),
            CoreSearchResultStub.makeHistory(),
        ]
    }

    static func makeCategoryResultsSet() -> [CoreSearchResultStub] {
        [
            CoreSearchResultStub.makePlace(),
            CoreSearchResultStub.makeAddress(),
            CoreSearchResultStub.makePOI(),
        ]
    }

    static func makeSuggestionTypeQuery() -> CoreSearchResultStub {
        CoreSearchResultStub(id: "recursion", mapboxId: "", type: .query, centerLocation: nil)
    }

    static func makeCategory() -> CoreSearchResultStub {
        CoreSearchResultStub(
            id: UUID().uuidString,
            mapboxId: "",
            type: .category,
            names: ["Bar"],
            languages: ["en"],
            categories: ["cafe"],
            icon: Maki.cafe.name
        )
    }

    static func makePlace() -> CoreSearchResultStub {
        let center = CLLocation(latitude: 12.0000, longitude: 10.0000)
        let result = CoreSearchResultStub(
            id: UUID().uuidString,
            mapboxId: "",
            type: .place,
            names: ["Some Place Name"],
            languages: ["en"],
            centerLocation: center,
            categories: ["cafe"],
            icon: Maki.alcoholShop.name,
            boundingBox: .init(min: .sample1, max: .sample2)
        )
        return result
    }

    static func makeAddress() -> CoreSearchResultStub {
        let result = CoreSearchResultStub(
            id: UUID().uuidString,
            mapboxId: "",
            type: .address,
            names: ["Some Place Name"],
            languages: ["en"],
            centerLocation: .sample1,
            categories: ["address", "location"],
            icon: Maki.alcoholShop.name
        )
        return result
    }

    static func makePOI() -> CoreSearchResultStub {
        let center = CLLocation(latitude: 12.0000, longitude: 10.0000)
        let address = CoreAddress(
            houseNumber: "55",
            street: "some POI street",
            neighborhood: nil,
            locality: nil,
            postcode: nil,
            place: nil,
            district: "poi-land",
            region: CoreSearchAddressRegion(
                name: "poi-region",
                regionCode: nil,
                regionCodeFull: nil
            ),
            country: CoreSearchAddressCountry(
                name: "poi-country",
                countryCode: nil,
                countryCodeAlpha3: nil
            ),
            block: nil
        )
        let result = CoreSearchResultStub(
            id: UUID().uuidString,
            mapboxId: "",
            type: .place,
            names: ["Some Place Name"],
            languages: ["en"],
            addresses: [address],
            centerLocation: center,
            categories: ["poi"],
            icon: Maki.viewpoint.name
        )
        return result
    }

    static func makeBrand() -> CoreSearchResultStub {
        CoreSearchResultStub(
            id: UUID().uuidString,
            mapboxId: "aaaqqqww",
            type: .brand,
            names: ["SampleBrand"],
            languages: ["en"],
            centerLocation: .sample1,
            categories: ["address", "location"],
            brand: ["Sample Brand"],
            brandId: "sample-brand-id",
            externalIds: ["external-id-key": "external-id-value"]
        )
    }

    static func makeFavorite() -> CoreSearchResultStub {
        let center = CLLocation(latitude: 12.0000, longitude: 10.0000)
        let address = CoreAddress(
            houseNumber: "5",
            street: "some Favorite street",
            neighborhood: nil,
            locality: nil,
            postcode: nil,
            place: nil,
            district: "pizza-land",
            region: CoreSearchAddressRegion(
                name: "pizza-region",
                regionCode: nil,
                regionCodeFull: nil
            ),
            country: CoreSearchAddressCountry(
                name: "pizza-country",
                countryCode: nil,
                countryCodeAlpha3: nil
            ),
            block: nil
        )
        let result = CoreSearchResultStub(
            id: UUID().uuidString,
            mapboxId: "",
            type: .place,
            names: ["Some Place Name"],
            languages: ["en"],
            addresses: [address],
            centerLocation: center,
            categories: ["pizza", "cafe"],
            icon: Maki.fastFood.name
        )
        return result
    }

    static func makeHistory() -> CoreSearchResultStub {
        let center = CLLocation(latitude: 12.0000, longitude: 10.0000)
        let address = CoreAddress(
            houseNumber: "15",
            street: "history street",
            neighborhood: nil,
            locality: nil,
            postcode: nil,
            place: nil,
            district: "history-land",
            region: CoreSearchAddressRegion(
                name: "history-region",
                regionCode: nil,
                regionCodeFull: nil
            ),
            country: CoreSearchAddressCountry(
                name: "history-country",
                countryCode: nil,
                countryCodeAlpha3: nil
            ),
            block: nil
        )
        let result = CoreSearchResultStub(
            id: UUID().uuidString,
            mapboxId: "",
            type: .place,
            names: ["Some Place Name"],
            languages: ["en"],
            addresses: [address],
            centerLocation: center,
            categories: ["history", "other"],
            icon: Maki.fastFood.name
        )
        return result
    }
}
