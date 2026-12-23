# MH-811: the unknown-investor notice-board clause of the cantons' spatial planning laws

Follow-up of MH-218 (BIH-0818). One shape: a cantonal clause that posts an inspector's decision against an unknown investor
on the notice board and lets a period run from the day of posting, against FBiH Zakon o upravnom postupku (ZUP) čl. 92
(delivery by posting is deemed made 15 days later) and čl. 227 st. 2 (the appeal period runs from delivery). Record:
`documentation/screening/mh-811.json`.

Search: `python3 scripts/show.py search "oglasn|nepoznat"` over every cantonal planning, building and inspection law in
`corpus/`, and `"(žalb.*(oglasnoj|objav))|(oglasnoj.*žalb)"` over all cantonal acts. The article of each hit and the act's
article on appeals were read in full, with ZUP čl. 1, 2, 54, 85, 92, 222, 227, 267, FBiH Zakon o inspekcijama čl. 63, 135–139,
143 and FBiH Zakon o prostornom planiranju čl. 1, 82, 96.

| Canton | Clause | Appeal period | Result |
|---|---|---|---|
| Bosansko-podrinjski | čl. 160 st. 1–2 | 15 days (čl. 163 st. 3) | **BIH-1591** |
| Posavski | čl. 173 st. 2–3 | 15 days (čl. 175 st. 2) | **BIH-1592** |
| Srednjobosanski | Zakon o prostornom uređenju čl. 106 st. 1–2 | 8 days (čl. 103 st. 1) | **BIH-1593** |
| Tuzlanski | čl. 159 st. 1–2 | 8 days (čl. 161 st. 2) | **BIH-1594** |
| Unsko-sanski | čl. 159 st. 1–2 | 8 days (čl. 162 st. 3) | **BIH-1595** |
| Zeničko-dobojski | čl. 164 st. 1–2 | 15 days (čl. 166 st. 2–3) | **BIH-1596** |
| Zapadnohercegovački | Zakon o prostornom uređenju čl. 81 | 8 days | BIH-0818 (MH-218) |
| Sarajevo | čl. 157 | ZUP's 15 days | BIH-0851 (MH-227) |
| Hercegovačko-neretvanski | Zakon o prostornom uređenju čl. 84 | 8 days | BIH-0928 (MH-789) |
| Kanton 10 | none, in either law | – | no twin |

The building laws of SBK, HNK, ŽZH and Kanton 10 have no such clause (SBK Zakon o građenju čl. 71 st. 5 only says who pays for
executing a decision against an unknown investor). In HNK the clause is in the Zakon o prostornom uređenju, not in the
Zakon o gradnji the issue names.

Points read:

- **A special federal law (ZUP čl. 2)?** FBiH Zakon o prostornom planiranju čl. 96 has the same rule for the federal
  inspectors only. The FBiH Zakon o inspekcijama has no rule on delivery to an unknown person: čl. 63 is about carrying out
  the inspection, čl. 135 about delivery by post. So nothing federal covers the cantonal clauses.
- **15-day acts.** An appeal between day 16 and day 30 is late under the canton's law and timely under ZUP. In the 8-day acts
  it is one from day 9 on (day 12 in the findings, before delivery is even deemed made).
- **Execution.** Each clause also starts the time for execution on the day of posting. ZUP čl. 267 st. 4 starts a time limit
  set in the decision when it becomes executory; where an appeal does not suspend the decision, that is on delivery (st. 2 tač. 3).
  But the same paragraph also counts 15 days 'od dana donošenja rješenja' where the decision sets no limit, so this
  half is less clear. It is noted in each finding, which rests on the appeal period; no separate candidate.
- **Posavski čl. 173 st. 3** cites 'aktima iz stavka (1)', but the decision is in st. 2. Read as a slip; a doubt in BIH-1592.
- **SBK čl. 106 st. 2** counts from the posting on the board 'odnosno na građevini'; a doubt in BIH-1593.
- **Known investor of unknown residence.** ZUP čl. 85 st. 2 asks for a temporary representative instead of posting. Left as a
  doubt, as in BIH-0818.
- Lists of police candidates posted on a notice board, with an appeal within some days of the posting (the cantonal police
  laws, for example Sarajevo čl. 57 st. 2), came up in the second search. Their addressees are known applicants, so ZUP čl. 92
  does not govern them; another shape, not examined here.
