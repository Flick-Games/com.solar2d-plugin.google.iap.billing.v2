# plugin.google-iap-billing.v2

This plugin allows you to support in-app purchases using Google's in-app billing service.
For more information see the In-App Purchases (IAP) guide.

## Using in Simulator project

Add following to your build settings
```lua
    plugins = {
        ["plugin.google.iap.billing.v2"] = {
            publisherId = "com.solar2d",
        },
    },
```
For how to use the plugin, see the [API Reference](http://docs.coronalabs.com/plugin/google-iap-billing/index.html).

## Setup

Drag&Drop `android` directory onto Android Studio dock icon.

## Building the plugin

Execute `:plugin:exportPluginJar`: from android directory run: `./gradlew :plugin:exportPluginJar`.

Result should be in `plugin/build/outputs/jar/plugin.google.iap.billing.v2.jar`.


## Platform Support

* Android


## Resources

* [Solar2D Native Reference](http://docs.coronalabs.com/native/)
* [API Reference](http://docs.coronalabs.com/plugin/google-iap-billing/index.html)

## Flick Games fork (branch `flick/offers`)

Built and shipped as the `games.flick` publisher's `plugin.google.iap.billing.v2` (Android only) by `src/android/build_games_flick.sh`. Changes from upstream:

- **Billing Library 8.3.0** (was 8.0.0).
- **Subscription offers.** Each subscription in the `productList` event has an `offers` array: `offerToken`, `basePlanId`, `offerId` (absent for a base plan), `isBasePlan`, `tags`, and `pricingPhases` (`localizedPrice`, `priceAmountMicros`, `priceCurrencyCode`, `billingPeriod`, `billingCycleCount`, `recurrenceMode`). The product's own price fields now describe the base plan, not whichever offer Play lists first.
- **Choosing an offer.** `purchaseSubscription(productId, options)` takes `offerToken`, `offerId` or `offerTag` (and `basePlanId` to narrow the choice). With none, or when the player is not eligible for the offer named, the base plan is bought. Upstream always buys the first offer Play lists.
- **Replacement on the product.** With `subscriptionUpdate.oldProductIdentifier`, the replacement mode is sent as `SubscriptionProductReplacementParams` (Billing Library 8.1+), which adds the `keepExisting` mode. Without it the mode is set on the whole purchase as before.
- **More on each transaction:** `isAutoRenewing`, `isAcknowledged`, `obfuscatedAccountId`, `obfuscatedProfileId`, and `pendingUpdate` (`token`, `productIdentifier`) for a replacement that takes effect at the next renewal.
- **`noPurchase` transaction state** when Play ends a purchase flow with success and no purchase (a deferred replacement can end this way). Upstream sends nothing.
- **A `failed` transaction** when a purchase cannot be started (product not found, no offer details). Upstream only logs it.
- **`showInAppMessages( [listener] )`**: Google Play's message for a failed subscription payment. The listener gets an `inAppMessage` event with `response` (`subscriptionStatusUpdated` or `noActionNeeded`) and `token`.
