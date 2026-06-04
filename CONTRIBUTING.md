# Contributing

Thanks for your interest in improving PomoBar.

## Before You Start

- Check existing issues and pull requests before opening a duplicate.
- Keep changes focused. Small pull requests are easier to review.
- Avoid changing app behavior in repository-maintenance pull requests.

## Development Setup

1. Install Xcode 26 or newer.
2. Clone the repository.
3. Open `PomoBar.xcodeproj`.
4. Use the shared `PomoBar` scheme.

## Verification

Before opening a pull request, run:

```sh
xcodebuild clean test -project PomoBar.xcodeproj -scheme PomoBar -destination 'platform=macOS'
```

## Pull Requests

- Describe the problem and the chosen solution.
- Include screenshots for visible UI changes.
- Mention any test coverage added or explain why tests were not practical.
- Keep unrelated refactors out of feature or bug-fix pull requests.

## Code Style

- Follow the existing Swift and SwiftUI style.
- Prefer clear names and small views or types over broad abstractions.
- Use system macOS conventions unless a change explicitly requires custom behavior.
