import AppDabServices

/// Adapts AppDabServices and an account store to the automation data interface.
public struct ServiceAutomationDataProvider: AutomationDataProviding {
    private let services: any ServiceProviding
    private let storedAccounts: any AutomationAccountStoring

    public init(services: any ServiceProviding, accountStore: any AutomationAccountStoring) {
        self.services = services
        storedAccounts = accountStore
    }

    public func versionMedia() throws -> any VersionMediaServing {
        services.versionMediaService
    }

    public func accountStore() throws -> any AutomationAccountStoring {
        storedAccounts
    }

    public func listAccounts() async throws -> [AccountSummary] {
        try await services.accountProvider.listAccounts()
    }

    public func verifyAccount(accountID: String) async throws -> AccountVerification {
        try await services.accountProvider.verifyAccount(accountID: accountID)
    }

    public func listApps(accountID: String, pagination: PaginationRequest) async throws -> AppList {
        try await services.appCatalogService.listApps(accountID: accountID, pagination: pagination)
    }

    public func getApp(accountID: String, appID: String) async throws -> AppDetail {
        try await services.appCatalogService.getApp(accountID: accountID, appID: appID)
    }

    public func listAppVersions(accountID: String, appID: String, filter: AppVersionFilter, pagination: PaginationRequest) async throws -> AppVersionList {
        try await services.appCatalogService.listAppVersions(accountID: accountID, appID: appID, filter: filter, pagination: pagination)
    }

    public func getAppVersion(accountID: String, appID: String, versionID: String) async throws -> AppVersion {
        try await services.appCatalogService.getAppVersion(accountID: accountID, appID: appID, versionID: versionID)
    }

    public func listBuilds(accountID: String, appID: String, pagination: PaginationRequest, sort: BuildListSort) async throws -> BuildList {
        try await services.buildService.listBuilds(accountID: accountID, appID: appID, pagination: pagination, sort: sort)
    }

    public func getBuild(accountID: String, buildID: String) async throws -> BuildSummary {
        try await services.buildService.getBuild(accountID: accountID, buildID: buildID)
    }

    public func buildSnapshot(accountID: String, buildID: String, scope: BuildTestFlightSnapshotScope) async throws -> BuildTestFlightSnapshot {
        try await services.buildTestFlightService.buildSnapshot(accountID: accountID, buildID: buildID, scope: scope)
    }

    public func mutateBuild(accountID: String, buildID: String, mutation: BuildTestFlightMutation) async throws -> BuildSummary {
        try await services.buildTestFlightService.mutateBuild(accountID: accountID, buildID: buildID, mutation: mutation)
    }

    public func setBuildExportCompliance(accountID: String, request: BuildExportComplianceRequest) async throws -> BuildExportComplianceResult {
        try await services.buildExportComplianceService.setBuildExportCompliance(accountID: accountID, request: request)
    }

    public func getBetaBuildLocalization(accountID: String, localizationID: String) async throws -> BetaBuildLocalizationSummary {
        try await services.buildTestFlightService.getBetaBuildLocalization(accountID: accountID, localizationID: localizationID)
    }

    public func updateBetaBuildLocalization(accountID: String, localizationID: String, whatsNew: String) async throws -> BetaBuildLocalizationSummary {
        try await services.buildTestFlightService.updateBetaBuildLocalization(accountID: accountID, localizationID: localizationID, whatsNew: whatsNew)
    }

    public func betaGroupTesterMembership(accountID: String, betaGroupID: String, testerID: String) async throws -> BetaGroupTesterMembership {
        try await services.betaGroupTesterService.membership(accountID: accountID, betaGroupID: betaGroupID, testerID: testerID)
    }

    public func listBetaGroups(accountID: String, appID: String, pagination: PaginationRequest) async throws -> BetaGroupList {
        try await services.betaGroupService.listBetaGroups(accountID: accountID, appID: appID, pagination: pagination)
    }

    public func getBetaGroup(accountID: String, betaGroupID: String) async throws -> BetaGroupSummary {
        try await services.betaGroupService.getBetaGroup(accountID: accountID, betaGroupID: betaGroupID)
    }

    public func createBetaGroup(accountID: String, appID: String, name: String, isInternalGroup: Bool, hasAccessToAllBuilds: Bool?) async throws -> BetaGroupSummary {
        try await services.betaGroupService.createBetaGroup(accountID: accountID, appID: appID, name: name, isInternalGroup: isInternalGroup, hasAccessToAllBuilds: hasAccessToAllBuilds)
    }

    public func updateBetaGroup(accountID: String, betaGroupID: String, changes: BetaGroupChanges) async throws -> BetaGroupSummary {
        try await services.betaGroupService.updateBetaGroup(accountID: accountID, betaGroupID: betaGroupID, changes: changes)
    }

    public func deleteBetaGroup(accountID: String, betaGroupID: String) async throws {
        try await services.betaGroupService.deleteBetaGroup(accountID: accountID, betaGroupID: betaGroupID)
    }

    public func betaGroupExists(accountID: String, betaGroupID: String) async throws -> Bool {
        try await services.betaGroupService.betaGroupExists(accountID: accountID, betaGroupID: betaGroupID)
    }

    public func betaGroupBuildMembership(accountID: String, betaGroupID: String, buildID: String) async throws -> BetaGroupBuildMembership {
        try await services.betaGroupService.buildMembership(accountID: accountID, betaGroupID: betaGroupID, buildID: buildID)
    }

    public func mutateBetaGroupBuild(accountID: String, betaGroupID: String, buildID: String, add: Bool) async throws -> BetaGroupBuildMembership {
        try await services.betaGroupService.mutateBuildMembership(accountID: accountID, betaGroupID: betaGroupID, buildID: buildID, add: add)
    }

    public func listBetaAppLocalizations(accountID: String, appID: String) async throws -> [BetaAppLocalizationSummary] {
        try await services.betaAppTestingService.listLocalizations(accountID: accountID, appID: appID)
    }

    public func getBetaAppLocalization(accountID: String, localizationID: String) async throws -> BetaAppLocalizationSummary {
        try await services.betaAppTestingService.getLocalization(accountID: accountID, localizationID: localizationID)
    }

    public func createBetaAppLocalization(accountID: String, appID: String, locale: String) async throws -> BetaAppLocalizationSummary {
        try await services.betaAppTestingService.createLocalization(accountID: accountID, appID: appID, locale: locale)
    }

    public func updateBetaAppLocalization(accountID: String, localizationID: String, changes: BetaAppLocalizationChanges) async throws -> BetaAppLocalizationSummary {
        try await services.betaAppTestingService.updateLocalization(accountID: accountID, localizationID: localizationID, changes: changes)
    }

    public func deleteBetaAppLocalization(accountID: String, localizationID: String) async throws {
        try await services.betaAppTestingService.deleteLocalization(accountID: accountID, localizationID: localizationID)
    }

    public func getBetaAppReviewDetail(accountID: String, appID: String) async throws -> BetaAppReviewDetailSummary {
        try await services.betaAppTestingService.getReviewDetail(accountID: accountID, appID: appID)
    }

    public func updateBetaAppReviewDetail(accountID: String, appID: String, changes: BetaAppReviewDetailChanges) async throws -> BetaAppReviewDetailSummary {
        try await services.betaAppTestingService.updateReviewDetail(accountID: accountID, appID: appID, changes: changes)
    }

    public func getBetaLicenseAgreement(accountID: String, appID: String) async throws -> BetaLicenseAgreementSummary {
        try await services.betaAppTestingService.getLicenseAgreement(accountID: accountID, appID: appID)
    }

    public func updateBetaLicenseAgreement(accountID: String, agreementID: String, agreementText: String) async throws -> BetaLicenseAgreementSummary {
        try await services.betaAppTestingService.updateLicenseAgreement(accountID: accountID, agreementID: agreementID, agreementText: agreementText)
    }

    public func mutateBetaGroupTester(accountID: String, betaGroupID: String, mutation: BetaGroupTesterMutation) async throws -> BetaGroupTesterMembership {
        try await services.betaGroupTesterService.mutate(accountID: accountID, betaGroupID: betaGroupID, mutation: mutation)
    }

    public func listBetaTesters(accountID: String, scope: BetaTesterScope, pagination: PaginationRequest) async throws -> BetaTesterList {
        try await services.betaGroupTesterService.listBetaTesters(accountID: accountID, scope: scope, pagination: pagination)
    }

    public func inviteBetaTester(accountID: String, email: String, firstName: String?, lastName: String?, destination: BetaTesterDestination) async throws -> BetaTesterSummary {
        try await services.betaGroupTesterService.inviteBetaTester(accountID: accountID, email: email, firstName: firstName, lastName: lastName, destination: destination)
    }

    public func sendBetaTesterInvitation(accountID: String, appID: String, testerID: String) async throws -> BetaTesterSummary {
        try await services.betaGroupTesterService.sendBetaTesterInvitation(accountID: accountID, appID: appID, testerID: testerID)
    }

    public func createAppVersion(
        accountID: String,
        appID: String,
        platform: String,
        version: String,
    ) async throws -> AppDabServices.AppVersion {
        try await services.appCatalogService.createAppVersion(
            accountID: accountID,
            appID: appID,
            platform: platform,
            version: version,
        )
    }

    public func testFlightScreenshotFeedback() throws -> any TestFlightScreenshotFeedbackServing {
        guard let service = services.testFlightScreenshotFeedbackService else {
            throw ServiceError.upstream("TestFlight screenshot feedback is unavailable for these services.")
        }
        return service
    }

    public func testFlightCrashFeedback() throws -> any TestFlightCrashFeedbackServing {
        guard let service = services.testFlightCrashFeedbackService else {
            throw ServiceError.upstream("TestFlight crash feedback is unavailable for these services.")
        }
        return service
    }

    public func listCustomerReviews(accountID: String, appID: String, pagination: PaginationRequest) async throws -> ReviewList {
        try await services.customerReviewService.listCustomerReviews(accountID: accountID, appID: appID, pagination: pagination)
    }

    public func getCustomerReview(accountID: String, reviewID: String) async throws -> CustomerReview {
        try await services.customerReviewService.getCustomerReview(accountID: accountID, reviewID: reviewID)
    }

    public func listXcodeCloudWorkflows(accountID: String, appID: String, pagination: PaginationRequest) async throws -> XcodeCloudWorkflowList {
        try await services.xcodeCloudService.listWorkflows(accountID: accountID, appID: appID, pagination: pagination)
    }

    public func getXcodeCloudWorkflow(accountID: String, workflowID: String) async throws -> XcodeCloudWorkflow {
        try await services.xcodeCloudService.getWorkflow(accountID: accountID, workflowID: workflowID)
    }

    public func listXcodeCloudGitReferences(accountID: String, repositoryID: String, pagination: PaginationRequest) async throws -> XcodeCloudGitReferenceList {
        try await services.xcodeCloudService.listGitReferences(accountID: accountID, repositoryID: repositoryID, pagination: pagination)
    }

    public func getXcodeCloudGitReference(accountID: String, gitReferenceID: String) async throws -> XcodeCloudGitReference {
        try await services.xcodeCloudService.getGitReference(accountID: accountID, gitReferenceID: gitReferenceID)
    }

    public func startXcodeCloudBuild(accountID: String, request: XcodeCloudBuildRequest) async throws -> XcodeCloudBuildRun {
        try await services.xcodeCloudService.startBuild(accountID: accountID, request: request)
    }

    public func getXcodeCloudBuild(accountID: String, buildRunID: String) async throws -> XcodeCloudBuildRun {
        try await services.xcodeCloudService.getBuildRun(accountID: accountID, buildRunID: buildRunID)
    }
}
