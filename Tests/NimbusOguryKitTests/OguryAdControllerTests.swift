//
//  OguryAdControllerTests.swift
//  NimbusOguryKitTests
//  Created on 11/23/26
//  Copyright © 2026 Nimbus Advertising Solutions Inc. All rights reserved.
//

import Testing
@testable import NimbusOguryKit
@testable import NimbusKit
import UIKit
import OguryAds

private let adUnit = "test-ad-unit"

/// Callbacks are fired through the ad's `delegate` (the same dispatch the Ogury SDK uses),
/// so an adapter method that doesn't match the protocol's selector fails the test
/// instead of being silently skipped.
@Suite("Ogury AdController tests")
@MainActor
struct OguryAdControllerTests {

    // MARK: - Banner

    @Test func bannerAdEventsGetFired() throws {
        let (adController, delegate) = makeAdController(.banner)

        let banner = MockBannerAdView(adUnitId: adUnit, size: .small_banner_320x50(), mediation: mediation)
        adController.buildBannerAd(banner)
        #expect(adController.bannerAd === banner)
        #expect(adController.interstitialAd == nil)
        #expect(adController.rewardedAd == nil)

        let ogury = try #require(banner.delegate, "banner delegate not wired")
        #expect(ogury === adController)
        #expect(ogury.presentingViewController?(forBannerAdView: banner) === presenter)

        ogury.bannerAdViewDidLoad?(banner)
        #expect(delegate.events == [.loaded])
        #expect(adController.adView.subviews.isEmpty)

        adController.start()
        #expect(delegate.lastError == nil)
        #expect(adController.adView.subviews.first === banner)
        #expect(banner.frame == CGRect(x: 0, y: 0, width: 320, height: 50))

        ogury.bannerAdViewDidTriggerImpression?(banner)
        #expect(delegate.events == [.loaded, .impression])

        ogury.bannerAdViewDidClick?(banner)
        #expect(delegate.events == [.loaded, .impression, .clicked])
        #expect(delegate.lastError == nil)

        ogury.bannerAdViewDidClose?(banner)
        #expect(delegate.events.last == .destroyed)
        #expect(delegate.lastError == nil)
        #expect(banner.destroyCount == 1)
        #expect(adController.bannerAd == nil)
    }

    @Test(arguments: [
        (320, 50, CGSize(width: 320, height: 50)),
        (728, 90, CGSize(width: 320, height: 50)),
        (300, 250, CGSize(width: 300, height: 250)),
        (320, 100, CGSize(width: 300, height: 250)),
    ])
    func bannerFrameMatchesOgurySize(width: Int, height: Int, expected: CGSize) throws {
        let (adController, delegate) = makeAdController(.banner, width: width, height: height)
        let banner = MockBannerAdView(adUnitId: adUnit, size: .small_banner_320x50(), mediation: mediation)
        adController.buildBannerAd(banner)
        let ogury = try #require(banner.delegate, "banner delegate not wired")

        ogury.bannerAdViewDidLoad?(banner)
        adController.start()

        #expect(delegate.lastError == nil)
        #expect(adController.adView.subviews.first === banner)
        #expect(banner.frame == CGRect(origin: .zero, size: expected))
    }

    @Test func bannerAdGetsDestroyedOnError() throws {
        let (adController, delegate) = makeAdController(.banner)
        let banner = MockBannerAdView(adUnitId: adUnit, size: .small_banner_320x50(), mediation: mediation)
        adController.buildBannerAd(banner)
        let ogury = try #require(banner.delegate, "banner delegate not wired")

        ogury.bannerAdView?(banner, didFailWithError: oguryError)

        expectOguryError(delegate)
        #expect(!delegate.events.contains(.loaded))
        #expect(delegate.events.last == .destroyed)
        #expect(banner.destroyCount == 1)
    }

    // MARK: - Interstitial

    @Test func interstitialAdEventsGetFired() throws {
        let (adController, delegate) = makeAdController(.interstitial)

        let interstitial = MockInterstitialAd(adUnitId: adUnit, mediation: mediation)
        adController.buildInterstitialAd(interstitial)
        #expect(adController.interstitialAd === interstitial)
        #expect(adController.bannerAd == nil)
        #expect(adController.rewardedAd == nil)

        let ogury = try #require(interstitial.delegate, "interstitial delegate not wired")
        #expect(ogury === adController)

        ogury.interstitialAdDidLoad?(interstitial)
        #expect(delegate.events == [.loaded])
        #expect(interstitial.showCount == 0)

        adController.start()
        #expect(delegate.lastError == nil)
        #expect(interstitial.showCount == 1)
        #expect(interstitial.presentedFrom === presenter)

        ogury.interstitialAdDidTriggerImpression?(interstitial)
        #expect(delegate.events == [.loaded, .impression])

        ogury.interstitialAdDidClick?(interstitial)
        #expect(delegate.events == [.loaded, .impression, .clicked])
        #expect(delegate.lastError == nil)

        ogury.interstitialAdDidClose?(interstitial)
        #expect(delegate.events.last == .destroyed)
        #expect(delegate.lastError == nil)
        #expect(!delegate.events.contains(.rewardEarned))
        #expect(adController.interstitialAd == nil)
    }

    @Test func interstitialThatIsNotLoadedIsNotPresented() throws {
        let (adController, delegate) = makeAdController(.interstitial)
        let interstitial = MockInterstitialAd(adUnitId: adUnit, mediation: mediation)
        interstitial.loaded = false
        adController.buildInterstitialAd(interstitial)
        let ogury = try #require(interstitial.delegate, "interstitial delegate not wired")

        ogury.interstitialAdDidLoad?(interstitial)
        #expect(delegate.events.contains(.loaded))
        adController.start()

        #expect(interstitial.showCount == 0)
        #expect(delegate.lastError?.reason == .invalidState)
        #expect(delegate.events.last == .destroyed)
    }

    @Test func interstitialAdGetsDestroyedOnLoadError() throws {
        let (adController, delegate) = makeAdController(.interstitial)
        let interstitial = MockInterstitialAd(adUnitId: adUnit, mediation: mediation)
        adController.buildInterstitialAd(interstitial)
        let ogury = try #require(interstitial.delegate, "interstitial delegate not wired")

        ogury.interstitialAd?(interstitial, didFailWithError: oguryError)

        expectOguryError(delegate)
        #expect(!delegate.events.contains(.loaded))
        #expect(delegate.events.last == .destroyed)
    }

    @Test func interstitialAdGetsDestroyedOnShowError() throws {
        let (adController, delegate) = makeAdController(.interstitial)
        let interstitial = MockInterstitialAd(adUnitId: adUnit, mediation: mediation)
        adController.buildInterstitialAd(interstitial)
        let ogury = try #require(interstitial.delegate, "interstitial delegate not wired")

        ogury.interstitialAdDidLoad?(interstitial)
        #expect(delegate.events.contains(.loaded))
        adController.start()
        #expect(interstitial.showCount == 1)

        ogury.interstitialAd?(interstitial, didFailWithError: oguryError)

        expectOguryError(delegate)
        #expect(!delegate.events.contains(.impression))
        #expect(delegate.events.last == .destroyed)
    }

    // MARK: - Rewarded

    @Test func rewardedAdEventsGetFired() throws {
        let (adController, delegate) = makeAdController(.rewarded)

        let rewarded = MockRewardedAd(adUnitId: adUnit, mediation: mediation)
        adController.buildRewardedAd(rewarded)
        #expect(adController.rewardedAd === rewarded)
        #expect(adController.bannerAd == nil)
        #expect(adController.interstitialAd == nil)

        let ogury = try #require(rewarded.delegate, "rewarded delegate not wired")
        #expect(ogury === adController)

        ogury.rewardedAdDidLoad?(rewarded)
        #expect(delegate.events == [.loaded])
        #expect(rewarded.showCount == 0)

        adController.start()
        #expect(delegate.lastError == nil)
        #expect(rewarded.showCount == 1)
        #expect(rewarded.presentedFrom === presenter)

        ogury.rewardedAdDidTriggerImpression?(rewarded)
        #expect(delegate.events == [.loaded, .impression])

        ogury.rewardedAdDidClick?(rewarded)
        #expect(delegate.events == [.loaded, .impression, .clicked])

        ogury.rewardedAd?(rewarded, didReceive: OguryReward())
        #expect(delegate.events == [.loaded, .impression, .clicked, .rewardEarned])
        #expect(delegate.lastError == nil)

        ogury.rewardedAdDidClose?(rewarded)
        #expect(delegate.events.last == .destroyed)
        #expect(delegate.lastError == nil)
        #expect(adController.rewardedAd == nil)
    }

    @Test func rewardedThatIsNotLoadedIsNotPresented() throws {
        let (adController, delegate) = makeAdController(.rewarded)
        let rewarded = MockRewardedAd(adUnitId: adUnit, mediation: mediation)
        rewarded.loaded = false
        adController.buildRewardedAd(rewarded)
        let ogury = try #require(rewarded.delegate, "rewarded delegate not wired")

        ogury.rewardedAdDidLoad?(rewarded)
        #expect(delegate.events.contains(.loaded))
        adController.start()

        #expect(rewarded.showCount == 0)
        #expect(delegate.lastError?.reason == .invalidState)
        #expect(delegate.events.last == .destroyed)
    }

    @Test func rewardedAdGetsDestroyedOnLoadError() throws {
        let (adController, delegate) = makeAdController(.rewarded)
        let rewarded = MockRewardedAd(adUnitId: adUnit, mediation: mediation)
        adController.buildRewardedAd(rewarded)
        let ogury = try #require(rewarded.delegate, "rewarded delegate not wired")

        ogury.rewardedAd?(rewarded, didFailWithError: oguryError)

        expectOguryError(delegate)
        #expect(!delegate.events.contains(.rewardEarned))
        #expect(delegate.events.last == .destroyed)
    }

    @Test func rewardedAdGetsDestroyedOnShowError() throws {
        let (adController, delegate) = makeAdController(.rewarded)
        let rewarded = MockRewardedAd(adUnitId: adUnit, mediation: mediation)
        adController.buildRewardedAd(rewarded)
        let ogury = try #require(rewarded.delegate, "rewarded delegate not wired")

        ogury.rewardedAdDidLoad?(rewarded)
        #expect(delegate.events.contains(.loaded))
        adController.start()
        #expect(rewarded.showCount == 1)

        ogury.rewardedAd?(rewarded, didFailWithError: oguryError)

        expectOguryError(delegate)
        #expect(!delegate.events.contains(.rewardEarned))
        #expect(delegate.events.last == .destroyed)
    }

    // MARK: - Load validation

    @Test func loadFailsWithoutAdUnit() {
        let adController = OguryAdController(
            response: NimbusResponse(id: "", bid: .init(mtype: .static, adm: "", price: 0, ext: .init())),
            isBlocking: true,
            isRewarded: false,
            container: container,
            adPresentingViewController: presenter
        )
        let delegate = MockDelegate()
        adController.delegate = delegate

        adController.load()

        #expect(adController.interstitialAd == nil)
        #expect(delegate.lastError?.reason == .invalidState)
        #expect(delegate.lastError?.detail == "Ad unit id is missing")
        #expect(delegate.events.last == .destroyed)
    }

    @Test(arguments: [Format.interstitial, .rewarded])
    func fullscreenLoadFailsWithoutPresenter(format: Format) {
        let (adController, delegate) = makeAdController(format, withPresenter: false)

        adController.load()

        #expect(adController.interstitialAd == nil)
        #expect(adController.rewardedAd == nil)
        #expect(delegate.lastError?.reason == .invalidState)
        #expect(delegate.events.last == .destroyed)
    }

    // MARK: - Helpers

    /// Fresh per test: Swift Testing creates a new suite instance for every @Test.
    private let container = UIView()

    /// AdController holds adPresentingViewController weakly, so it must outlive the test body.
    private let presenter = UIViewController()

    private let mediation = OguryMediation(name: "Nimbus", version: "test")

    private let oguryError = OguryAdError(
        domain: "com.ogury.test",
        code: 1,
        userInfo: [NSLocalizedDescriptionKey: "Ogury test error"]
    )

    enum Format { case banner, interstitial, rewarded }

    private func makeAdController(
        _ format: Format,
        width: Int = 320,
        height: Int = 50,
        withPresenter: Bool = true
    ) -> (OguryAdController, MockDelegate) {
        let mtype: NimbusResponse.Bid.MarkupType = format == .rewarded ? .video : .static

        let adController = OguryAdController(
            response: NimbusResponse(id: "", bid: .init(
                mtype: mtype,
                adm: "test-ad-markup",
                price: 0,
                ext: .init(omp: .init(buyer: "ogury", buyerPlacementId: adUnit)),
                w: width,
                h: height
            )),
            isBlocking: format != .banner,
            isRewarded: format == .rewarded,
            container: container,
            adPresentingViewController: withPresenter ? presenter : nil
        )
        let delegate = MockDelegate()
        adController.delegate = delegate
        return (adController, delegate)
    }

    private func expectOguryError(_ delegate: MockDelegate, sourceLocation: SourceLocation = #_sourceLocation) {
        let details = delegate.errors.map { $0.detail ?? "nil" }
        #expect(delegate.errors.count == 1, "errors received: \(details)", sourceLocation: sourceLocation)

        guard let error = delegate.errors.first else { return }
        #expect(error.domain == NimbusError.Domain(rawValue: "ogury"), sourceLocation: sourceLocation)
        #expect(error.detail == oguryError.localizedDescription, sourceLocation: sourceLocation)
    }
}

// MARK: - Mocks

class MockDelegate: AdController.Delegate {
    var events: [AdEvent] = []
    var errors: [NimbusError] = []
    var lastError: NimbusError? { errors.last }

    func didReceiveNimbusEvent(event: NimbusKit.AdEvent) {
        events.append(event)
    }

    func didReceiveNimbusError(error: NimbusKit.NimbusError) {
        errors.append(error)
    }
}

/// Records `destroy()` instead of tearing down the Ogury banner.
final class MockBannerAdView: OguryBannerAdView {
    private(set) var destroyCount = 0

    override func destroy() {
        destroyCount += 1
    }
}

/// Reports itself as loaded and records `show(in:)` instead of presenting.
final class MockInterstitialAd: OguryInterstitialAd {
    var loaded = true
    private(set) var showCount = 0
    private(set) weak var presentedFrom: UIViewController?

    override var isLoaded: Bool { loaded }

    override func show(in viewController: UIViewController) {
        showCount += 1
        presentedFrom = viewController
    }
}

/// Reports itself as loaded and records `show(in:)` instead of presenting.
final class MockRewardedAd: OguryRewardedAd {
    var loaded = true
    private(set) var showCount = 0
    private(set) weak var presentedFrom: UIViewController?

    override var isLoaded: Bool { loaded }

    override func show(in viewController: UIViewController) {
        showCount += 1
        presentedFrom = viewController
    }
}
