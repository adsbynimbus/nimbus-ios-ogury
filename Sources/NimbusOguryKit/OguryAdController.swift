//
//  OguryAdController.swift
//  NimbusOguryKit
//  Created on 11/18/26
//  Copyright © 2026 Nimbus Advertising Solutions Inc. All rights reserved.
//

import UIKit
import OguryAds
import NimbusKit

// Internal: Do NOT implement delegate conformance as separate extensions as the methods will not be found in runtime when built as a static library
final class OguryAdController: AdController,
                               @MainActor OguryBannerAdViewDelegate,
                               @MainActor OguryInterstitialAdDelegate,
                               @MainActor OguryRewardedAdDelegate {

    static let mediation = OguryMediation(name: Nimbus.sdkName, version: Nimbus.version)
    
    var bannerAd: OguryBannerAdView?
    var interstitialAd: OguryInterstitialAd?
    var rewardedAd: OguryRewardedAd?

    override class func setup(
        response: NimbusResponse,
        container: UIView,
        adPresentingViewController: UIViewController?
    ) -> AdController {
        let adController = Self.init(
            response: response,
            isBlocking: false,
            isRewarded: false,
            container: container,
            adPresentingViewController: adPresentingViewController
        )

        return adController
    }

    override class func setupBlocking(
        response: NimbusResponse,
        isRewarded: Bool,
        adPresentingViewController: UIViewController
    ) -> AdController {
        let adController = Self.init(
            response: response,
            isBlocking: true,
            isRewarded: isRewarded,
            container: nil,
            adPresentingViewController: adPresentingViewController
        )

        return adController
    }

    override func load() {
        guard let adUnitId = response.bid.ext?.omp?.buyerPlacementId else {
            sendNimbusError(.ogury(reason: .invalidState, stage: .render, detail: "Ad unit id is missing"))
            return
        }

        switch adRenderType {
        case .banner:
            buildBannerAd(OguryBannerAdView(
                adUnitId: adUnitId,
                size: response.bid.ogurySize,
                mediation: Self.mediation)
            ).load(withAdMarkup: response.bid.adm)
        case .interstitial:
            guard adPresentingViewController != nil else {
                sendNimbusError(.ogury(reason: .invalidState, stage: .render, detail: "Cannot present fullscreen ad, adPresentingViewController is nil"))
                return
            }

            buildInterstitialAd(OguryInterstitialAd(adUnitId: adUnitId, mediation: Self.mediation))
                .load(withAdMarkup: response.bid.adm)
        case .rewarded:
            guard adPresentingViewController != nil else {
                sendNimbusError(.ogury(reason: .invalidState, stage: .render, detail: "Cannot present fullscreen ad, adPresentingViewController is nil"))
                return
            }

            buildRewardedAd(OguryRewardedAd(adUnitId: adUnitId, mediation: Self.mediation))
                .load(withAdMarkup: response.bid.adm)
        default:
            sendNimbusError(.ogury(reason: .unsupported, stage: .render, detail: "adRenderType: \(adRenderType.rawValue)"))
        }
    }

    // MARK: - Builders (store the Ogury ad and wire its delegate, without loading)

    @discardableResult
    func buildBannerAd(_ bannerAd: OguryBannerAdView) -> OguryBannerAdView {
        bannerAd.delegate = self
        self.bannerAd = bannerAd
        return bannerAd
    }

    @discardableResult
    func buildInterstitialAd(_ interstitialAd: OguryInterstitialAd) -> OguryInterstitialAd {
        interstitialAd.delegate = self
        self.interstitialAd = interstitialAd
        return interstitialAd
    }

    @discardableResult
    func buildRewardedAd(_ rewardedAd: OguryRewardedAd) -> OguryRewardedAd {
        rewardedAd.delegate = self
        self.rewardedAd = rewardedAd
        return rewardedAd
    }

    func presentIfNeeded() {
        guard started, adState == .ready else { return }

        adState = .resumed

        if let bannerAd {
            bannerAd.frame = CGRect(origin: .zero, size: response.bid.ogurySize.getSize())
            adView.addSubview(bannerAd)
        } else if let interstitialAd, interstitialAd.isLoaded, let adPresentingViewController {
            interstitialAd.show(in: adPresentingViewController)
        } else if let rewardedAd, rewardedAd.isLoaded, let adPresentingViewController {
            rewardedAd.show(in: adPresentingViewController)
        } else {
            sendNimbusError(.ogury(reason: .invalidState, stage: .render, detail: "Ad \(adRenderType) is invalid and could not be presented."))
        }
    }

    override func onStart() {
        presentIfNeeded()
    }

    override func onDestroy() {
        bannerAd?.destroy()
        bannerAd = nil
        interstitialAd = nil
        rewardedAd = nil
    }

    private func readyAndPresent() {
        adState = .ready
        sendNimbusEvent(.loaded)
        presentIfNeeded()
    }

    // MARK: - OguryBannerAdViewDelegate

    func bannerAdViewDidLoad(_ bannerAd: OguryBannerAdView) {
        readyAndPresent()
    }

    func bannerAdViewDidTriggerImpression(_ bannerAd: OguryBannerAdView) {
        sendNimbusEvent(.impression)
    }

    func bannerAdViewDidClick(_ bannerAd: OguryBannerAdView) {
        sendNimbusEvent(.clicked)
    }

    func bannerAdViewDidClose(_ bannerAd: OguryBannerAdView) {
        destroy()
    }

    func bannerAdView(_ bannerAd: OguryBannerAdView, didFailWithError error: OguryAdError) {
        sendNimbusError(.ogury(stage: .render, detail: error.localizedDescription))
    }

    func presentingViewController(forBannerAdView bannerAd: OguryBannerAdView) -> UIViewController? {
        adPresentingViewController
    }

    // MARK: - OguryInterstitialAdDelegate

    func interstitialAdDidLoad(_ interstitialAd: OguryInterstitialAd) {
        readyAndPresent()
    }

    func interstitialAdDidTriggerImpression(_ interstitialAd: OguryInterstitialAd) {
        sendNimbusEvent(.impression)
    }

    func interstitialAdDidClick(_ interstitialAd: OguryInterstitialAd) {
        sendNimbusEvent(.clicked)
    }

    func interstitialAdDidClose(_ interstitialAd: OguryInterstitialAd) {
        destroy()
    }

    func interstitialAd(_ interstitialAd: OguryInterstitialAd, didFailWithError error: OguryAdError) {
        sendNimbusError(.ogury(stage: .render, detail: error.localizedDescription))
    }

    // MARK: - OguryRewardedAdDelegate

    func rewardedAdDidLoad(_ rewardedAd: OguryRewardedAd) {
        readyAndPresent()
    }

    func rewardedAdDidTriggerImpression(_ rewardedAd: OguryRewardedAd) {
        sendNimbusEvent(.impression)
    }

    func rewardedAdDidClick(_ rewardedAd: OguryRewardedAd) {
        sendNimbusEvent(.clicked)
    }

    func rewardedAdDidClose(_ rewardedAd: OguryRewardedAd) {
        destroy()
    }

    func rewardedAd(_ rewardedAd: OguryRewardedAd, didReceive reward: OguryReward) {
        sendNimbusEvent(.rewardEarned)
    }

    func rewardedAd(_ rewardedAd: OguryRewardedAd, didFailWithError error: OguryAdError) {
        sendNimbusError(.ogury(stage: .render, detail: error.localizedDescription))
    }
}

fileprivate extension NimbusResponse.Bid {
    var ogurySize: OguryBannerAdSize {
        switch (w, h) {
        case (320, 50), (728, 90): .small_banner_320x50()
        default: .mrec_300x250()
        }
    }
}
