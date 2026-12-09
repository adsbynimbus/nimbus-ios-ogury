//
//  OguryRequestInterceptorTests.swift
//  NimbusOguryKitTests
//  Created on 11/23/26
//  Copyright © 2026 Nimbus Advertising Solutions Inc. All rights reserved.
//

@testable import NimbusOguryKit
@testable import NimbusKit
import Testing

@Suite("Ogury request interceptor tests")
struct OguryRequestInterceptorTests {

    let interceptor = OguryRequestInterceptor(bridge: MockRequestBridge(result: .success("unitTestBidToken")))

    @Test func bidTokenGetsReturned() async throws {
        let info = try NimbusRequest(from: await Nimbus.bannerAd(position: "test", size: .banner).adRequest!.request)
        let deltas = try await interceptor.modifyRequest(request: info)

        #expect(deltas.count == 1)
        #expect(deltas[0].target == .user)
        #expect(deltas[0].key == "ogury_buyeruid")
        #expect(deltas[0].value as? String == "unitTestBidToken")
    }

    @Test func bidTokenGetsInsertedIntoRequest() async throws {
        var request = await Nimbus.rewardedAd(position: "position").adRequest!.request
        request.interceptors = [interceptor]

        try await request.modifyRequestWithExtras(
            configuration: Nimbus.configuration,
            vendorId: "",
            appVersion: "1.0.0"
        )

        #expect(request.user?.ext?.extras["ogury_buyeruid"] as? String == "unitTestBidToken")
    }

    @Test func bridgeErrorIsRethrown() async throws {
        let bridgeError = NimbusError.ogury(stage: .request, detail: "Couldn't fetch bid token: test")
        let interceptor = OguryRequestInterceptor(bridge: MockRequestBridge(result: .failure(bridgeError)))
        let info = try NimbusRequest(from: await Nimbus.bannerAd(position: "test", size: .banner).adRequest!.request)

        let thrown = await #expect(throws: NimbusError.self) {
            try await interceptor.modifyRequest(request: info)
        }
        let error = try #require(thrown)
        #expect(error.domain == NimbusError.Domain(rawValue: "ogury"))
        #expect(error.detail == "Couldn't fetch bid token: test")
    }
}

final class MockRequestBridge: OguryRequestBridgeType {
    let result: Result<String, NimbusError>

    init(result: Result<String, NimbusError>) {
        self.result = result
    }

    func bidToken() async throws -> String {
        try result.get()
    }
}
