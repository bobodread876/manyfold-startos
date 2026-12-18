# AGENTS.md

This is a StartOS service-package repository — it builds a `.s9pk` for StartOS.

Develop it inside a StartOS packaging workspace created by `start-cli s9pk init-workspace`,
which provides the packaging guide and agent context one level up. If you're reading this in a
bare clone with no workspace, the full guide is at <https://docs.start9.com/packaging>.

Keep the admin setup separate from the web daemon. The first visitor to an
uninitialized Solo instance could otherwise become the administrator. Verify
the owner query in assets/start.sh against both a fresh and a restored database
when the upstream schema changes. Run make arm and make x86 for both targets.
