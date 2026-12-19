# Maintenance delta reports (MH-510)

One report per maintenance round, written by `python3 scripts/maintenance/delta.py --issue MH-n --md mh-n.md --json
mh-n.json` (`docs/method/maintenance.md`, "Maintenance: amendments"; `corpus/MAINTENANCE.md`): for each act the round changed, the
new amending acts, whether their edits were validated against the text before the round, the affected provisions, the
pre/post lint, the dates recorded (or still unknown), the findings to re-read with their applicability windows, the
norms to re-extract and the ledger entries to recheck, each as an action. The report is mechanical: it changes no
finding, no record and no corpus file, and no legal conclusion follows from it alone.

The fixture `scripts/maintenance/fixtures/` (fictional acts, `scripts/maintenance/test_delta.py`) shows every case.
