# MH-1292: bars on convicted persons against the FBiH Krivični zakon

Compared: the FBiH Krivični zakon (36/03 to 58/25) čl. 117–121, 125, 125a and the FBiH Zakon o prekršajima (63/14, 19/25) čl. 99–102 with the
provisions of cantonal and federal laws in `corpus/` that shut out a person because of a conviction. They were found by a word search
('osuđivan', 'pravosnažno / pravomoćno osuđen', 'pravomoćna presuda', 'kažnjavan') and each one used below was read in its article.
Record: `documentation/screening/mh-1292.json`.

## What the Krivični zakon says

| Question | Rule |
|---|---|
| What is a legal consequence of a conviction? | the end or loss of rights, or a ban on acquiring them: functions in bodies of authority, companies and other legal persons, occupations, promotion, licences, approvals (čl. 117 st. 1, čl. 118) |
| After which sanctions? | never after a fine, a court admonition, a suspended sentence or a remitted punishment (čl. 117 st. 2) |
| Laid down by whom? | only by law (čl. 117 st. 3) |
| How long does a ban last? | at most ten years from the day the punishment was served, remitted or time-barred; a law may set a shorter time (čl. 119 st. 2); a court may end it after three (čl. 120 st. 2) |
| And then? | the person enjoys and may acquire all rights except those limited by a security measure or a legal consequence (čl. 121 st. 1) |
| When is the conviction deleted? | one year (remitted, suspended), three (fine, prison to one year), five (to three years), ten (to five), 15 (to ten), by court order after 20 (over ten); never for long-term imprisonment, sexual abuse of a child, trafficking in children (čl. 125 st. 1–4) |
| Effect of deletion | the legal consequences end (čl. 119 st. 3) and the person counts as not convicted (čl. 125 st. 7) |

So 'osuđivano lice' in another law can be read to end with deletion, and after it there is **no** collision. Before it there are two cases
in which the person is still convicted and the Krivični zakon already forbids the bar: the punishment was a fine or a suspended sentence
(čl. 117 st. 2), or it was prison of more than five years served more than ten and less than 15 years ago (čl. 119 st. 2, čl. 125 st. 1 tač. f).

## The student organisation law (the question left open by MH-949 and MH-999)

KS Zakon o studentskom organizovanju čl. 21 st. 3 and čl. 31 st. 3: 'lice osuđivano za krivično djelo, privredni prestup ili prekršaj' cannot be
president.

- **Criminal offence**: candidate **BIH-1792**, on the two cases above. The presidency is a function in a legal person (čl. 118 st. 2 tač. a).
- **Misdemeanour**: dropped. Zakon o prekršajima čl. 100 deletes the punishment from the record two years after the final decision and čl. 101
  st. 4 closes the data on a deleted one to all but courts and prosecutors, but no provision says that the person then counts as not
  punished, and none limits what other laws may attach to a punishment (čl. 101 st. 3 even speaks of 'određene pravne posljedice
  kazne'). The assembly can follow both laws: it bars whom it knows to have been punished. What remains is that it can hardly check.
- **Economic offence (privredni prestup)**: no act on it is in `corpus/`; nothing is said here.

## Candidates: bars after a conviction for any offence

BIH-1792 to BIH-1805, one per cantonal act, all of the same shape (the bar names no kind of offence or sentence, or only a low one, and no time):

| Finding | Act | Bar |
|---|---|---|
| BIH-1792 | KS student organisation law | president of the union, of a students' parliament |
| BIH-1793 | K10 internal affairs law | independent board |
| BIH-1794 | K10 police officers law | promotion |
| BIH-1795 | BPK internal affairs law | independent board, police commissioner |
| BIH-1796 | ŽP internal affairs law | independent board, police director, complaints office |
| BIH-1797 | KS police officers law | police board |
| BIH-1798 | KS internal affairs law | independent board, police commissioner, complaints board |
| BIH-1799 | TK internal affairs law | police director (after a fine or suspended sentence) |
| BIH-1800 | USK police officers law | entry into service, police board |
| BIH-1801 | USK internal affairs law | independent board, police director |
| BIH-1802 | USK secondary education law | founder of a school |
| BIH-1803 | USK preschool law | founder of an institution or a playroom |
| BIH-1804 | ZDK internal affairs law | independent board, police commissioner, Office |
| BIH-1805 | KS primary and secondary education law | school board, founder of a school |

K10 čl. 37 and 59 of the internal affairs law hold the same bar, but the gazette's text layer prints their items as 'c)' and '1)' (for e, f), so they
are named in the explanation only.

## The common questions, decided in MH-1307 (`BihLaw/Findings/Bih1792.lean`)

- **Legal consequence of the conviction? Yes** (KZ čl. 118 st. 2 defines it by content). After prison the conflict stands on the other reading too, since
  čl. 121 st. 1 leaves no third kind of limit; after a fine or a suspended sentence it rests on this answer.
- **Does 'osuđivan' end with deletion? Yes**, so only the time before it is claimed. After prison that leaves sentences of more than five years
  (deleted after 15 years or later, the consequence ends after ten); after a fine, the three years to deletion.
- **Does the general part speak to cantonal laws? Yes** (čl. 121 st. 1, 117 st. 3, 119 st. 2, 14 st. 1). Whether it may is competence, not settled.
- **Serving police officers** (promotion, commissioner, director): use the fined officer as witness. A long sentence ends the service (K10 čl. 124 st. 1
  tač. i: six months), so the ten years never matter there; check the canton's own law.
- BIH-1797 to 1801 are proved too (MH-1308). BIH-1799 is narrowed to the fine, like BIH-1794: a candidate for director in Tuzla is a serving officer and
  loses the service at more than three months of prison. In BIH-1800 entry into service is claimed after a fine only, the police board in both cases.
- BIH-1792 to 1796 are proved; the module's `bar`, `genuine_after_prison` and `genuine_after_fine` serve batches 2 and 3 (MH-1308, MH-1309).
- BIH-1802 to 1805 are proved (MH-1309). 'Osuđen na kaznu' (USK preschool law) and 'na kaznu zatvora' (KS čl. 11 st. 9) are read without the suspended
  sentence, in which the punishment is fixed but not carried out (KZ čl. 59, 62). KS čl. 107 st. 6 is read by the highest punishment for the offence.

## Left to MH-1306 (done: `mh-1306-listed-convictions.md`)

- Bars after **listed offences** or offences that make a person 'unworthy' (teachers, founders, university and police posts) in the laws of nearly
  every canton.
- **Federal laws**: Zakon o mirnom rješavanju radnih sporova čl. 24, Zakon o unutrašnjim poslovima FBiH čl. 49, Zakon o igrama na sreću čl. 11, 68, 89,
  104, 116, Zakon o bankama čl. 64, Zakon o Agenciji za bankarstvo čl. 18, 28, Zakon o računovodstvu i reviziji čl. 58, 62, Zakon o koncesijama čl. 10.
  Same order and rank: the later special law may settle the pair.
- Controls with a limit of time: Zakon o privrednim društvima čl. 248 (five years), Zakon o državljanstvu FBiH čl. 8 (eight years), Zakon o ličnom imenu
  čl. 16 ('dok traju pravne posljedice osude').

## Leads inside the general part (left to MH-1305)

- čl. 43 st. 1 (prison not shorter than 30 days) against čl. 48 st. 3 with čl. 47 st. 2 (an unpaid fine of five daily amounts becomes five days). The rule on
  replacement is the special one and may settle it.
- čl. 61 st. 5 (no court admonition for offences against the armed forces of the Federation): the chapter was deleted by 42/10 čl. 69.
- References left behind by amendments: čl. 56 (čl. 53 for 54), čl. 75 st. 5 (čl. 65 for 66), čl. 77 st. 4 (čl. 66 st. 5), čl. 382b st. 10 (čl. 113, 114 for 117, 118).
