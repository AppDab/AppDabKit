import AppDabServices

public struct GetTestFlightCrashFeedbackAction: AutomationAction {
    public static let descriptor = AutomationActionDescriptor(
        id: .getTestFlightCrashFeedback,
        title: "Get TestFlight Crash Feedback",
        description: "Read a TestFlight crash submission for the selected app.",
        inputSchema: Schema.testFlightCrashFeedbackInput,
        outputSchema: Schema.object(properties: ["submission": Schema.testFlightCrashFeedbackOutput], required: ["submission"]),
        outputType: "testFlightCrashFeedback",
        safety: .read,
    )

    public init() {}

    public func perform(input: GetTestFlightCrashFeedbackInput, dataProvider: any AutomationDataProviding) async throws -> TestFlightCrashFeedback {
        try await dataProvider.testFlightCrashFeedback().getSubmission(accountID: input.accountID, appID: input.appID, submissionID: input.submissionID)
    }

    public func summary(for output: TestFlightCrashFeedback) -> String {
        "Fetched crash feedback \(output.id)."
    }

    public func data(for output: TestFlightCrashFeedback) throws -> JSONValue {
        try .object(["submission": .fromEncodable(output)])
    }
}
