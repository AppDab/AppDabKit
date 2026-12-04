/// A collection of App Store Connect services and their account provider.
///
/// Implement this protocol to provide alternate service implementations to
/// automation consumers.
public protocol ServiceProviding: Sendable {
    var xcodeCloudService: any XcodeCloudServing { get }
    var versionMediaService: any VersionMediaServing { get }
    var accountProvider: any AccountProviding { get }
    var appCatalogService: any AppCatalogServing { get }
    var buildService: any BuildServing { get }
    var buildExportComplianceService: any BuildExportComplianceServing { get }
    var buildTestFlightService: any BuildTestFlightServing { get }
    var betaGroupTesterService: any BetaGroupTesterServing { get }
    var betaGroupService: any BetaGroupServing { get }
    var betaAppTestingService: any BetaAppTestingServing { get }
    var customerReviewService: any CustomerReviewServing { get }
    var testFlightScreenshotFeedbackService: (any TestFlightScreenshotFeedbackServing)? { get }
    var testFlightCrashFeedbackService: (any TestFlightCrashFeedbackServing)? { get }
}

public extension ServiceProviding {
    var testFlightCrashFeedbackService: (any TestFlightCrashFeedbackServing)? {
        nil
    }

    var testFlightScreenshotFeedbackService: (any TestFlightScreenshotFeedbackServing)? {
        nil
    }

    var versionMediaService: any VersionMediaServing {
        UnavailableVersionMediaService()
    }
}
