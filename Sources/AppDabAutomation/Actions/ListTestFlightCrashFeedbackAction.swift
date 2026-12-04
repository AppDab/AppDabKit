import AppDabServices

public struct ListTestFlightCrashFeedbackAction: AutomationAction {
    public static let descriptor = AutomationActionDescriptor(
        id: .listTestFlightCrashFeedback,
        title: "List TestFlight Crash Feedback",
        description: "List an app's TestFlight crash feedback, newest first. Follow pagination to read every submission.",
        inputSchema: Schema.object(properties: [
            "accountID": Schema.string(description: "The AppDab account identifier."),
            "appID": Schema.string(description: "The App Store Connect app identifier."),
            "cursor": Schema.paginationCursor,
            "limit": Schema.integer(
                description: "Maximum submissions to return, from 1 through 200.",
                minimum: 1,
                maximum: PaginationRequest.maximumLimit,
                default: PaginationRequest.defaultLimit,
            ),
        ], required: ["accountID", "appID"]),
        outputSchema: Schema.object(properties: [
            "submissions": Schema.array(items: Schema.testFlightCrashFeedbackOutput),
            "pagination": Schema.paginationOutput,
        ], required: ["submissions", "pagination"]),
        outputType: "testFlightCrashFeedbackList",
        safety: .read,
    )

    public init() {}

    public func perform(input: ListTestFlightCrashFeedbackInput, dataProvider: any AutomationDataProviding) async throws -> TestFlightCrashFeedbackList {
        try await dataProvider.testFlightCrashFeedback().listSubmissions(accountID: input.accountID, appID: input.appID, pagination: input.pagination)
    }

    public func summary(for output: TestFlightCrashFeedbackList) -> String {
        "Found \(output.submissions.count) submissions."
    }

    public func data(for output: TestFlightCrashFeedbackList) throws -> JSONValue {
        try JSONValue.fromEncodable(output)
    }
}
