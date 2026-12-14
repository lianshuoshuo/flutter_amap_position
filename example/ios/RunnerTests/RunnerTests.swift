import CoreLocation
import XCTest
@testable import flutter_amap_position

final class RunnerTests: XCTestCase {
    func testMapCoordinatesUseTheSDKRegionWithoutAssumingWGS84Outside() {
        let beijing = CLLocationCoordinate2D(latitude: 39.90923, longitude: 116.397428)
        let london = CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278)
        XCTAssertEqual(FlutterAmapPositionPlugin.coordinateSystem(for: beijing), "GCJ02")
        XCTAssertEqual(FlutterAmapPositionPlugin.coordinateSystem(for: london), "UNKNOWN")
    }

    func testExampleDeclaresWhenInUseLocationPermission() {
        let usage = Bundle.main.object(forInfoDictionaryKey: "NSLocationWhenInUseUsageDescription") as? String
        XCTAssertFalse(usage?.isEmpty ?? true)
    }
}
