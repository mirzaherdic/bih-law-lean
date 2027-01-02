# BiH law: automated contradiction search with Lean

Finds contradictions in the legislation of Bosnia and Herzegovina (state, Federation of BiH,
Republika Srpska, Brčko District, cantons) and proves each one with a Lean 4 theorem.

It runs unattended: the [agent runner](https://github.com/Mirza-Herdic/agent-runner) works one
Linear issue at a time (team MH, label `BiH-Law`). [Tier 2](docs/tier2.md) works through the domain inventories and
their follow-ups. The runner pauses when its queue is empty.

- **Results:** searchable website in [English](https://mirzaherdic.github.io/bih-law-lean/) and [Bosnian](https://mirzaherdic.github.io/bih-law-lean/bs/) (GitHub Pages, rebuilt on every push to `main` by `scripts/site/build.py`; translations: [docs/operations.md](docs/operations.md#where-results-are)) · [FINDINGS.md](FINDINGS.md)
- **How it works:** [docs/method.md](docs/method.md) (modules: [docs/method/](docs/method/README.md)) · proof templates: [docs/patterns.md](docs/patterns.md) · joint compliance: [docs/collective.md](docs/collective.md) · plan: [docs/roadmap.md](docs/roadmap.md) · ops: [docs/operations.md](docs/operations.md)
- **Progress log:** [docs/progress.md](docs/progress.md)
- **Releases:** [v1.0](https://github.com/mirzaherdic/bih-law-lean/releases/tag/v1.0), Tier 1, the core laws (notes: [docs/releases/v1.0.md](docs/releases/v1.0.md)); [v0.1.0](https://github.com/mirzaherdic/bih-law-lean/releases/tag/v0.1.0), a dated research snapshot (notes: [docs/releases/v0.1.0.md](docs/releases/v0.1.0.md))
- **v1.0 readiness:** [docs/releases/v1.0-readiness.md](docs/releases/v1.0-readiness.md), the Tier 1 closure audit: what is covered, what is still open and the limitations
- **Paper (draft, not submitted):** [docs/paper/paper.md](docs/paper/paper.md), numbers pinned to v0.1.0 ([results](docs/paper/results-v0.1.0.md), `python3 scripts/paper/stats.py --check`)

A *certified* finding means Lean proves the conflict between the formal versions of the cited
articles, in two formalizations written independently (the second without seeing the first; see
"Cross-check" in the method). Each finding quotes the original text so a lawyer can check the formalization. It is
not legal advice. No finding has been reviewed by a lawyer yet; review packets for 20 certified conflicts are prepared in
[documentation/legal-review/](documentation/legal-review/README.md).

```bash
lake build                          # checks every proof
python3 scripts/check_findings.py   # checks the findings against the Lean sources
python3 scripts/audit/run.py        # no proof shortcut; theorems use only Lean's standard axioms
python3 scripts/render_report.py    # regenerates FINDINGS.md
```

## License

The project's original contributions are licensed under the [MIT License](LICENSE).

This license applies to original project contributions
to the extent their copyright holders have authority to license them.
Third-party materials, including reproduced legislation and official source
documents, retain their applicable legal status and any separate license
terms. No ownership of official legal texts is asserted. See [corpus/SOURCES.md](corpus/SOURCES.md).
