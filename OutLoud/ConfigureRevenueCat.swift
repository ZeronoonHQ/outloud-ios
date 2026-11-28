//
//  ConfigureRevenueCat.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import Supabase
import RevenueCat

func configureRevenueCat() {
    Task {
        if let user = try? await supabase.auth.session.user {
            let userID = user.id.uuidString
            Purchases.logLevel = .debug
            Purchases.configure(withAPIKey: AppConfig.revenueCatAPIKey, appUserID: userID)
        } else {
            Purchases.configure(withAPIKey: AppConfig.revenueCatAPIKey)
        }
    }
}
