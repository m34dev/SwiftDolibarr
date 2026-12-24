# Contributing to Swift Dolibarr

Thank you for your interest in contributing to Swift Dolibarr! This document provides guidelines to help you get started.

## Reporting Bugs

If you find a bug, please [open an issue](https://github.com/m34dev/swiftdolibarr/issues/new) and include:

- A clear description of the problem
- Steps to reproduce the issue
- Expected vs. actual behavior
- The Dolibarr version you are working with
- The Swift and Xcode versions you are using

## Suggesting Features

For feature requests (e.g. support for a new Dolibarr object type), please open an issue first to discuss the idea before submitting code.

## Submitting Changes

1. Fork the repository
2. Create a branch from `main` (e.g. `feature/add-bank-account-model` or `fix/invoice-decoding`)
3. Make your changes
4. Ensure the project builds and any tests pass
5. Submit a merge request against `main`

## Code Style

This project uses [SwiftLint](https://github.com/realm/SwiftLint) to enforce code style. The linter runs in GitHub CI on every push and pull request, with `--strict`, so any warning fails the check. Violations are reported as annotations on the pull request diff.

Rules are configured in `.swiftlint.yml`, with relaxed size limits for the test target in `Tests/.swiftlint.yml`. Run the linter locally from the repository root before pushing:

```bash
swiftlint lint --strict
```

General guidelines:

- Follow the indentation of the file you are editing
- Follow Swift naming conventions: `PascalCase` for types, `camelCase` for properties and methods
- Add doc comments for public API

## Adding a New Model

When adding support for a new Dolibarr object, follow the existing patterns:

1. Create a new folder under `Sources/SwiftDolibarr/Models/` for the module (if needed)
2. Inherit from the appropriate base class (`CommonBusinessObject`, `CommonCommercialTransactionObject`, etc.)
3. Implement `CodingKeys` mapping Dolibarr API field names to Swift property names
4. Implement `init(from:)`, `encode(to:)`, `isEqual(to:)`, `hash(into:)`, `init(copying:)` and `copy(_:)` following [Decoding, encoding and equality](#decoding-encoding-and-equality)
5. Add statuses to `DolibarrObjectStatus` if the object has a status lifecycle
6. Add the new model to the supported objects table in `README.md`

## Decoding, encoding and equality

Decoding reads what Dolibarr returns, to display it. Encoding writes the body of a create or update request. They don't have to cover the same fields.

| Method | Covers |
|---|---|
| `init(from:)` | Every mapped field Dolibarr returns, read-only ones included |
| `encode(to:)` | Only the fields Dolibarr saves on create or update |
| `isEqual(to:)` | Every decoded field, read-only ones included |
| `hash(into:)` | Only `id`, implemented once in the base class |
| `init(copying:)` and `copy(_:)` | Every stored property |

- **Decoding:** accept a value as a string or a number where Dolibarr versions differ, and decode an unset (`0`) date as `nil`.
- **Encoding:** never send a read-only field. Always send a field that Dolibarr clears when it is missing from an update. Say in the doc comment when a field is read-only, or only saved on create or on update.
- **Equality:** two objects are equal when everything decoded is equal, so an app can tell that displayed data changed. An object doesn't have to equal its encode/decode round trip. To detect unsaved changes, compare the encoded bodies.
- **Hashing:** these are mutable classes, so hashing a field that can change breaks a `Set`, a dictionary or a list selection.
- **Subclasses:** override `isEqual(to:)` for the fields the subclass adds, and call `super`. `==` is static and can't be overridden.
- **Tests:** for each new field, test decoding, whether it is in the encoded body, that changing it makes two objects unequal, and that a copy keeps it.

Existing models don't all follow this yet: most hash every compared field, and `DolibarrProduct` and the audit fields of `CommonBusinessObject` leave read-only fields out of `isEqual(to:)`. Until `hash(into:)` is changed in the base classes, a model must not hash a field it doesn't compare.

## Scope

This package is a **data model layer only**. Contributions should focus on:

- New or updated Dolibarr object models
- Bug fixes in encoding/decoding
- Documentation improvements

Networking, authentication, and API client logic are out of scope for this package.

## License

By contributing, you agree that your contributions will be licensed under the [Apache License 2.0](LICENSE).
