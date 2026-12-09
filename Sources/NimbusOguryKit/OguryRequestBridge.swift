//
//  OguryRequestBridge.swift
//  NimbusOguryKit
//  Created on 11/19/26
//  Copyright © 2026 Nimbus Advertising Solutions Inc. All rights reserved.
//

import OguryAds
import NimbusKit

protocol OguryRequestBridgeType: Sendable {
    func bidToken() async throws -> String
}

final class OguryRequestBridge: OguryRequestBridgeType {
    func bidToken() async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            OguryBidTokenService.bidToken { @Sendable token, error in
                guard let token, error == nil else {
                    let reason = error?.localizedDescription ?? "unknown"
                    
                    continuation.resume(throwing: NimbusError.ogury(stage: .request, detail: "Couldn't fetch bid token: \(reason)"))
                    return
                }
                
                continuation.resume(returning: token)
            }
        }
    }
}
