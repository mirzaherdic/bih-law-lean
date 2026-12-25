# Norm conventions: catering (ugostiteljska djelatnost)

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Catering laws (MH-2075, the FBiH Zakon o ugostiteljskoj djelatnosti 32/09 and that of Hercegovačko-neretvanski kanton 12/17). The norms are written in
  `scripts/corpus/catering_norms_fbih.txt` and `catering_norms_hnk.txt`, in the same words where the two laws say the same; change them there and run
  `scripts/corpus/catering_norms.py`, never `norms.jsonl` by hand.
  Addressees: `caterer (ugostitelj)`, `competent municipal or city administrative body (nadležni organ)`, `Federal Ministry of Environment and Tourism (Ministarstvo)` and
  `cantonal Ministry of Trade, Tourism and Environmental Protection (Ministarstvo)` with their ministers (both laws print only 'Ministarstvo' and 'ministar'), `inspector (inspektor)`,
  `natural person in a household (fizičko lice u domaćinstvu)`, `holder or member of a family farm (…)`, `member of a rural household (…)`, `members of the household (…)`,
  `legal person (pravno lice)`, `responsible person in the legal person (odgovorno lice)`, `natural person (fizičko lice)`, `party` (appeals).
- Duties and fines in catering laws (MH-2075): the duty stands in its own article and has no fine; **the fine is only on the penal article's norm**, whose `refs` name the duty. One norm per item for the legal
  person, one per paragraph for the responsible and for the natural person ('commit the misdemeanours of st. 1'). An item that lists several omissions is one norm that names them all, joined as printed ('or', 'and'). An item
  of a duty list with several duties or terms (the bill, the complaints book) has one norm for each.
- Rulings in catering laws (MH-2075): 'Ako nadležni organ ne donese rješenje u roku …, rad može početi' is a `permission` for the caterer (silence and the building's use permit are its conditions) and an `obligation` to give notice.
  Each ground on which a ruling ends is a `definition` of that ruling. The contents of an application are an `obligation`, those of a ruling a `definition`, one norm naming every item.
- Value keys of catering laws (MH-2075), besides deadlines and fines: `rooms_max`, `beds_max`, `accommodation_units_max`, `guests_max` (at one time), `camp_guests_max` (HNK čl. 50, where the same item limits rooms and camp), `stars_min`, `stars_max`,
  `qualification_level_min`, `age_under`, `imprisonment_over_months`, `distance_m_min`, `period_months_max`, `period_years`, `ban_max_months`, `days_after_certification`, `days_after_publication`, `hour_from`, `hour_to`,
  `latest_date`, `forward_deadline_days` and `answer_deadline_days` (HNK čl. 64 st. 1 i), two terms in one item).
