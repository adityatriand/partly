# Partly — Agent guide

For AI coding agents and the people driving them. Read [README.md](README.md) and [CONTRIBUTING.md](CONTRIBUTING.md) first; this file is the short set of rules to follow when changing code.

## What this project is

Partly is a native macOS app (SwiftUI, macOS 14+, Swift 6) that lists remote part-time jobs from public feeds that allow reuse. There is no account, no backend and no analytics: jobs and reports live in a local SQLite file at `~/Library/Application Support/Partly/jobs.sqlite`, and nothing is uploaded. No third-party Swift packages; SQLite is the system `sqlite3` library.

## Structure

```
Package.swift            Targets: PartlyCore (library), Partly (app), Check (logic checks)
Sources/PartlyCore/      Feed parsers (Ingest.swift, Feeds.swift), models (Job.swift), SQLite store (JobStore.swift)
Sources/Partly/          SwiftUI app: AppModel (state + refresh), FindView, DetailView, RootView, Theme, Update
Sources/Check/main.swift Logic checks run by `swift run Check`
docs/SOURCES.md          Permission, access, rate limit and evidence rules per feed
scripts/                 build-dmg.sh (DMG from VERSION), release.sh (maintainer release to the Drive updates folder)
docs/brand/              Logo sources (icon.svg, lockup.svg); AppIcon.png and LogoLockup.png are exported from them
```

## Commands

```sh
swift run Check                  # must pass before every pull request; no network
swift build --target PartlyCore  # compile the core library
swift run Partly                 # run the app unbundled
./scripts/build-dmg.sh           # bundled app in dist/Partly.dmg
```

Don't use SwiftUI macros (`@State`, `@Observable`): the Command Line Tools can't compile them. Build the app without whole-module `-O`; it has dropped SwiftUI controls from the binary (`build-dmg.sh` uses `-Onone`).

## Conventions and patterns

- Parsing, filtering and storage belong in `PartlyCore` (no SwiftUI there). The app target only shows state and calls the core.
- Each feed is a `public enum` with `sourceName`, `endpoint` and `static func ingest(_ data: Data) throws -> IngestResult`. Adding a feed means: a new enum in `Feeds.swift`, a row in the source list in `AppModel.swift`, a section in `docs/SOURCES.md`, and a check in `Sources/Check/main.swift`.
- A job is kept only when it is clearly remote and clearly part-time (`isPartTimeListing`), with the evidence stored on the row (`remoteEvidence`, `partTimeEvidence`). Expired or closed titles are dropped (`isExpiredListing`). When in doubt, reject.
- Every job links to its original listing on the source; the source is always named.
- Store rules: rows match by source id, then canonical URL, in one transaction. Missing jobs are marked `missing`, never deleted. A failed download changes nothing, including the "last checked" time.
- UI state lives in `AppModel` (`@MainActor`, `ObservableObject`, `@Published`). The interface is the job list; details, About, report, empty and error states are dialogs. System font, light and dark appearance, no separate phone layout.
- New logic gets a check in `Sources/Check/main.swift` using `expect(...)`, with sample payloads and a temporary store path. Checks never call the network.

## Do and don't

- Do read `docs/SOURCES.md` before touching a feed, and respect each feed's rate limit (one refresh calls every feed; refreshes are at least 60 seconds apart).
- Don't add a feed without a documented permission to reuse it. A public page is not permission. No HTML crawling, no bypassing logins, CAPTCHAs or rate limits, and no collecting emails or logins.
- Don't push Remotive jobs to other job boards (their terms forbid it).
- Don't add a server, account, telemetry or a third-party package.
- Don't commit build output (`.build/`, `*.app`, `*.dmg`, `dist/`) or `*.sqlite` files.
- Don't change `VERSION`, `scripts/release.sh` or the update check in a contribution.
- Logo changes go in `docs/brand/*.svg`; re-export `Sources/PartlyCore/AppIcon.png` (512 px) from `icon.svg`, never edit the PNG directly.

## Branches and commits

- Branch from `master`: `feat/<short-name>`, `fix/<short-name>`, `docs/<short-name>`, `refactor/<short-name>` or `chore/<short-name>`.
- Commit messages: `type: summary` in lowercase imperative, under about 72 characters, e.g. `fix: keep jobs when a feed times out`. Types: `feat`, `fix`, `docs`, `refactor`, `perf`, `test`, `chore`.
- One logical change per commit. Version bumps and installer publishing are done by the maintainer only.

## Pull requests

- Small and focused on one change, against `master`.
- Describe what changed and why, and how you checked it (`swift run Check` output; screenshots for UI changes).
- For a new feed, link its terms of reuse.

## Releases

Maintainer only. Publishing needs write access to this repository and the folder that serves updates. Contributors never bump versions or publish installers.
