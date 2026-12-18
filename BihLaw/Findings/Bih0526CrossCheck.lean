import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0526, cross-check (MH-570)

Second formalization, written without reading `BihLaw.Findings.Bih0526` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-570 and the text in
`corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20, 55/23 and 59/26 applied by the
project, not an official consolidation; `meta.json`, edit list `scripts/corpus/amendments/rs-zakon-o-srednjem-obrazovanju-i-vaspitanju.json`).

**The texts** (Zakon o srednjem obrazovanju i vaspitanju, Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23,
59/26):

* čl. 173a as inserted by 59/26 čl. 5 "Poslije člana 173." (the first of the two articles numbered 173a in
  `articles.jsonl`; 92/20 čl. 26 had already inserted a čl. 173a, kept as published), in "GLAVA XVIII - PRELAZNE I
  ZAVRŠNE ODREDBE" of the act: "U roku do 30 dana od dana stupanja na snagu ovog zakona ministar će uskladiti
  podzakonske akte sa odredbama ovog zakona." Conditions: the addressee (the minister) and the object (a bylaw under
  this act). No exception is written.
* čl. 176a, inserted by 59/26 čl. 6: "U roku do 30 dana od dana stupanja na snagu ovog zakona škole su dužne uskladiti
  svoje opšte akte sa odredbama ovog zakona." The same shape, for schools and their general acts (`defect_176a`).
* What 59/26 changed (so what a bylaw or general act may still state on the day the duty arises): čl. 111 st. 2
  ("Pripravnički staž traje šest mjeseci.", formerly "godinu dana") and st. 4; čl. 112 st. 7 ("… u iznosu od 30% do 60%
  najniže plate nakon oporezivanja …", formerly 80%), st. 9 (20%, formerly 40%) and st. 10 (5% and 3%); čl. 104 st. 7.
  čl. 112 st. 17: "Pripravnik-nastavnik, pripravnik-stručni saradnik i pripravnik-sekretar polažu stručni ispit u
  skladu sa Pravilnikom o polaganju stručnog ispita u srednjoj školi, koji donosi ministar." (a bylaw of the minister
  under the act).
* čl. 179: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske“."

**Dates.** 41/18 published 16 May 2018 (act list of Službeni glasnik Republike Srpske 41/2018, `gazette_toc.py`, checked
again in MH-570); in force on 24 May 2018 (čl. 179, `Date.addDays 8`); 30 days from that day end on 23 June 2018
(`periodEnd`, counted by hand, the day of entry into force not counted; counting it, 22 June, changes nothing:
`impossible_of_periodEnd`). 59/26 published 26 June 2026 (meta.json notes), in force on the eighth day (its čl. 7):
4 July 2026 (`dutyStart`).

**What complying means.** The minister brings the bylaw into line with the act (`aligns`) on a day not later than the
period's end. What the legal order makes possible: the duty governs only from 4 July 2026; a bylaw that on that day still
states what 59/26 changed (`notAlignedAtStart`, the claim's situation) can be brought into line only on that day or
later. (Before 4 July 2026 a bylaw saying "šest mjeseci" or "30% do 60%" would have departed from the law then in force.)

**Reading.** The 59/26 čl. 173a and čl. 176a are articles *of the act* (59/26 inserts them into the act's chapter XVIII,
next to čl. 173–179 of 41/18, which use "ovog zakona" for the act of 2018: čl. 177, 178, 179). So "stupanja na snagu ovog
zakona" is the act's entry into force under čl. 179. The corpus note in `meta.json` reads them as meaning 59/26; read so,
the duty is meetable (`amending_law_reading_meetable`), and the legislator very likely meant that.
-/

namespace BihLaw.Findings.Bih0526CrossCheck

open BihLaw

/-- 41/18, published 16 May 2018 (act list of Službeni glasnik Republike Srpske 41/2018). -/
def published41_18 : Date := ⟨2018, 5, 16⟩

/-- The act's entry into force (čl. 179). -/
def inForce41_18 : Date := published41_18.addDays 8

theorem inForce41_18_eq : inForce41_18 = ⟨2018, 5, 24⟩ := by decide

/-- 30 days from 24 May 2018 (counted by hand: 7 days left in May, 23 in June). -/
def periodEnd : Date := ⟨2018, 6, 23⟩

/-- 59/26, published 26 June 2026 (meta.json notes). -/
def published59_26 : Date := ⟨2026, 6, 26⟩

/-- 59/26 in force on the eighth day (its čl. 7): čl. 173a (59/26) and čl. 176a govern from this day. -/
def dutyStart : Date := published59_26.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2026, 7, 4⟩ := by decide

/-- Who is addressed. -/
inductive Addressee where
  | minister
  | school
  | other
  deriving DecidableEq

/-- An addressee and one of its acts on the day 59/26 enters into force. -/
structure Situation where
  addressee : Addressee
  /-- the act is a bylaw under this act (for the minister) or a general act of the school (for a school) -/
  ownActUnderLaw : Bool
  /-- on 4 July 2026 the act still states something 59/26 changed (čl. 104 st. 7, 111 st. 2 and 4, 112 st. 7, 9, 10) -/
  notAlignedAtStart : Bool

/-- Bringing the act into line on a day. -/
structure Conduct where
  aligns : Bool
  day : Date

def zsov (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26",
    article }

/-- Complying with a period ending on `p`: the act is brought into line on a day up to `p`; one not in line when the duty
arose is brought into line on the duty's first day or later. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  c.aligns = true ∧ c.day ≤ p ∧ (s.notAlignedAtStart = true → dutyStart ≤ c.day)

/-- "U roku do 30 dana od dana stupanja na snagu ovog zakona ministar će uskladiti podzakonske akte sa odredbama ovog
zakona." (čl. 173a, 59/26), or with `a = .school`, "… škole su dužne uskladiti svoje opšte akte sa odredbama ovog
zakona." (čl. 176a). Conditions: the addressee, and an act of its own of the kind named. No exception. -/
def dutyBy (article : String) (a : Addressee) (p : Date) : Norm Situation Conduct :=
  { source := zsov article
    scope := fun s => s.addressee = a ∧ s.ownActUnderLaw = true
    deontic := .duty (CompliantBy p) }

/-- čl. 173a (59/26) as written: 30 days from 24 May 2018. -/
def duty : Norm Situation Conduct := dutyBy "čl. 173a (59/26 čl. 5)" .minister periodEnd

/-- The witness: the minister on 4 July 2026 with the Pravilnik o polaganju stručnog ispita u srednjoj školi (čl. 112
st. 17) still stating the fee 59/26 changed. -/
def witness : Situation := { addressee := .minister, ownActUnderLaw := true, notAlignedAtStart := true }

theorem impossibleAt {art : String} {a : Addressee} {p : Date} (hp : p < dutyStart) (s : Situation)
    (ha : s.addressee = a) (ho : s.ownActUnderLaw = true) (hn : s.notAlignedAtStart = true) :
    ImpossibleDutyAt (dutyBy art a p) s := by
  refine ⟨⟨⟨ha, ho⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  have h3 := h2 hn
  rw [Date.le_def] at h1 h3
  rw [Date.lt_def] at hp
  omega

/-- Any period ending before 4 July 2026 makes the duty impossible. -/
theorem impossible_of_periodEnd {art : String} {a : Addressee} {p : Date} (hp : p < dutyStart) :
    ImpossibleDuty (dutyBy art a p) :=
  ⟨{ addressee := a, ownActUnderLaw := true, notAlignedAtStart := true }, impossibleAt hp _ rfl rfl rfl⟩

/-- čl. 173a (59/26) as written is an impossible duty: the 30 days ended on 23 June 2018, the duty arose on 4 July 2026. -/
theorem defect : ImpossibleDuty duty :=
  ⟨witness, impossibleAt (by decide) witness rfl rfl rfl⟩

/-- čl. 176a (schools' general acts), the same words. -/
theorem defect_176a : ImpossibleDuty (dutyBy "čl. 176a" .school periodEnd) :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: 30 days from 59/26's entry into force, 3 August 2026. -/
theorem amending_law_reading_meetable :
    ¬ ImpossibleDuty (dutyBy "čl. 173a (59/26 čl. 5)" .minister ⟨2026, 8, 3⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2026, 8, 3⟩) rfl
    fun _ _ => ⟨⟨true, ⟨2026, 8, 3⟩⟩, rfl, Nat.le_refl _, fun _ => by decide⟩

end BihLaw.Findings.Bih0526CrossCheck
