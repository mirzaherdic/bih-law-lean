# Amendment checks

Phase 6 of `docs/roadmap.md`: each maintenance round checks every act in `INDEX.md` for amendments
published after the version read, and records here what it read, what it found and what it could
not check. Newest round first. An amendment in force means: re-ingest the act, re-extract its
norms, re-check the findings that cite it. `meta.json` notes are rewritten when an act is fetched
again, so the record of each check lives here.

Gazette tables of contents (state, FBiH, Kanton Sarajevo) are read with
`python3 scripts/corpus/gazette_toc.py --gazette bih|fbih|ks --from YEAR --to YEAR --match REGEX …`
(free act lists of sluzbenilist.ba; one line per matching act, then the issues read per year). An
issue whose page lists no act is checked in its free PDF; where that PDF needs a subscription or
is missing, the script prints the issue as UNCHECKED.

## Note (MH-59, 2026-12-14): FBiH Constitution before 2008

Round 3 read the FBiH act lists from 2008. The HR's Decision 06/22 lists the Constitution's gazettes, among them
**32/07**, which the House of Representatives' consolidated text does not: the HR's Decision 44/07 correcting the
first sentence of čl. VI.C st. 7 (Službene novine FBiH 32/07, 16. 5. 2007; `gazette_toc.py --gazette fbih --from 2007
--to 2007 --match USTAV`). It is now ingested with 06/22 and 09/23 as acts of their own and mapped in the
Constitution's `meta.json`. The rest of the HR's list matches the text's footnote (which also names 60/02). Older
FBiH act lists (before 2007) were not read.

## Round 3 (MH-141, 2026-12-13)

Run on the day the nine acts were ingested; it closes the gaps the ingest sessions left (FBiH
Zakon o upravnom postupku after 61/22, FBiH Constitution 2009–2026, RS Constitution after 48/11).
**No amendment in force was found that the corpus text lacks.** Nothing was re-ingested;
`findings/findings.json` has no findings to re-check.

| Act | Version read | Checked | Result |
|---|---|---|---|
| state · Ustav BiH | Annex 4 + Amendment I (25/09) | Službeni glasnik BiH act lists 2009–2026 (`--match "USTAV(A)? BOSNE" --match "AMANDMAN.* USTAV"`) | Only Amendment I (25/09). 70/25: the Council of Ministers formed a working group to draft amendments to the Constitution (with the Election Law); no amendment published. |
| state · Zakon o upravnom postupku | 29/02 … 53/16 | Službeni glasnik BiH act lists 2009–2026 (`"UPRAVNOM POSTUPKU"`) | Amending laws 93/09, 41/13, 53/16, all in the text read; after 53/16 only the Ministry of Justice reporting instruction 71/18 (not an amendment). |
| state · Zakon o slobodi pristupa informacijama na nivou institucija BiH | 61/23 | Službeni glasnik BiH act lists 2009–2026 (`"SLOBODI PRISTUPA INFORMACIJAMA"`) | After 61/23 only the Council of Ministers' fee decision 63/24 (implementing act, not an amendment). |
| fbih · Ustav FBiH | Amendments I–CIX (to 88/08) | Službene novine FBiH act lists 2008–2026 (`"USTAV(A)? FEDERACIJE" "AMANDMAN" "DEBLOKIRA"`) | After CIX (88/08): the HR's decision enacting Amendments CX–CXXX (**79/22**, 5.10.2022), its correction of the Bosnian, Croatian and Serbian texts (**80/22**, 7.10.2022), and the HR's decision unblocking the appointment of the FBiH Government (**31/23**, 28.4.2023; Amendment CXXXI). All three are already known as not applied (MH-59); 80/22 and the gazette number 31/23 are new. Nothing after 31/23. |
| fbih · Zakon o upravnom postupku | 2/98, 48/99, 61/22 | Službene novine FBiH act lists 2008–2026 (`"UPRAVNOM POSTUPKU"`) | After 61/22 (3.8.2022) nothing; 6/10 is a reporting instruction of the FBiH Vice-President (not an amendment). Every issue after 61/22 was read. |
| rs · Ustav RS | 21/92 … 117/05, CXXII (48/11) in čl. 79 | National Assembly: adopted laws (all 67 pages, 1 324 laws, 23.12.2003–21.8.2026), Ostali akti, Odluke, Zakoni u proceduri, Javne rasprave | Lists Amendments 106–113 (98/03) and Amendment 122 (48/11), and the Constitutional Law implementing Amendments 115–121 (117/05). No later amendment. A **new Constitution is in procedure, not adopted**: Odluka da se pristupi donošenju novog Ustava (22/25, 14.3.2025), Odluka o utvrđivanju Nacrta Ustava (23/25, 18.3.2025), Nacrt in "Zakoni u proceduri". Gazette (slglasnik.org) not read: login. |
| rs · Zakon o opštem upravnom postupku | 13/02, 87/07, 50/10, 66/18 | National Assembly adopted laws (as above) | Amending laws 50/10 and 66/18 only, both applied. |
| brcko · Statut | 17/08, 39/09 (consolidated 2/10) | Assembly site: Statute PDF (last modified 25.8.2017), news | **Pending, not in force:** Prijedlog Amandmana I na Statut (shortens the budget review period in čl. 41 st. 2 from two months to one), adopted in first reading on 2.12.2026, public debate 8.12.2026, second reading to follow. Re-check in the next round. |
| brcko · Zakon o upravnom postupku | 3/00 … 48/11, 21/18, 23/19 | Assembly laws register folder | Files 48/11 (prečišćeni tekst), 21/18, 23/19 and the unofficial consolidated version; nothing after 23/19. |

Not checked, for the next round:

- Issues whose page lists no act and whose PDF is not free (they are probably issues without an
  official part, but this was not confirmed). Službene novine FBiH: 72/12, 90/18, 59/19, 61/19, 4/22,
  5/22 (all before 61/22; only the Constitution check depends on them). Službeni glasnik BiH 2009–2026
  (the Constitution check; from 73/16 also the Zakon o upravnom postupku, from 67/23 also the
  Zakon o slobodi pristupa informacijama): 16/13; 91/14; 15, 47, 49, 64, 66/15; 27, 50, 73/16; 31, 61, 63, 65/17; 73/18; 18, 31, 47, 49, 51, 57, 58,
  67, 71/19; 3, 5, 9, 11, 19, 37, 42, 50/20; 37, 55, 72/21; 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61,
  63, 88/22; 33, 67, 69, 73, 89/23; 1, 30, 45, 76/24; 19, 27, 55, 61, 80/25; 1, 5/26.
- The RS and Brčko gazettes themselves (slglasnik.org needs a login; bdcentral.net does not answer
  from the runner): RS and Brčko checks rest on the legislatures' lists.
- Službeni glasnik BiH and Službene novine FBiH issues published after 2026-12-13.
