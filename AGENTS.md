# FuseBar

Discover code with codebase-memory-mcp (index_repository if unindexed). Prefer search_graph, trace_path, get_code_snippet, query_graph and search_code for symbols. Use rg for literals, config, docs or graph gaps.

Read docs/PLAN.md before scope changes. Keep data local, native icons user-controlled, unknown states explicit and OrbView positions stable. Justify new runtime dependencies.

After adding sources or editing project.yml run `xcodegen generate`. Build with `zsh Scripts/build.sh`, test with `zsh Scripts/test.sh`. Restrict localization, catalog parity and runtime string tests to en and zh-Hans. Record observations in docs/VALIDATION.md. Never present simulations as hardware verification.

## Releases (Distribution/README.md)

1. Bump MARKETING_VERSION and CURRENT_PROJECT_VERSION in project.yml, regenerate, build and test.
2. Write Distribution/RELEASE_NOTES.md or pass a notes file as argument 2.
3. Commit and push. From a clean tree run `zsh Scripts/release.sh vX.Y.Z` to validate version, test, archive, notarize, export the stapled Developer ID app, push tag and draft the signed ZIP release.
4. Tag triggers .github/workflows/release.yml. Require Team N9Q47Y2LQ4, bundle ID, version, universal architectures, signature and stapled notarization checks before SHA256SUMS.txt and publication. Retry via workflow_dispatch with tag. Never publish unsigned or unnotarized builds.
