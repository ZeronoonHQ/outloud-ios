//
//  AppConfig.swift
//  OutLoud
//
//  Keys and backend URLs, read from Info.plist. Info.plist gets them from build settings defined in
//  Secrets.xcconfig (gitignored; copy Secrets.example.xcconfig), which Config.xcconfig includes.
//

import Foundation

enum AppConfig {
    static let supabaseURL = url("SUPABASE_URL")
    static let supabaseAnonKey = string("SUPABASE_ANON_KEY")
    static let openAIAPIKey = string("OPENAI_API_KEY")
    static let revenueCatAPIKey = string("REVENUECAT_API_KEY")
    static let superwallAPIKey = string("SUPERWALL_API_KEY")
    static let vapiPublicKey = string("VAPI_PUBLIC_KEY")
    static let vapiAssistantID = string("VAPI_ASSISTANT_ID")
    static let privacyPolicyURL = url("PRIVACY_POLICY_URL")
    /// Optional: server endpoint that deletes the signed-in user's data and auth account.
    static let deleteAccountURL: URL? = URL(string: string("DELETE_ACCOUNT_URL", required: false))

    private static func string(_ key: String, required: Bool = true) -> String {
        let value = (Bundle.main.object(forInfoDictionaryKey: key) as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if required && value.isEmpty {
            fatalError("\(key) is not set. Copy Secrets.example.xcconfig to Secrets.xcconfig and fill it in.")
        }
        return value
    }

    private static func url(_ key: String) -> URL {
        guard let url = URL(string: string(key)) else {
            fatalError("\(key) is not a valid URL. Check Secrets.xcconfig (write https:/$()/host, see the example).")
        }
        return url
    }
}
