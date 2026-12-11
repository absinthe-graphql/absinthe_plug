# Changelog

## Unreleased

- Feature: Add opt-in support for the [GraphQL over HTTP specification](https://http-spec.graphql.org/) via `graphql_over_http: true`, enabling `Accept`-based content negotiation and specification status codes (`294`/`400`/`405`/`406`/`415`/`422`). Defaults to `false`, preserving existing behaviour.
- Bug Fix: Set the `Allow` header on `405` responses.
- Chore: Raise the minimum Elixir version to 1.17, Plug to 1.15, and Absinthe to 1.8.

## [1.7.0](https://github.com/absinthe-graphql/absinthe_plug/compare/v1.6.1...v1.7.0) (2026-12-11)


### Features

* add :batching and :max_batch_size options ([#333](https://github.com/absinthe-graphql/absinthe_plug/issues/333)) ([875f590](https://github.com/absinthe-graphql/absinthe_plug/commit/875f590147929434f65f7d3115b55ba2b309b01f))


### Bug Fixes

* send GraphiQL error responses as text/plain and run Sobelow in CI ([#327](https://github.com/absinthe-graphql/absinthe_plug/issues/327)) ([33bc7f6](https://github.com/absinthe-graphql/absinthe_plug/commit/33bc7f614f86406dc7bbb708c6442dcbe0776958))

## [1.6.1](https://github.com/absinthe-graphql/absinthe_plug/compare/v1.6.0...v1.6.1) (2026-11-30)


### Bug Fixes

* return 200 for validation and parse errors under application/json ([#324](https://github.com/absinthe-graphql/absinthe_plug/issues/324)) ([093dfc1](https://github.com/absinthe-graphql/absinthe_plug/commit/093dfc137852248e0d63bed372a8c842da345ade)), closes [#323](https://github.com/absinthe-graphql/absinthe_plug/issues/323)

## [1.6.0](https://github.com/absinthe-graphql/absinthe_plug/compare/v1.5.10...v1.6.0) (2026-11-30)


### Features

* Support GraphQL over HTTP Spec ([#319](https://github.com/absinthe-graphql/absinthe_plug/issues/319)) ([4f1f1ae](https://github.com/absinthe-graphql/absinthe_plug/commit/4f1f1aec039bcbbbcf19ed211130f2a09f9fdb51))

## v1.5.10

- Bug Fix: [Fix XSS vulnerability in GraphiQL js_escape function](https://github.com/absinthe-graphql/absinthe_plug/pull/312)
- Bug Fix: [Better errors for schema module validation failures](https://github.com/absinthe-graphql/absinthe_plug/pull/279)

## v1.5.9

- Chore: [Switch to `Application.compile_env/3`](https://github.com/absinthe-graphql/absinthe_plug/pull/276)
- Feature: [Add token limit to init and raw options](https://github.com/absinthe-graphql/absinthe_plug/pull/281)
- Chore: [Add dialyxer to CI](https://github.com/absinthe-graphql/absinthe_plug/pull/283)
- Chore: [Fix typos](https://github.com/absinthe-graphql/absinthe_plug/pull/287)
- Bug Fix: [Change SSE response structure so that it's compatible with GraphQL SSE standard](https://github.com/absinthe-graphql/absinthe_plug/pull/292)
- Chore: [Update GraphiQL to 3.8.3](https://github.com/absinthe-graphql/absinthe_plug/pull/297)
- Chore: [CI](https://github.com/absinthe-graphql/absinthe_plug/pull/295)[Updates](https://github.com/absinthe-graphql/absinthe_plug/pull/301)

## v1.5.8

- Bug Fix: [Preserve `:context` during init](https://github.com/absinthe-graphql/absinthe_plug/pull/257)

## v1.5.7

- Bug Fix: [Handle over encoded JSON string request body](https://github.com/absinthe-graphql/absinthe_plug/pull/256)

## v1.5.6

- Bug Fix: [Handle invalid batch request structure](https://github.com/absinthe-graphql/absinthe_plug/pull/255)

## v1.5.5

- Bug Fix: [Don't wipe out an existing pubsub value in context](https://github.com/absinthe-graphql/absinthe_plug/pull/249)

## v1.5.4

- Feature: [Set all plug options via put_options](https://github.com/absinthe-graphql/absinthe_plug/pull/243)

## v1.5.3

- Chore: [Loosen Absinthe version](https://github.com/absinthe-graphql/absinthe_plug/pull/242)

## v1.5.2

- Bug fix: [Fix a compilation race condition](https://github.com/absinthe-graphql/absinthe_plug/pull/240) in plug options check.

## v1.5.1

- Feature: Allow overriding `Absinthe.Plug.DocumentProvider.Compiled` process function.
- Feature: Opt out of the default [Transport Batch response nesting](https://github.com/absinthe-graphql/absinthe_plug/pull/237) with `transport_batch_payload_key: false`.
- Feature: [Add `Absinthe.Plug.assign_context/2` helper](https://github.com/absinthe-graphql/absinthe_plug/pull/230) for inserting values into a `conn`'s Absinthe context.
- Ensure all Absinthe.Plug options are overridable via the runtime `put_options` function.

## v1.5.0

- Basically no changes in Absinthe.Plug, but required for Absinthe 1.5 pre-release support
- Chore: Update Plug. Get rid of plug compilation warnings
- Feature: allow to pass a default query to GraphiQL interface

----

## v1.4.6

- Fixes support for newer Phoenix versions.
- Misc bug fixes.
- Breaking Change: when an invalid argument is passed, the return value is now 200 instead of 400
  - This change is to be in line with the GraphQL spec
  - More info: https://github.com/absinthe-graphql/absinthe_plug/issues/195

## v1.4.4

- Bug Fix: Document providers will properly get context now.

## v1.4.3

- Improve socket handling with GraphiQL playground

## v1.4.2

- Reverted some problematic javascript updates added in v1.4.1.

## v1.4.1

- Feature: `before_send:` option. Run a function that can alter the `conn` based on the GraphQL result.
- Chore: Update GraphiQL Workspace and Playground.

## v1.4.0

- Feature: Updated GraphiQL Workspace (`:advanced` interface) to latest version; supports subscriptions.
- Bug Fix: Fix breakage when calling a document provider using `DocumentProvider.Compiled` without passing
  params. (#112)

----

## v1.3.0

- Major rework of the Absinthe.Plug internals, although API stays essentially the same.
- Feature: Supports transport level batching!
- Feature: Document Providers: These enable persisted documents, see the DocumentProvider docs

----

## v1.2.4

- Fix issue with missing `fetch` version in CDN for GraphiQL `:simple` interface.

## v1.2.3

- Plug dependency updated to address https://elixirforum.com/t/security-releases-for-plug/3913
- Support for `:analyze_complexity` and `:max_complexity` options, supporting a new Absinthe v1.2.6 feature. (Thanks, @fishcakez)
- Updated GraphiQL "simple" interface to v0.9.3. (Thanks, @jparise)

## v1.2.2

- Enhancement: Uploaded File support

## v1.2.1

- Add support for the `:root_value` option. As with `:context`, `Absinthe.Plug` will pass the value of `conn.private[:absinthe][:root_value]` to `Absinthe` as the `:root_value` option.
