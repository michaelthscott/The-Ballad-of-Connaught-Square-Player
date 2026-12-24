This is the multiplatform application that I use to create a performance of The Ballad of Connaught Square. It's still a work in progress. The ballad itself lives in [The-Ballad-of-Connaught-Square](https://github.com/michaelthscott/The-Ballad-of-Connaught-Square).

## Development

Open `ConnaughtSquare/ConnaughtSquare.xcodeproj` in Xcode and run the `ConnaughtSquare` scheme.

The engine that composes the music, plays it and recites the words comes from [PerformanceKit](https://github.com/michaelthscott/PerformanceKit), a Swift package. The music is composed from note patterns made from The Sash My Father Wore and The British Grenadiers with PerformanceKit's `performance-patterns` tool, and shipped as the `NotePatterns` data asset. See PerformanceKit's README for how to make them again.

## Releases

Run `scripts/release VERSION` from the repo root, e.g. `scripts/release 1.5`. It tests, dates the changelog, sets the version and build number, commits, tags `vVERSION`, and uploads to TestFlight with `scripts/testflight`. See each script's header for the details.

## License

The app is released under the [MIT License](LICENSE). It bundles two pieces of third-party material under their own terms: the pronunciations of the lines' last words, mostly taken from the [Britfone](https://github.com/JoseLlarena/Britfone) British English pronunciation dictionary, and the [GeneralUser GS](https://www.schristiancollins.com/generaluser.php) SoundFont bank by S. Christian Collins, which comes with PerformanceKit. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for their licenses, which the app also shows under Settings › Acknowledgements.

All rights are reserved on text of The Ballad of Connaught Square (in Lines.json, LinesPreview.json and the test fixtures) or its score (Score.md).
