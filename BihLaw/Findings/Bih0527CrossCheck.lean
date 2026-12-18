import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0527, cross-check (MH-570)

Second formalization, written without reading `BihLaw.Findings.Bih0527` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-570 and the text in
`corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20, 55/23 and 59/26 applied by the
project, not an official consolidation; `meta.json`, edit list `scripts/corpus/amendments/rs-zakon-o-srednjem-obrazovanju-i-vaspitanju.json`).

**The texts** (Zakon o srednjem obrazovanju i vaspitanju, Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23,
59/26):

* čl. 173a as inserted by 92/20 čl. 26 (the second of the two articles numbered 173a in `articles.jsonl`; its t. 2
  replaced by 55/23 čl. 48), in "GLAVA XVIII - PRELAZNE I ZAVRŠNE ODREDBE" of the act: "Ministar će u roku od šest
  mjeseci od dana stupanja na snagu ovog zakona donijeti: … 3) Pravilnik o postupku za dodjeljivanje Svetosavske nagrade
  (član 119a. stav 11), …". Conditions: the addressee (the minister) and a rulebook the article lists. No exception is
  written.
* čl. 119a, inserted by 92/20 čl. 17 (the Svetosavska nagrada; st. 12 since 55/23 čl. 34 renumbered it, formerly
  st. 11): "Ministar donosi Pravilnik o postupku za dodjeljivanje Svetosavske nagrade." The award and the power to make
  the rulebook exist only from 92/20.
* čl. 179: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske“."

**Dates.** 41/18 published 16 May 2018 (act list of Službeni glasnik Republike Srpske 41/2018, `gazette_toc.py`, checked
again in MH-570); in force on 24 May 2018 (čl. 179, `Date.addDays 8`); six months from that day end on 24 November 2018
(`periodEnd`, counted by hand as the same day six months later; any end before the duty arose gives the same,
`impossible_of_periodEnd`). 92/20 published 18 September 2020 (act list of 92/2020, `gazette_toc.py`, checked again in
MH-570; meta.json notes), in force on the eighth day (its čl. 27): 26 September 2020 (`dutyStart`).

**What complying means.** The minister adopts the rulebook (`adopts`) on a day not later than the period's end. What the
legal order makes possible: the duty governs only from 26 September 2020; a rulebook not adopted on that day
(`notAdoptedAtStart`, the claim's situation, true of every case since čl. 119a st. 12, its basis, came with 92/20) can
be adopted only on that day or later.

**Reading.** The 92/20 čl. 173a is an article *of the act* (92/20 inserts it into the act's chapter XVIII next to
čl. 173 of 41/18, whose "u roku od godinu dana od dana stupanja na snagu ovog zakona" is the act of 2018, and its items
cite the act's own articles, "član 119a. stav 11"). So "stupanja na snagu ovog zakona" is the act's entry into force under
čl. 179. Read as the entry into force of 92/20 the duty is meetable (`amending_law_reading_meetable`); the legislator very
likely meant that.
-/

namespace BihLaw.Findings.Bih0527CrossCheck

open BihLaw

/-- 41/18, published 16 May 2018 (act list of Službeni glasnik Republike Srpske 41/2018). -/
def published41_18 : Date := ⟨2018, 5, 16⟩

/-- The act's entry into force (čl. 179). -/
def inForce41_18 : Date := published41_18.addDays 8

theorem inForce41_18_eq : inForce41_18 = ⟨2018, 5, 24⟩ := by decide

/-- Six months from 24 May 2018. -/
def periodEnd : Date := ⟨2018, 11, 24⟩

/-- 92/20, published 18 September 2020 (act list of Službeni glasnik Republike Srpske 92/2020). -/
def published92_20 : Date := ⟨2020, 9, 18⟩

/-- 92/20 in force on the eighth day (its čl. 27): čl. 173a (92/20) governs from this day. -/
def dutyStart : Date := published92_20.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2020, 9, 26⟩ := by decide

/-- Who is addressed. -/
inductive Addressee where
  | minister
  | other
  deriving DecidableEq

/-- An addressee and one rulebook on the day 92/20 enters into force. -/
structure Situation where
  addressee : Addressee
  /-- the rulebook is one čl. 173a (92/20) lists, here t. 3 (the Svetosavska nagrada) -/
  listedRulebook : Bool
  /-- the rulebook is not adopted on 26 September 2020 -/
  notAdoptedAtStart : Bool

/-- Adopting the rulebook on a day. -/
structure Conduct where
  adopts : Bool
  day : Date

def zsov (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26",
    article }

/-- Complying with a period ending on `p`: the rulebook is adopted on a day up to `p`; one not adopted when the duty arose
is adopted on the duty's first day or later. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  c.adopts = true ∧ c.day ≤ p ∧ (s.notAdoptedAtStart = true → dutyStart ≤ c.day)

/-- čl. 173a (92/20) with a period ending on `p`: "Ministar će u roku od šest mjeseci od dana stupanja na snagu ovog
zakona donijeti: … 3) Pravilnik o postupku za dodjeljivanje Svetosavske nagrade (član 119a. stav 11), …". Conditions:
the minister, a listed rulebook. No exception. -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  { source := zsov "čl. 173a (92/20 čl. 26) t. 3"
    scope := fun s => s.addressee = .minister ∧ s.listedRulebook = true
    deontic := .duty (CompliantBy p) }

/-- čl. 173a (92/20) as written: six months from 24 May 2018. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- The witness: the minister on 26 September 2020 with no rulebook on the Svetosavska nagrada. -/
def witness : Situation := { addressee := .minister, listedRulebook := true, notAdoptedAtStart := true }

theorem impossibleAt {p : Date} (hp : p < dutyStart) (s : Situation) (ha : s.addressee = .minister)
    (hl : s.listedRulebook = true) (hn : s.notAdoptedAtStart = true) : ImpossibleDutyAt (dutyBy p) s := by
  refine ⟨⟨⟨ha, hl⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  have h3 := h2 hn
  rw [Date.le_def] at h1 h3
  rw [Date.lt_def] at hp
  omega

/-- Any period ending before 26 September 2020 makes the duty impossible. -/
theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (dutyBy p) :=
  ⟨witness, impossibleAt hp witness rfl rfl rfl⟩

/-- čl. 173a (92/20) as written is an impossible duty: the six months ended on 24 November 2018, the duty arose on
26 September 2020. -/
theorem defect : ImpossibleDuty duty :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: six months from 92/20's entry into force, 26 March 2021. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy ⟨2021, 3, 26⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2021, 3, 26⟩) rfl
    fun _ _ => ⟨⟨true, ⟨2021, 3, 26⟩⟩, rfl, Nat.le_refl _, fun _ => by decide⟩

end BihLaw.Findings.Bih0527CrossCheck
