extension Schema {
    static let testFlightCrashFeedbackInput = object(properties: [
        "accountID": string(description: "The AppDab account identifier."),
        "appID": string(description: "The App Store Connect app identifier."),
        "submissionID": string(description: "The App Store Connect crash submission identifier."),
    ], required: ["accountID", "appID", "submissionID"])

    static let testFlightCrashFeedbackOutput = object(properties: [
        "id": outputString, "comment": outputString, "createdDate": outputDate,
        "buildNumber": outputString, "version": outputString,
        "deviceModel": outputString, "osVersion": outputString, "testerEmail": outputString,
    ], required: ["id"])
}
