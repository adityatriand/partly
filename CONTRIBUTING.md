# Contributing to Partly

Thanks for helping. This guide covers how to report problems, how to build Partly, and the rules for adding job sources.

Using an AI coding agent? Point it at [AGENTS.md](AGENTS.md).

## Reporting bugs and ideas

Open a [GitHub issue](https://github.com/adityatriand/partly/issues). For a bug, include your macOS version, the Partly version (shown in About), what you did and what you expected. For a new job source, link its terms of reuse.

## Requirements

- macOS 14 or later
- Swift 6 (Xcode or the Command Line Tools)

## Getting started

```sh
swift run Check
```

`swift run Check` runs the catalog checks: part-time filtering, dedupe, failed refresh and missing listings. It does not call the network.

The Finder name is Partly. The dock icon and the in-app mark come from `Sources/PartlyCore/AppIcon.png`.

`swift run Partly` needs the SwiftUI macro plugin, which ships with Xcode and is not in the Command Line Tools. Without Xcode, compile the app with `swiftc` instead.

Data lives in:

| File | Purpose |
| :---- | :---- |
| `~/Library/Application Support/Partly/jobs.sqlite` | Jobs and local reports |

## How a job gets in (technical)

1. A refresh downloads each feed.
2. Rows that are not clearly remote and part-time are dropped. A title or job type that reads as expired or closed is dropped too.
3. Rows are matched by source id, then by canonical URL, and written in one SQLite transaction.
4. After a successful catalog, older open rows from that source that were not in the catalog are marked missing. They are kept.
5. A failed download does not delete anything and does not move the verification time.

Deduplicating the same payload twice does not create a second row.

## Project layout

```
Sources/PartlyCore/     Catalog parsers and SQLite store
Sources/Partly/         SwiftUI app
Sources/Check/          Logic checks (`swift run Check`)
docs/SOURCES.md         Permission, fields, and rate limits per feed
docs/brand/             Logo sources (SVG); the app PNGs are exported from them
```

## Source rules

Read [docs/SOURCES.md](docs/SOURCES.md) before enabling another feed. The app links back to the source and does not collect logins, emails, or pages that only happen to be public. HTML crawling of boards that do not offer a permitted feed is out of scope.

Jobicy, Remote OK, Arbeitnow, Himalayas, and RemoteJobs.org ask to be named and linked. Remotive also asks that its jobs not be pushed to other job boards.

## Development

```sh
swift run Check
swift build --target PartlyCore
```

The interface is the job list, with details and About in dialogs. Report, empty, unavailable, and error states stay in those dialogs. The system font is used. Phone layouts are not a separate target.

## Pull requests

- Keep each pull request small and focused on one change.
- Say what changed and why in the description.
- Run `swift run Check` before opening it.

## License

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).
