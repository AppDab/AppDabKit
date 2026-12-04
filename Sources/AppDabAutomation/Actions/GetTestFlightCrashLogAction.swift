import AppDabServices

public struct GetTestFlightCrashLogAction: AutomationAction {
    public struct Output: Codable, Equatable, Sendable {
        public let submissionID: String
        public let logText: String?
    }

    public static let descriptor = AutomationActionDescriptor(
        id: .getTestFlightCrashLog,
        title: "Get TestFlight Crash Log",
        description: "Read the crash log for a TestFlight submission when App Store Connect provides one.",
        inputSchema: Schema.testFlightCrashFeedbackInput,
        outputSchema: Schema.object(properties: [
            "submissionID": Schema.outputString, "logText": Schema.outputString,
        ], required: ["submissionID"]),
        outputType: "testFlightCrashLog",
        safety: .read,
    )

    public init() {}

    public func perform(input: GetTestFlightCrashFeedbackInput, dataProvider: any AutomationDataProviding) async throws -> Output {
        let text = try await dataProvider.testFlightCrashFeedback().getCrashLog(accountID: input.accountID, appID: input.appID, submissionID: input.submissionID)
        return .init(submissionID: input.submissionID, logText: text)
    }

    public func summary(for output: Output) -> String {
        if output.logText?.isEmpty == false {
            return "Fetched crash log for \(output.submissionID)."
        }
        return "No crash log available for \(output.submissionID)."
    }

    public func data(for output: Output) throws -> JSONValue {
        try JSONValue.fromEncodable(output)
    }
}
