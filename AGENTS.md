# Agent instructions

Instructions for AI coding agents working on Swift Dolibarr. See [CONTRIBUTING.md](CONTRIBUTING.md) for code style and the SwiftLint check.

## Models

- Before adding or changing a model field, read [Decoding, encoding and equality](CONTRIBUTING.md#decoding-encoding-and-equality) and check every method in its table. Add the tests it lists.
- Don't change what an existing model compares or hashes as a side effect of another change: say so in the CHANGELOG when you do.

## Commits and pull requests

- Do not add links to agent sessions (such as `https://claude.ai/code/session_…` or a `Claude-Session:` line) to commit messages, pull request titles or descriptions, or comments. AI attribution, such as a `Co-Authored-By` line or a "Generated with" footer, is fine.
