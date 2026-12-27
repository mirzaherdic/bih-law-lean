# Norm conventions: companies and their registration

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Laws on the registration of business entities (MH-81: state, FBiH, Brčko, RS; `scripts/corpus/registration_norms.py` holds the codes and the format of the hand-written lines
  in `scripts/corpus/registration_norms/*.txt`) use these addressees: `registration court (registarski sud)`, `competent registration court (nadležni registarski sud)`,
  `applicant (podnosilac prijave)`, `registered entity (subjekt upisa)`, `person with a legal interest (lice koje ima pravni interes)`, `special category of applicants for deletion
  (posebna kategorija podnosilaca zahtjeva)`, the tax authority, the authority for classification by activity and, in Republika Srpska, the Agency (APIF), which receives the applications.
- **Registration court or competent registration court**: the one the paragraph names. Where it names none (passive), the court that does the act elsewhere in the law, with the
  condition `the text names no actor (passive)`.
- **Lists of documents** ('uz prijavu … podnose se sljedeće isprave') are one `obligation` of the applicant per item; the action repeats the kind of entry, so each norm can be read alone.
  A duty that holds only for some applicants ('ako je posebnim zakonom predviđeno') has that part in `conditions`.
- **Lists of data** entered in the Register are one `obligation` of the court per item. What an application, decision or conclusion contains is an `obligation` of that paper.
- **Items without a `tač.` form** (đ, ž, lj, nj, ć and items printed twice): the norm stands on the paragraph, one per item.
- **The court refuses or rejects**: `odbija` is refuse, `odbacuje` is reject. Keep them apart; the laws use both for defects of an application.
- **Time limits**: `deadline_days` with `deadline_from`; `deadline_working_days` when the text says 'radnih dana'; `deadline_days_min` and `deadline_days_max` for a time the court sets within a
  range; a subjective and an objective limit together are `deadline_days` and `deadline_days_objective`, each with its `…_from`. `validity_days` for a reservation of a name, `deadline_days_before`
  when counted back from an assembly, `ownership_share_percent` and `minority_share_percent_min` for shares in a company.
- More English words: `firma` firm, `poslovno ime` business name, `podružnica` branch, `spajanje` consolidation, `pripajanje` merger, `podjela` division, `osnovni kapital` basic capital,
  `prokura` procuration, `zaključak` conclusion (procedural order), `rješenje` decision, `izvod` extract.
