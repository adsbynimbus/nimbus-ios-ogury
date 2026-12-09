# NimbusOguryKit

A Nimbus SDK extension for **Ogury bidding and rendering**. It enriches Nimbus ad requests with Ogury demand and handles ad rendering through the Ogury SDK when it wins the auction.

## Versioning

NimbusOguryKit **major versions are kept in sync** with the Ogury SDK. For example, NimbusOguryKit `5.x.x` depends on Ogury SDK `5.x.x`.
 
Minor and patch versions are independent — a NimbusOguryKit patch release does not necessarily correspond to a Ogury SDK patch release, and vice versa.
 
| NimbusOguryKit | Ogury SDK |
|---|---|
| 5.x.x | 5.x.x |

## Installation

### Swift Package Manager

#### Xcode Project

1. In Xcode, go to **File → Add Package Dependencies…**
2. Enter the repository URL:
   ```
   https://github.com/adsbynimbus/nimbus-ios-ogury
   ```
3. Set the dependency rule to **Up to Next Major Version** and enter `5.0.0` as the minimum.
4. Click **Add Package** and select the **NimbusOguryKit** library when prompted.

#### Package.swift

If you're managing dependencies through a `Package.swift` file, add the following:

```swift
dependencies: [
    .package(url: "https://github.com/adsbynimbus/nimbus-ios-ogury", from: "5.0.0")
]
```

Then add the product to your target:

```swift
.product(name: "NimbusOguryKit", package: "nimbus-ios-ogury")
```

### CocoaPods

Add the following to your `Podfile`:

```ruby
pod 'NimbusOguryKit'
```

Then run:

```sh
pod install
```

## Usage
 
Navigate to where you call `Nimbus.initialize` and register the `OguryExtension`:
 
```swift
import NimbusOguryKit
 
Nimbus.initialize(publisher: "<publisher>", apiKey: "<apiKey>") {
    OguryExtension(assetKey: "<oguryAssetKey>")
}
```

If you provide an app ID and app key, Nimbus will automatically initialize the Ogury SDK.

That's it — Ogury is now enabled in all upcoming requests.

## Documentation

- [Nimbus iOS SDK Documentation](https://docs.adsbynimbus.com/docs) — integration guides, configuration, and API reference.
- [DocC API Reference](https://iosdocs.adsbynimbus.com) — auto-generated documentation for the latest release.

## Sample App

See NimbusOguryKit in action in our public [sample app repository](https://github.com/adsbynimbus/nimbus-ios-sample), which demonstrates end-to-end integration including setup, bid requests, and ad rendering.
