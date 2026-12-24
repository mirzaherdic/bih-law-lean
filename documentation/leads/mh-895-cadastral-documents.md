# MH-895: cadastral documents demanded from the applicant in seven cantons' planning and building laws

Follow-up of MH-227 (BIH-0852), MH-236 (BIH-0901) and MH-789 (BIH-0932). One shape: a cantonal law makes the applicant enclose
a cadastral extract or copy of the cadastral plan and has the body call for it, then dismiss or refuse the request, against
FBiH Zakon o upravnom postupku (ZUP) čl. 158 st. 4 and čl. 14 (as amended by 61/22): such documents may not be required of a
party, and the data are obtained ex officio. Record: `documentation/screening/mh-895.json`.

Search: `python3 scripts/show.py search` over the nine acts, once for the documents (`katast|posjedovn|geodetsk|gruntov|zemljišnoknj`)
and once for the procedure (`službenoj dužnosti|dopun… zahtjev|odbac…|upravnom postupku|potpunog/urednog zahtjeva`). The document
lists and the procedure articles of each permit were then read in full, with ZUP čl. 1, 2, 14, 66, 67, 158, 169 and FBiH Zakon o
prostornom planiranju čl. 1, 2, 39–43, 45, 46a, 53–56.

## Result: yes in all seven cantons

| Canton | Yes/no | Document | What happens without it | Finding |
|---|---|---|---|---|
| Bosansko-podrinjski | **Yes**, removal permit | čl. 143 st. 3 | call čl. 144 st. 3, dismissal st. 4 | **BIH-1625** |
| Posavski | **Yes**, removal permit | čl. 153 st. 3 | call čl. 154 st. 3, dismissal st. 4 | **BIH-1626** |
| Srednjobosanski | **Yes**, urban planning consent | Zakon o prostornom uređenju čl. 65 st. 1 tač. c | call st. 3, dismissal st. 4 | **BIH-1627** |
| Tuzlanski | **Yes**, removal permit | čl. 141 st. 3 | call čl. 142 st. 3, dismissal st. 4 | **BIH-1628** |
| Unsko-sanski | **Yes**, reconstruction permit | čl. 142 st. 3 tač. c | čl. 142 st. 2 with call čl. 110 st. 4, refusal st. 5 | **BIH-1629** |
| Zeničko-dobojski | **Yes**, removal permit | čl. 146 st. 3 tač. a | call čl. 147 st. 3, dismissal st. 4 | **BIH-1630** |
| Zapadnohercegovački | **Yes**, location permit (weakest) | Zakon o prostornom uređenju čl. 51 st. 2 tač. a | call čl. 52 st. 1, deemed withdrawn st. 2 | **BIH-1631** |

## Outcome (MH-1194)

BIH-1625 to BIH-1630 are proved (`BihLaw/Findings/Bih1625.lean` to `Bih1630.lean`) and await the cross-check. BIH-1631 is rejected: ŽZH
ZPU čl. 52 st. 1 asks for a completion only 'kada je to potrebno', and čl. 54 st. 4 binds the same bodies to the ZUP without a reservation, so the
pair is settled for the ZUP (`BihLaw.Findings.Bih1631.settled`). The common doubt below is out of date: both FBiH cadastre laws are in
`corpus/` since MH-1464 and MH-1470 and make the cadastre an official record.

## Per permit

"Listed only": the document is in the list, but the act has no call for it and no dismissal of its own (ZUP čl. 67 covers an
incomplete request). "Surveyor": the list asks for a survey or accepts one, which is no public document on recorded facts.

| Canton | Location information / permit | Urban planning consent | Building permit | Use permit | Removal permit |
|---|---|---|---|---|---|
| BPK | listed only, čl. 66 st. 3 | listed only, čl. 72 st. 1 | surveyor, čl. 113 st. 2 | surveyor accepted, čl. 130 st. 2 | **clash** |
| Posavski | listed only, čl. 68 st. 3 | listed only, čl. 74 | surveyor, čl. 125 st. 2 | none, čl. 141 st. 2 | **clash** |
| SBK | listed only, ZPU čl. 80 st. 2 | **clash** | surveyor accepted, ZG čl. 35 st. 2 tač. f | listed only, ZG čl. 51 st. 2 tač. b | none, ZG čl. 63 st. 3 |
| TK | listed only, čl. 65 st. 3 | listed only, čl. 70 | none, čl. 113 st. 2 | surveyor, čl. 129 st. 2 | **clash** |
| USK | listed only, čl. 64 st. 2 | listed only, čl. 71 st. 2 | none, čl. 109 st. 2 (reconstruction: **clash**) | surveyor, čl. 130 st. 2 | none, čl. 144 st. 3 |
| ZDK | listed only, čl. 70 st. 3 | ex officio clause, čl. 75 st. 2 | surveyor, čl. 118 st. 2 | surveyor, čl. 134 st. 2 | **clash** |
| ŽZH | **clash** | (location permit) | same shape, ZG čl. 48 st. 2 tač. b, čl. 50 st. 4–5 | surveyor, ZG čl. 64 st. 2 | none, ZG čl. 76 st. 3 |

Principled permit for a complex structure: USK čl. 118 st. 7, TK čl. 120 st. 5, ZDK čl. 125 st. 5 and SBK ZG čl. 40 st. 6 let the
situation be shown on a geodetic base (TK, ZDK and SBK for large sites); ŽZH ZG čl. 53 st. 3 tač. c does not. Posavski čl. 132 st. 5
and BPK čl. 121 st. 5 ask for a survey, and for land-register extracts. Not recorded separately (one candidate per canton).

## Clauses that could remove the clash

- **ZDK** čl. 75 st. 2, 118 st. 3, 134 st. 3, 142 st. 3: instead of documents the deciding body issues or keeps records of, the
  request gives data from which they are obtained ex officio. Repeated permit by permit and absent from čl. 146–147, so the removal
  permit keeps the clash. For the consent the clause removes it where the deciding body itself keeps the cadastre.
- **BPK** čl. 144 st. 1 ('sve faze rada obavlja službeno lice … po službenoj dužnosti'): who conducts the procedure, not who
  supplies the enclosures, since st. 3–4 still address the owner. A doubt in BIH-1625.
- **SBK** ZPU čl. 69 st. 3, **TK** čl. 66 st. 3 and 68 st. 5, **USK** čl. 65 st. 3, **BPK** čl. 67 st. 3 and 69 st. 5: only consents and opinions of
  utilities and other bodies are obtained ex officio.
- **ŽZH** ZPU čl. 54 st. 4 has the bodies act 'u skladu sa' ZUP. If that makes čl. 52 give way, BIH-1631 is settled for the ZUP.
- **USK** čl. 62d, **ZDK** čl. 69: a federal regulation on the electronic procedure will govern obtaining data ex officio. It is not in
  `corpus/`; neither article itself obliges the body to obtain the extract.

## Points read

- **A special federal law (ZUP čl. 2)?** FBiH Zakon o prostornom planiranju čl. 55 tač. 2 lists 'izvod iz katastra - katastarska
  čestica', but only for building permits of the federal Ministry (čl. 40, 54). It does not cover the cantonal procedures. Whether
  čl. 55 itself departs from čl. 158 st. 4 is a separate question, not examined here.
- **Land-register extracts** (proof of the right to build or of ownership) are kept by courts, not administrative bodies: left out,
  as in BIH-0901.
- **TK legalisation law**: same shape, already BIH-0947 (MH-840); another act and procedure.
- **Common doubt**: the cadastre law is not in `corpus/`, so that the cadastre is an official record rests on its nature.
