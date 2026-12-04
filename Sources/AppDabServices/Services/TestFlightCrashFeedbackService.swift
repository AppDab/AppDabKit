import BagbutikAppStore
import BagbutikAppStoreModels
import BagbutikCore
import BagbutikModelsShared
import BagbutikTestFlight
import BagbutikTestFlightModels
import ConnectAccounts
import Foundation

public struct TestFlightCrashFeedback: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let comment: String?
    public let createdDate: Date?
    public let buildNumber: String?
    public let version: String?
    public let deviceModel: String?
    public let osVersion: String?
    public let testerEmail: String?

    public init(
        id: String, comment: String? = nil, createdDate: Date? = nil, buildNumber: String? = nil,
        version: String? = nil, deviceModel: String? = nil, osVersion: String? = nil, testerEmail: String? = nil,
    ) {
        self.id = id
        self.comment = comment
        self.createdDate = createdDate
        self.buildNumber = buildNumber
        self.version = version
        self.deviceModel = deviceModel
        self.osVersion = osVersion
        self.testerEmail = testerEmail
    }
}

public struct TestFlightCrashFeedbackList: Codable, Equatable, Sendable {
    public let submissions: [TestFlightCrashFeedback]
    public let pagination: PaginationMetadata

    public init(submissions: [TestFlightCrashFeedback], pagination: PaginationMetadata) {
        self.submissions = submissions
        self.pagination = pagination
    }
}

public protocol TestFlightCrashFeedbackServing: Sendable {
    func listSubmissions(accountID: String, appID: String, pagination: PaginationRequest) async throws -> TestFlightCrashFeedbackList
    func getSubmission(accountID: String, appID: String, submissionID: String) async throws -> TestFlightCrashFeedback
    func getCrashLog(accountID: String, appID: String, submissionID: String) async throws -> String?
}

public struct TestFlightCrashFeedbackService: TestFlightCrashFeedbackServing {
    private let accountProvider: any APIKeyProviding

    public init(accountProvider: any APIKeyProviding) {
        self.accountProvider = accountProvider
    }

    public func listSubmissions(
        accountID: String, appID: String, pagination: PaginationRequest = .init(),
    ) async throws -> TestFlightCrashFeedbackList {
        guard !appID.isEmpty else { throw ServiceError.invalidArguments("Argument appID must be a nonempty string.") }
        let limit = try pagination.resolvedLimit()
        let request: Request<BetaFeedbackCrashSubmissionsResponse, ErrorResponse> = try .listBetaFeedbackCrashSubmissionsForAppV1(
            id: appID, includes: [.build], sorts: [.createdDateDescending], limit: limit,
        ).withPaginationCursor(pagination.validatedCursor())
        let key = try await accountProvider.apiKey(forAccountID: accountID)
        do {
            let response = try await BagbutikService(jwt: key.jwt).request(request)
            return try .init(
                submissions: response.data.map { Self.submission($0, build: response.getBuild(for: $0)) },
                pagination: BuildService.paginationMetadata(
                    limit: limit, total: response.meta?.paging.total,
                    nextCursor: PaginationCursor.extract(from: response.links.next),
                ),
            )
        } catch {
            throw try ServiceError.classify(error)
        }
    }

    public func getSubmission(accountID: String, appID: String, submissionID: String) async throws -> TestFlightCrashFeedback {
        let service = try await service(accountID: accountID, appID: appID, submissionID: submissionID)
        do {
            let (feedback, build) = try await checkedSubmission(service: service, appID: appID, submissionID: submissionID)
            return Self.submission(feedback.data, build: build.data, version: build.getPreReleaseVersion()?.attributes?.version)
        } catch {
            throw try ServiceError.classify(error)
        }
    }

    /// Returns nil when App Store Connect provides a crash-log resource without log text.
    public func getCrashLog(accountID: String, appID: String, submissionID: String) async throws -> String? {
        let service = try await service(accountID: accountID, appID: appID, submissionID: submissionID)
        do {
            _ = try await checkedSubmission(service: service, appID: appID, submissionID: submissionID)
            let log = try await service.request(.getCrashLogForBetaFeedbackCrashSubmissionV1(id: submissionID))
            return log.data.attributes?.logText
        } catch {
            throw try ServiceError.classify(error)
        }
    }

    private func service(accountID: String, appID: String, submissionID: String) async throws -> BagbutikService {
        guard !appID.isEmpty, !submissionID.isEmpty else {
            throw ServiceError.invalidArguments("Arguments appID and submissionID must be nonempty strings.")
        }
        let key = try await accountProvider.apiKey(forAccountID: accountID)
        return BagbutikService(jwt: key.jwt)
    }

    private func checkedSubmission(
        service: BagbutikService, appID: String, submissionID: String,
    ) async throws -> (BetaFeedbackCrashSubmissionResponse, BuildResponse) {
        let feedback = try await service.request(.getBetaFeedbackCrashSubmissionV1(id: submissionID, includes: [.build]))
        guard let buildID = feedback.data.relationships?.build?.data?.id ?? feedback.getBuild()?.id, !buildID.isEmpty else {
            throw ServiceError.upstream("App Store Connect did not return the crash feedback’s build.")
        }
        let build = try await service.request(.getBuildV1(id: buildID, includes: [.app, .preReleaseVersion]))
        try Self.validateOwner(of: build, appID: appID)
        return (feedback, build)
    }

    static func validateOwner(of build: BuildResponse, appID: String) throws {
        guard let owner = build.data.relationships?.app?.data?.id ?? build.getApp()?.id, owner == appID else {
            throw ServiceError.upstream("This crash report is unavailable for the selected app.")
        }
    }

    static func submission(
        _ resource: BetaFeedbackCrashSubmission, build: Build?, version: String? = nil,
    ) -> TestFlightCrashFeedback {
        let attributes = resource.attributes
        return .init(
            id: resource.id, comment: attributes?.comment, createdDate: attributes?.createdDate,
            buildNumber: build?.attributes?.version, version: version, deviceModel: attributes?.deviceModel,
            osVersion: attributes?.osVersion, testerEmail: attributes?.email,
        )
    }
}
