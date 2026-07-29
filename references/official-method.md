# Official method distilled

The three case studies are examples, not API references. Their older QL snippets may use legacy data-flow APIs. Re-express their method using the API shipped with the installed CodeQL bundle.

> **For corrected, matrix-cited API facts** (e.g. `asDefiningArgument` vs `asExpr` for
> reference-output sources; `SwitchCase.getAStmt+()` vs `getEnclosingStmt+` for case-scope;
> IRGuards viability on small DBs; global-flow limits), consult the biopsy recipe at
> `/srv/workspace/G2D-Sec/hunts/codeql-biopsy/results/biopsy/recipe.md` — every claim is
> backed by a `matrix.csv` row with count + eval_s. [src: recipe §12]

## Core model

CodeQL defines variant analysis as using a known vulnerability as a seed, then developing or iterating a query to find logical variants that manual review may miss. The practical loop is:

```text
known bug -> semantic abstraction -> broad query -> inspect results
          -> add flow or guards -> expand semantic APIs -> regression tests
```

## Case-study lessons

### Exiv2: broad enumeration, then proven-safe filters

GitHub Security Lab began an unsafe `operator[]` query by enumerating the dangerous operation. It returned 402 results. The query was refined using project-specific exclusions, the Guards library to ensure a condition controls the indexed block, Global Value Numbering to relate checked and indexed values, and local data flow for copied length expressions.

Apply this lesson when the sink is clear but the correct guard has multiple source forms. First ensure the seed is present; then remove only safety patterns the query can prove.

Source: https://github.blog/security/vulnerability-research/adding-custom-codeql-queries-code-scanning/

### Rsyslog: local taint for non-textual variants

The Rsyslog study notes that grep misses copies and intraprocedural propagation. It models the relevant raw-message field as a local taint source and loop-condition expressions as sinks. Roughly 75 results exposed a related bug shape.

Apply this lesson when the known value is copied, cast, decremented, or used indirectly in a loop or length expression inside one function.

Source: https://securitylab.github.com/resources/bug-hunting-codeql-rsyslog/

### Linux wireless: explore sibling APIs after a precise query stalls

A query from `cfg80211_find_ie` to the length argument of `memcpy` produced no interesting new result. The researcher then enumerated similarly named `*_ie` functions, reviewed their semantics, and substituted `ieee80211_bss_get_ie`, finding two related vulnerabilities.

Apply this lesson when a precise source model is correct but too narrow. Explore sibling APIs before adding an indiscriminate wildcard source model.

Source: https://securitylab.github.com/resources/anatomy-of-a-coffee-bean-wireless-vulnerabilities-in-linux-kernel/

## Supporting official documentation

- Variant analysis and CodeQL analysis lifecycle: https://codeql.github.com/docs/codeql-overview/about-codeql/
- Variant-analysis tutorial and source/sink modeling: https://github.blog/security/vulnerability-research/codeql-zero-to-hero-part-3-security-research-with-codeql/
- C/C++ local and global data flow: https://codeql.github.com/docs/codeql-language-guides/analyzing-data-flow-in-cpp/
- General data-flow concepts: https://codeql.github.com/docs/writing-codeql-queries/about-data-flow-analysis/
- Partial-flow debugging: https://codeql.github.com/docs/writing-codeql-queries/debugging-data-flow-queries-using-partial-flow/
- Custom query regression tests: https://docs.github.com/en/code-security/how-tos/find-and-fix-code-vulnerabilities/scan-from-the-command-line/test-custom-queries
- Query metadata and path queries: https://codeql.github.com/docs/writing-codeql-queries/metadata-for-codeql-queries/ and https://codeql.github.com/docs/writing-codeql-queries/creating-path-queries/
- Query packs and reusable query suites: https://docs.github.com/en/code-security/concepts/code-scanning/codeql/query-packs and https://docs.github.com/en/code-security/tutorials/customize-code-scanning/create-query-suites
- Open-source standard libraries and queries: https://github.com/github/codeql

## Non-negotiable implications

1. Standard suites and variant queries solve different problems.
2. A known bug is a query test and semantic seed, not a new finding.
3. Broad results are useful evidence during query development.
4. Guards must prove the exact invariant at the sink.
5. No-result queries may indicate an incomplete API model, not absence of variants.
6. Static matches remain candidates until reachability and impact are established.
7. Legacy blog syntax should be translated to the installed modular data-flow API rather than copied verbatim.
8. Exploratory queries and CI queries have different recall/precision goals and should remain separate artifacts.
