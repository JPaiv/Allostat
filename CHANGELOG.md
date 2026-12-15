# Changelog

Each release has a section here. The release page shows the same text.

## v0.1.0 - not released yet

The first release.

- Contracts set limits on observation age, clock skew and concurrent
  actions. Requests and grants have deadlines.
- The coordinator records each decision and tracks open grants in a
  ledger. It needs evidence to release an overdue or failed grant.
- `allostat replay` checks decisions and releases from records offline.
- `allostat version` prints the build version.
- One install file deploys the coordinator and its access rules and
  resource types.
- The quickstart shows how two controllers share one restart budget.
- Guides cover contracts, messages, missing answers and installation.
