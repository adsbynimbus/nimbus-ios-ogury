//
//  NimbusError+Ogury.swift
//  NimbusOguryKit
//  Created on 11/19/26
//  Copyright © 2026 Nimbus Advertising Solutions Inc. All rights reserved.
//

import NimbusKit

extension NimbusError.Domain {
    static let ogury = Self(rawValue: "ogury")
}

extension NimbusError {
    static func ogury(reason: Reason = .failure, stage: Stage, detail: String? = nil) -> NimbusError {
        NimbusError(reason: reason, domain: .ogury, stage: stage, detail: detail)
    }
}
