# Independent legal review (MH-658)

**Status on 19 December 2026: packets prepared, not sent, no response received. No finding of this project has been
reviewed by a lawyer.** Until a qualified lawyer's written response is received, no document, release, report or
statement of the project may say or suggest that a finding was externally reviewed. After a response, only the
findings it covers may be described as reviewed, and only with the verdict the lawyer gave.

Certified means proved twice in Lean 4 from formal versions of the provisions, the second time blind
(`docs/method/cross-check.md`). A proof shows that the conflict follows from the formal versions; it does not show that
the formal versions say what the articles say, or that a court would see a conflict. This review asks a lawyer exactly
that, for 20 findings.

## The 20 findings

`packets/README.md` lists them, with links to one packet per finding (`packets/BIH-xxxx.md`). They cover administrative
procedure, labour, public procurement, concessions, banking, health insurance, pensions, land registers and property,
adult and primary education, tax enforcement, VAT and excise; the state, the Federation, Republika Srpska, Brčko District
and one canton; and every kind of conflict scope the project certifies except amendments (within one act, law against
bylaw, law against law, state against entity).

How they were chosen (`selection.json`, which also says why each one was picked):

1. Automatic criteria, met by 124 of the 302 certified findings at commit `ea759cc3`: certified with a blind cross-check;
   a conflict between norms (`duty_conflict` or `permission_conflict`), not a defect of a single provision; scope not
   `amendment` (drafting slips of amending acts); severity `high` or `medium` (the agent's own estimate); no
   `open_terms` (the proof does not rest on a term a body or court decides); no `quote_exceptions` (every quote is
   checked verbatim against the cited provision).
2. By hand: one finding per family of near-identical findings (BIH-0001 stands for the same two start days in the FBiH, Brčko and RS laws, BIH-0002, BIH-0003 and BIH-0035, the RS law counting from service,
   BIH-0292 for four findings on who appoints school directors, BIH-0106 for the dividend ban in both entities),
   spread over domains and legal orders, preferring conflicts whose texts are plain (numbers, deadlines, who decides)
   over ones that rest on a contested reading. Every high-severity finding that met the criteria was considered;
   BIH-0324, BIH-0327 and BIH-0551 were left out as further framework-law findings, BIH-0293 and BIH-0294 as siblings of
   BIH-0292.

Two findings (BIH-0289, BIH-0292) set a state framework law against an RS law. The proofs take the framework law as
binding on its own terms; whether the State could bind the entities in education is a constitutional question the
project cannot decide, and the packets ask it.

## What a packet holds

1. The claim, in English (the finding's title) and in Bosnian; kind, scope, severity, proof status, and why it was
   selected.
2. Every article the finding cites, whole and verbatim from `corpus/`, with the quotes the finding rests on and the
   official source of each act.
3. Temporal applicability: the gazette numbers of the version read, whether the text is an official consolidation, a
   consolidation another body published that is not official (named, with the source's own label; `meta.json`
   `consolidation`, MH-673) or the project's own, publication, entry into force, application and end where the corpus records them, and the day
   the text was fetched. Where the corpus records no dates, the packet says so and the reviewer is asked.
4. The priority analysis each proof uses (lex specialis, lex posterior, lex superior, express clauses), in words.
5. Links to both Lean modules at commit `ea759cc3b85ac26aece45eccf9f022d923482e00`, and the issues that proved and
   cross-checked the finding.
6. The finding's explanation as the agent wrote it (English; it gives the example situation, the readings taken and
   the doubts weighed), followed by its Bosnian rendering (`explanation_bs`, MH-663).
7. Seven general questions and one question for that finding, in English and Bosnian.
8. A response form whose verdict (`agrees`, `disagrees`, `unsure`) and note map onto the finding's `legal_review`.

## For the owner

1. Engage a lawyer qualified in Bosnia and Herzegovina (an advokat, or a law teacher of public or administrative law)
   who has had no part in the project, and ask them to declare any conflict of interest. One reviewer for all 20 is
   enough to start; a second reviewer for the findings the first marks `unsure` is worth considering.
2. Send `packets/README.md` and the 20 packets (Markdown; `pandoc packets/BIH-0001.md -o BIH-0001.pdf` makes a PDF),
   with the reviewer's note below. Agree the fee and a reply date (the issue asks for the review to be under way
   within two weeks of 19 December 2026).
3. Before sending, run `python3 scripts/legal_review/packets.py --check`. If it reports packets as stale (a finding or
   an act changed since they were made), regenerate them with `python3 scripts/legal_review/packets.py` and send the
   new ones.
4. When a response arrives, store it unchanged in `responses/` (`responses/BIH-xxxx.md` or the signed PDF), then enter
   the lawyer's verdict in the finding's `legal_review` (`scripts/findings_store.py update`): `reviewer` (name and
   qualification), `date` (of the response), `verdict` (as the lawyer ticked it), `note` (the lawyer's main reason, in
   their words, and the file in `responses/`). Run `python3 scripts/check_findings.py` and
   `python3 scripts/render_report.py`. Only the lawyer's own verdict goes there: an agent session never writes
   `legal_review`, not even from a response (`docs/method.md`, "Rules for every session").
5. File an issue for each `disagrees` or `unsure`: a session then reads the response against the articles and either
   keeps the finding with the lawyer's reasoning added to `explanation`, returns it to `candidate`, or rejects it with
   the reason. The answers to the general questions (a later amendment, case law, a priority rule the project does not
   model) may also call for changes to the method or to other findings.

## For the reviewer / Za recenzenta

Each packet sets out one conflict between legal provisions that an automated system found and proved in a formal
language. We ask whether it is a real conflict in the law of Bosnia and Herzegovina: whether the provisions are quoted
and dated correctly, read correctly, govern the same situation, and are not reconciled by a rule of priority or by
practice. Please answer the questions in section 7 of each packet in the form in section 8, and tick one verdict. An
answer that the finding is wrong is as useful as one that it is right. Your verdict will be recorded as you give it,
with your name, and nothing else will be attributed to you.

Svaki paket izlaže jedan sukob između pravnih odredbi koji je automatizovani sistem pronašao i dokazao u formalnom
jeziku. Pitamo da li se radi o stvarnom sukobu u pravu Bosne i Hercegovine: da li su odredbe tačno citirane i
datirane, pravilno protumačene, da li uređuju istu situaciju i da li ih ne usklađuje neko pravilo o prednosti ili
praksa. Molimo da na pitanja iz odjeljka 7 svakog paketa odgovorite u obrascu iz odjeljka 8 i označite jednu ocjenu.
Odgovor da je nalaz pogrešan jednako je koristan kao i odgovor da je tačan. Vaša ocjena bit će zabilježena onako kako
je date, s Vašim imenom, i ništa drugo Vam neće biti pripisano.

## Files

- `selection.json`: the 20 ids, the criteria, why each was chosen, the Bosnian claim and the question for each finding,
  and the commit the proof links point to.
- `packets/`: generated by `scripts/legal_review/packets.py`; do not edit by hand. `--check` fails when a selected
  finding no longer meets the criteria, a phrase the selection quotes is not verbatim in the cited articles, a Lean
  module is missing from the pinned commit, or a packet is missing; it reports stale packets without failing.
- `responses/`: the lawyer's responses, unchanged (empty until one is received).
