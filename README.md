<div align="center">

<img src="docs/brand/icon.svg" alt="Partly" width="128" />

# Partly

Remote part-time jobs, kept on your Mac.

[![macOS](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![License](https://img.shields.io/badge/license-MIT-blue)](#license)

</div>

Partly is a native macOS app for finding remote part-time jobs. There is no account, no backend, and your job list never leaves your Mac.

Listings come from public feeds that allow reuse: [Remotive](https://remotive.com), [Jobicy](https://jobicy.com), [Remote OK](https://remoteok.com), [Arbeitnow](https://www.arbeitnow.com), [Himalayas](https://himalayas.app) and [RemoteJobs.org](https://remotejobs.org). Only roles that are both remote and part-time are kept, and every job links to its original page on that source.

## Screenshots

<!-- TODO: add screenshots to docs/screenshots/ -->

![Job list with sidebar filters](docs/screenshots/job-list.png)
*Search and filter remote part-time jobs.*

![Job details dialog](docs/screenshots/job-details.png)
*Overview, source and company, with the application link.*

![Dark appearance](docs/screenshots/dark-mode.png)
*Light and dark appearance.*

## Download

**[Download Partly for macOS](https://drive.google.com/drive/folders/1tdIqAi5r7Fne3EyZzdigsyvutnChMmIz)** (Google Drive folder; get `Partly-macos-aarch64.dmg`, for Apple Silicon)

- macOS 14 or later
- Once installed, use **Check for updates** in the app to get new versions.

## Features

- **Search** across title, company, description and category. The list updates as you type.
- **Filters** in the sidebar for category (search and multi-select), location eligibility and posted date. Sort by most recent or oldest.
- **Grid of results** from one to five columns, depending on the window width, ten jobs per page.
- **Job details** in a dialog: overview, source details and company, with the application link at the bottom.
- **Report a listing** you don't trust. The report stays on your Mac and is not sent anywhere.
- **Light and dark appearance**, remembered on your Mac.
- **Refresh** (or ⌘R) to fetch the six feeds. If one source fails, its previous jobs stay in place.
- **Expired listings are hidden.** Jobs that are closed, gone, or worded as expired are not shown.
- **Honest freshness:** the app shows when the feeds were last checked successfully, not when you last opened it.

The first window is empty until you refresh. An empty list refreshes once on launch, and the app waits 60 seconds between refreshes.

Your jobs and reports are stored in `~/Library/Application Support/Partly/jobs.sqlite`.

## How a job gets in

1. A refresh downloads each feed.
2. Jobs that are not clearly remote and part-time are dropped, and so are titles that read as expired or closed.
3. The same job from the same source is never stored twice.
4. Jobs that disappear from a source are marked missing and hidden, not deleted.
5. A failed download changes nothing: no jobs are removed and the "last checked" time stays the same.

## Contributing

Bug reports, ideas and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE) © 2026 Aditya Tri Ananda. Contributions are accepted under the same license.
