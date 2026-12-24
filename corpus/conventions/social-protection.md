# Norm conventions: social protection

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Social protection laws (MH-1545, the FBiH law on the basics of social protection 36/99) use these addressees: `centre for social work (centar za
  socijalni rad)`, `social protection institution (ustanova socijalne zaštite)`, `founder of the institution (osnivač ustanove)`, `beneficiary
  (korisnik prava)`, `competent body of the municipality (nadležni organ općine)`, `canton (cantonal regulation; propis kantona)` for what the federal
  law leaves to a cantonal regulation, `competent cantonal bodies (nadležni organi kantona)`, `medical commissions (ljekarske komisije)`, and
  `this Law` for definitions, groups of beneficiaries and kinds of rights.
- What a canton may or must regulate is a `competence` of `canton (cantonal regulation; …)`, with the limit the federal law sets ('ukoliko to nije uređeno
  ovim zakonom') as a condition; a binding content ('utvrđuju se povoljniji uvjeti') is an `obligation`. A right is a `permission` of the person who has it,
  each cumulative ground a condition, numbered as in the act.
- The groups of beneficiaries, kinds of rights and grounds of unfitness for work are one `definition` per list item.
- A norm resting on an article that ended says so in `conditions` with the ending provision ("čl. 58 no longer applies (60/23 čl. 57) …"): a candidate search
  must not read it as current law without checking that.
- Other value keys: `age_max` ('do 18 godina'), `age_over` ('starije od', 'iznad'), `age_under` ('manje od'), `child_age_max`, `period_years_min`,
  `notice_months_max`, `days_after_publication`, `fine_min_km`, `fine_max_km`.
