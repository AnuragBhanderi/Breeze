import XCTest
@testable import Breeze

final class FavoritesStoreTests: XCTestCase {

    @MainActor
    func testToggleAddsThenRemoves() {
        let store = FavoritesStore(defaults: isolatedDefaults())

        XCTAssertFalse(store.isFavorite(.sample))
        store.toggle(.sample)
        XCTAssertTrue(store.isFavorite(.sample))
        store.toggle(.sample)
        XCTAssertFalse(store.isFavorite(.sample))
    }

    @MainActor
    func testFavoritesPersistAcrossInstances() {
        let defaults = isolatedDefaults()
        let store = FavoritesStore(defaults: defaults)
        store.toggle(.sample)

        let reloaded = FavoritesStore(defaults: defaults)

        XCTAssertTrue(reloaded.isFavorite(.sample))
        XCTAssertEqual(reloaded.locations.count, 1)
    }

    /// A fresh, per-test UserDefaults suite so tests never touch real storage.
    private func isolatedDefaults() -> UserDefaults {
        UserDefaults(suiteName: "test-\(UUID().uuidString)")!
    }
}
