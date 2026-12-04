@testable import AppDabServices
import BagbutikAppStoreModels
import Foundation
import Testing

struct TestFlightCrashFeedbackServiceTests {
    @Test func crashFeedbackRequiresTheExpectedApp() throws {
        let response = try JSONDecoder().decode(BuildResponse.self, from: Data("""
        {
          "data": {
            "type": "builds", "id": "build-1",
            "relationships": { "app": { "data": { "type": "apps", "id": "app-1" } } }
          },
          "links": { "self": "https://api.appstoreconnect.apple.com/v1/builds/build-1" }
        }
        """.utf8))

        try TestFlightCrashFeedbackService.validateOwner(of: response, appID: "app-1")
        let unavailable = ServiceError.upstream("This crash report is unavailable for the selected app.")
        #expect(throws: unavailable) {
            try TestFlightCrashFeedbackService.validateOwner(of: response, appID: "app-2")
        }
        let missingOwner = BuildResponse(data: .init(id: "build-1"), links: response.links)
        #expect(throws: unavailable) {
            try TestFlightCrashFeedbackService.validateOwner(of: missingOwner, appID: "app-1")
        }
    }
}
