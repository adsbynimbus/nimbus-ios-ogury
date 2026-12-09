//
//  OguryRequestInterceptor.swift
//  NimbusOguryKit
//  Created on 11/18/26
//  Copyright © 2026 Nimbus Advertising Solutions Inc. All rights reserved.
//

import Foundation
import NimbusKit

final class OguryRequestInterceptor {
    
    private let bridge: OguryRequestBridgeType

    init(bridge: OguryRequestBridgeType = OguryRequestBridge()) {
        self.bridge = bridge
    }
}

extension OguryRequestInterceptor: NimbusRequest.Interceptor {
    public func modifyRequest(request: NimbusRequest) async throws -> [NimbusRequest.Delta] {
        let bidToken = try await bridge.bidToken()
        try Task.checkCancellation()
        
        return [.init(target: .user, key: "ogury_buyeruid", value: bidToken)]
    }
}
