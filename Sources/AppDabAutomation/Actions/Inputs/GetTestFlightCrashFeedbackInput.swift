import AppDabServices

public struct GetTestFlightCrashFeedbackInput: AutomationActionInput {
    public let accountID: String
    public let appID: String
    public let submissionID: String

    public init(accountID: String, appID: String, submissionID: String) {
        self.accountID = accountID
        self.appID = appID
        self.submissionID = submissionID
    }

    public init(arguments: [String: JSONValue]) throws(AutomationActionError) {
        let arguments = try Arguments(arguments, allowedKeys: ["accountID", "appID", "submissionID"])
        accountID = try arguments.requiredString("accountID")
        appID = try arguments.requiredString("appID")
        submissionID = try arguments.requiredString("submissionID")
    }

    public func validate() throws(AutomationActionError) {
        guard !accountID.isEmpty else {
            throw .invalidArguments("Argument accountID must be a nonempty string.")
        }
        guard !appID.isEmpty else {
            throw .invalidArguments("Argument appID must be a nonempty string.")
        }
        guard !submissionID.isEmpty else {
            throw .invalidArguments("Argument submissionID must be a nonempty string.")
        }
    }
}
