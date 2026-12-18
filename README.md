#  # RetailBanking App Prototype

A SwiftUI retail banking demonstration. Sign in with `testuser` and `Password123.` (including the final period).

## Architecture

The app follows Clean Architecture and MVVM. All layers are folders in one app target; their boundaries are expressed through protocols rather than enforced by separate modules.

- **App** creates dependencies and owns the in-memory authentication state.
- **Domain** defines entities, repository contracts, and use cases. The presentation layer accesses operations through use-case protocols.
- **Data** implements the repositories, maps the remote user DTO to a domain model, and provides a generic URLSession-backed API client.
- **Presentation** uses SwiftUI views and observable view models. Home and Profile share the same session-scoped view model, so changing tabs does not repeat a successful profile request. Refresh and retry explicitly request fresh data.

Logout clears the session and cached data; an invalidated Home view model discards results from requests that finish afterward.

## Technology

Swift, SwiftUI, Observation, async/await, URLSession, and Swift Testing. No third-party libraries are required. iOS presents a native launch storyboard during startup.

## Build and run

Open `BankingApp.xcodeproj` in Xcode, select the BankingApp scheme and an iOS simulator, and run. The project currently targets iOS 27.2. Internet access is required to load the profile from JSONPlaceholder.

For tests, build the BankingApp scheme first, then select the BankingAppTests scheme and run its tests. The test bundle uses the built application as its host.

## Tests

Injected stubs cover login validation and authentication state, independent session coordination, loading customer and account data, failure and retry, avoiding duplicate loads, and discarding an in-flight result after logout. API client tests use a URL protocol stub to check decoding and HTTP errors. Tests make no live network requests. The login view-model tests use a separate authentication stub, so they do not verify the credentials in the app's mock authentication repository.

## Known limitations

Authentication and balances are mock data. Passwords and sessions are not persisted. The profile is the first public JSONPlaceholder user and is unrelated to the mock login. Payments and Cards are placeholders. This is not a production banking application.
````
