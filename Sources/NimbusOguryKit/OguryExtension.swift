//
//  OguryExtension.swift
//  NimbusOguryKit
//  Created on 11/18/26
//  Copyright © 2026 Nimbus Advertising Solutions Inc. All rights reserved.
//

import NimbusKit
import OgurySdk
import UIKit

/// Nimbus extension for Ogury.
///
/// Enables Ogury rendering when included in `Nimbus.initialize(...)`.
/// Supports dynamic enable/disable at runtime.
///
/// ### Notes:
///   - Instantiate within the `Nimbus.initialize` block; the extension is installed and enabled automatically.
///   - Disable rendering with `OguryExtension.disable()`.
///   - Re-enable rendering with `OguryExtension.enable()`.
public struct OguryExtension: NimbusRequestExtension, NimbusRenderExtension {
    @_documentation(visibility: internal)
    public var interceptor: any NimbusRequest.Interceptor
    
    @_documentation(visibility: internal)
    public var enabled = true
    
    @_documentation(visibility: internal)
    public var network: String { "ogurysdk" }
    
    @_documentation(visibility: internal)
    public var controllerType: AdController.Type { OguryAdController.self }
    
    /// Creates an Ogury extension.
    ///
    /// - Parameter assetKey: Ogury Asset Key. If provided, Nimbus initializes the Ogury SDK automatically.
    ///
    /// ##### Usage
    /// ```swift
    /// Nimbus.initialize(publisher: "<publisher>", apiKey: "<apiKey>") {
    ///     OguryExtension(assetKey: "<assetKey>") // Enables Ogury rendering
    /// }
    /// ```
    public init(assetKey: String? = nil) {
        interceptor = OguryRequestInterceptor()
        
        guard let assetKey else {
            Nimbus.Log.lifecycle.debug("Skipping Ogury SDK initialization, assetKey was not provided")
            return
        }
        
        // @Sendable keeps this closure nonisolated, so it's safe whichever thread Ogury calls it on.
        Ogury.start(with: assetKey) { @Sendable success, error in
            if success {
                Nimbus.Log.lifecycle.debug("Ogury SDK initialization completed")
            } else {
                Nimbus.Log.lifecycle.debug("Ogury SDK initialization failed, error: \(error?.localizedDescription ?? "unknown")")
            }
        }
    }
    
    @_documentation(visibility: internal)
    public func coppaDidChange(coppa: Bool) {
        Ogury.applyChildPrivacy(coppa ? .underCoppaTrue : .underCoppaFalse)
    }
}
