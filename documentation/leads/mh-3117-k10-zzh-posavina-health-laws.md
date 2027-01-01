# Leads: health laws of Kanton 10, West Herzegovina and Posavina, techniques left open (MH-3117)

Date: 2027-01-01. Read whole for this issue, from `corpus/`: the Kanton 10 health care law (11/05, 10/22), the FBiH law on records in
health care (37/12) and the Posavina Pravilnik 7/04 on work outside full time. Read in part: the health care and pharmacy laws of
Županija Zapadnohercegovačka (ŽZH; 3/13 to 19/22 and 6/21), the Posavina health care law (6/03 to 7/26), the FBiH patients' rights law
40/10 (čl. 1–5, 25–41) and FBiH 46/10 čl. 39, 66, 67, 138, 154, 181, 204–210. The full comparisons with FBiH 46/10 and 40/10 (pharmacy)
were done in MH-214, MH-232, MH-541 and MH-803. Record: `documentation/screening/mh-3117.json`.

The ledger showed nothing open for the other five Posavina bylaws, so they were not searched again. Amendment regression is MH-3119's.

## Recorded

| Id | Pair |
|---|---|
| BIH-4047 | ŽZH health law čl. 116 st. 5 / 37/12 čl. 63 st. 5, patients' law čl. 28 st. 4: patient data for the chamber |
| BIH-4048 | Posavina health law čl. 72a st. 4 / the same |
| BIH-4049 | ŽZH pharmacy law čl. 47 st. 3 / 37/12 čl. 6 st. 2: form of the medicines record |

FBiH 46/10 čl. 138 st. 5 and FBiH pharmacy law čl. 48 st. 3 have the same words as the cantonal texts. Those pairs lie within federal law
and belong to MH-2857.

## 37/12 against the cantonal laws, dropped

| Cantonal text | 37/12 | Why no pair |
|---|---|---|
| Kanton 10 čl. 32: secrecy, no exception named | čl. 63 st. 5 | a duty that names no exception does not forbid release by consent |
| Fines: Kanton 10 čl. 129, Posavina čl. 123, ŽZH čl. 198, ŽZH pharmacy čl. 62 | čl. 70 | the ranges are equal or overlap, so one fine fits both |
| Appeals against the cantonal inspector: ŽZH čl. 172, Posavina čl. 108c | čl. 68 st. 1 | recorded: BIH-0800, BIH-0461 |
| ŽZH pharmacy čl. 50 st. 2: narcotics book by hand | čl. 29 | left to the pharmacy law, which says the same |
| ŽZH čl. 117: documentation | čl. 43 | compatible; the rulebook is the federal minister's in both |
| Reports: Kanton 10 čl. 99, Posavina čl. 94, Pravilnik 7/04 čl. 11 | čl. 6 | they refer to the rules on records |

None of the cantonal laws sets a period for keeping the documentation.

## Kanton 10 law, the rest of the act

- **Dead rule.** Every condition and reference read. Čl. 72 st. 6 points to the conditions of st. 2, which can hold during on-call duty. The
  offences of čl. 127–131 can all be committed. Čl. 138, 139 and 140 st. 1 are spent, not dead: their time has passed.
- **Impossible duty.** Every duty with a time read. Čl. 120 (burial 24 to 48 hours) has the inspector's permit as its exception; the notices of
  60 days in čl. 43 st. 9 and 45 st. 2 are for a mandate that runs out, not one cut short. The six months of 10/22 čl. 6 stand in the
  amending law only.
- **Definitions.** `definitions.py`: one definition (čl. 57 st. 2), seven short names, no circle, no term defined twice. The descriptions in
  čl. 1, 2, 6, 19, 23, 52–71, 75, 77, 78 and 87 give each term one meaning.
- **Gap.** Against the express domain of čl. 1. Dentists without a chamber (čl. 80, 123) and costs of an autopsy after a death in an
  institution (čl. 121 st. 3, 4) are outside any domain the act says it settles.
- **Čl. 88, age of exactly 35.** St. 1 lets workers 'mlađi od 35 godina' specialise, st. 2, as an exception, those who have 'više od 35 godina
  života'. MH-232 wrote that each age stands in one provision. That is not so for a person on the day of turning 35, whom neither names.
  Not recorded: on the exact reading the case is one day, and a permission that leaves it out settles nothing for it. If st. 2 meant completed
  years, the whole year would be open. FBiH 46/10 čl. 154 has no age limit.
- **Temporal scope.** `reading_leads.py`: čl. 135–141 and six deadlines counted from an event, none amended. 10/22 replaced no rule that
  another still states for the same case.
- **Joint compliance.** Composition rules stand in čl. 43 and 51 only (unsupported in MH-232). Čl. 20 and 48 set no number.
- Also dropped: čl. 90 st. 1 and 4 (citizenship, a special rule), čl. 90 and 97 (a contract is not employment), čl. 53 and 94, čl. 62 st. 3.

## The other open techniques

- **ŽZH laws, finite case.** `triage.py` names only provisions MH-214 already handled. The condensed text of both laws was read for others: the
  rest gives one rule per category.
- **ŽZH laws, joint compliance.** A search for numbers, shares and majorities of members finds čl. 59, 68, 72 and 74 (MH-214). Čl. 66, 70 and
  73 ask for equal representation without a number, and čl. 153 caps hours at a third. The pharmacy law has no composition rule.
- **Posavina law, joint compliance.** The same search finds čl. 8 and 40 (MH-160, MH-538). Čl. 7 st. 4 and 8 st. 7 are budget floors of 5 %
  with no rival share.
- **Pravilnik 7/04.** Outside čl. 1 and 2 (`zp-rizv-2`) there is no second category or threshold. Čl. 3, 4 and 8 add approvals that all apply;
  čl. 9 is spent; the other numbers are deadlines.
