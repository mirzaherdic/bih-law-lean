# MH-757: shortened procedures for planning documents in the TK, USK and Posavski laws

Follow-up of MH-182 (BIH-0722). One shape: a cantonal provision that lets a planning document be amended or adopted by a
shortened or urgent procedure, against FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 23 st. 5 (an amendment
follows the procedure for making and adopting the document) and čl. 29 st. 3 (public debate of every document after its
draft). Record: `documentation/screening/mh-757.json`. Kanton Sarajevo was done in MH-227 (BIH-0849) and not searched again.

Search: `python3 scripts/show.py search "skraćen|hitn|žurn"` over the three acts, and a second search for every provision
on amending a plan (`izmjen|dopun|promjen` near `plan|dokument`); every hit on planning documents read in its article.

| Act | Provision | Result |
|---|---|---|
| TK 6/11 … 7/26 | čl. 49 st. 2–3: amendment by a shortened procedure where the basic concept is not essentially changed; the proposal straight to the Assembly or council | **BIH-1589** |
| TK | čl. 48: detailed plan in an emergency made and adopted by a shortened procedure the decision defines | no candidate (below) |
| USK 8/25, 8/26 | čl. 46 st. 6–7: the same as TK čl. 49 st. 2–3 | **BIH-1590** |
| ZP 6/16, 10/19, 9/24 | čl. 51 st. 4–5: an amendment follows the procedure for making the document, no exception | agrees with FBiH čl. 23 st. 5 |
| ZP | čl. 49: as TK čl. 48 | no candidate (below) |

Not candidates:

- **Emergency plans (TK čl. 48, ZP čl. 49)** against FBiH čl. 29 st. 3. The decision to start the plan defines the
  shortened procedure (st. 2), and that decision must hold provisions on public participation (TK čl. 41 st. 2, ZP čl. 40
  st. 2; FBiH čl. 23 st. 2 tač. 7). FBiH čl. 29 st. 3 sets a longest duration of the debate and no shortest, so a short
  debate honours both. Nothing in the text allows leaving it out. MH-182 read ZDK čl. 49 the same way. FBiH čl. 23 st. 5
  is about amendments and does not reach the making of a new plan.
- **Zoning plan** (TK čl. 36 st. 3, USK čl. 38 st. 4 tač. i, ZP čl. 35 st. 3): the plan holds 'jasno definirane procedure'
  for its own amendment. They can be the procedure for making the plan; no shorter one is allowed in words.
- **Plan parcelacije** (TK čl. 39 st. 2, USK čl. 27 st. 9, ZP čl. 38 st. 2): 'hitnost' is why the auxiliary plan is
  made, not a shorter procedure for adopting it.
- **'Skraćeni nacrt'** (TK čl. 45 st. 5, 46 st. 6; ZP čl. 44 st. 5, 45 st. 6): a summary of the draft for the debate.

The FBiH Uredba o jedinstvenoj metodologiji (63/04, 50/07, 84/10) čl. 9 st. 1 repeats čl. 23 st. 5 ('po istom postupku'), and
its čl. 1 covers planning documents 'na svim nivoima prostornog planiranja'. This bears on the doubt about the reach of the
federal law (čl. 1 st. 1) in BIH-0722, 0768, 0849 and 0899 too. MH-849 searches the decree itself.
