import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0523, cross-check (MH-569)

Second formalization, written without reading `BihLaw.Findings.Bih0523`, the finding's explanation, its
`FINDINGS.md` entry or the certifying PR (docs/method.md, "Cross-check"). Written from the claim in MH-569
and the text in `corpus/rs/zakon-o-premjeru-i-katastru-republike-srpske/` (6/12 with 110/16, 62/18 and 90/23
applied by the project, not an official consolidation; dates from its `meta.json`) and the edit list
`scripts/corpus/amendments/rs-zakon-o-premjeru-i-katastru-republike-srpske.json`.

**The texts** (Zakon o premjeru i katastru Republike Srpske, Službeni glasnik Republike Srpske 6/12, 110/16,
22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23):

* čl. 179a st. 1, inserted by 110/16 čl. 23: "Direktor Uprave donijeće u roku od šest mjeseci od dana
  stupanja na snagu ovog zakona: a) Pravilnik o polaganju stručnog ispita za lica geodetske struke i lica
  poljoprivredne i šumarske struke za poslove katastarskog klasiranja, bonitiranja i komasacionu procjenu
  zemljišta, sa programom o polaganju stručnog ispita iz člana 10. stav 2. ovog zakona i b) Pravilnik o
  sadržaju i načinu vođenja registra cijena nepokretnosti iz člana 118a. ovog zakona." "Uprava" is the
  Republička uprava za geodetske i imovinsko-pravne poslove (čl. 5).
* čl. 179a st. 2: "Do usklađivanja podzakonskih akata sa ovim zakonom primjenjivaće se propisi doneseni na
  osnovu važećeg Zakona, ukoliko nisu u suprotnosti sa ovim zakonom." (interim; no exception of st. 1)
* čl. 118a st. 1, 2 and 7 (inserted by 110/16): "Registar cijena nepokretnosti je registar koji sadrži
  podatke sa tržišta nepokretnosti …", "… osniva, vodi i održava Uprava.", "Direktor donosi pravilnik o
  sadržaju i načinu vođenja registra cijena nepokretnosti."
* čl. 201: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
  Srpske”."

**Dates** (`meta.json`). 6/12 published 26 January 2012, in force on 3 February 2012 (čl. 201:
`Date.addDays 8`); six months end on 3 August 2012 (`periodEnd`). 110/16 published 22 December 2016, in force
on the eighth day (its čl. 24), 30 December 2016 (`dutyStart`), the day čl. 179a and čl. 118a join the act.
The proof holds for any count that ends before that day (`impossible_of_periodEnd`), also any count up to a
year (`defect_any_count_within_year`).

**What complying means.** The director adopts both rulebooks (joined by "i"), each on a day within the period;
a rulebook already adopted on the day the duty arises counts. What is possible: čl. 179a, and the register of
čl. 118a that item b) is about, exist only from 30 December 2016. The witness class: the director on that day
with no rulebook on the register of real-estate prices (`atStart .priceRegister = false`); compliance needs
both items, so that one alone makes the duty impossible, whatever the state of item a)
(`impossibleAt_of_noRegisterRulebook`).

**Scope.** One condition: the addressee is the director of the Uprava. No exception is written.

**Reading.** čl. 179a is an article of the act, so "stupanja na snagu ovog zakona" is the act's entry into
force under čl. 201, as "ovog zakona" in "iz člana 10. stav 2. ovog zakona" and "iz člana 118a. ovog zakona"
in the same paragraph is the act. Read as 110/16's entry into force the duty is meetable
(`amending_law_reading_meetable`, to 30 June 2017). The finding rests on the literal reading.
-/

namespace BihLaw.Findings.Bih0523CrossCheck

open BihLaw

/-- 6/12, published 26 January 2012 (`meta.json`, masthead). -/
def published6_12 : Date := ⟨2012, 1, 26⟩

def inForce6_12 : Date := published6_12.addDays 8

theorem inForce6_12_eq : inForce6_12 = ⟨2012, 2, 3⟩ := by decide

/-- "u roku od šest mjeseci od dana stupanja na snagu ovog zakona": 3 August 2012. -/
def periodEnd : Date := ⟨2012, 8, 3⟩

theorem periodEnd_valid : periodEnd.Valid := by decide

/-- 110/16, published 22 December 2016 (`meta.json`). -/
def published110_16 : Date := ⟨2016, 12, 22⟩

/-- 110/16's entry into force (its čl. 24, eighth day). -/
def dutyStart : Date := published110_16.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2016, 12, 30⟩ := by decide

/-- The two rulebooks of čl. 179a st. 1. -/
inductive Rulebook where
  /-- a) "Pravilnik o polaganju stručnog ispita …" -/
  | exam
  /-- b) "Pravilnik o sadržaju i načinu vođenja registra cijena nepokretnosti iz člana 118a." -/
  | priceRegister
  deriving DecidableEq

structure Situation where
  /-- "Direktor Uprave" -/
  director : Bool
  atStart : Rulebook → Bool

structure Conduct where
  adopts : Rulebook → Bool
  adoptDay : Rulebook → Date

def zpk (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

def ItemDone (p : Date) (s : Situation) (c : Conduct) (r : Rulebook) : Prop :=
  s.atStart r = true ∨ (c.adopts r = true ∧ dutyStart ≤ c.adoptDay r ∧ c.adoptDay r ≤ p)

def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  ∀ r, ItemDone p s c r

/-- čl. 179a st. 1, with the period ending on `p`. One condition: the addressee is the director. -/
def rulebooksDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zpk "čl. 179a st. 1"
    enacted := 20161230
    scope := fun s => s.director = true
    deontic := .duty (CompliantBy p) }

def rulebooksDuty : Norm Situation Conduct := rulebooksDutyBy periodEnd

/-- The witness: the director on 30 December 2016 with neither rulebook. -/
def witness : Situation := { director := true, atStart := fun _ => false }

theorem impossibleAt_of_noRegisterRulebook {p : Date} (hp : p < dutyStart) (s : Situation)
    (hdir : s.director = true) (hno : s.atStart .priceRegister = false) :
    ImpossibleDutyAt (rulebooksDutyBy p) s := by
  refine ⟨⟨hdir, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc .priceRegister with h | ⟨_, h1, h2⟩
  · rw [hno] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (rulebooksDutyBy p) :=
  ⟨witness, impossibleAt_of_noRegisterRulebook hp witness rfl rfl⟩

/-- čl. 179a st. 1 as written is an impossible duty: the period ended on 3 August 2012, the duty arose on
30 December 2016. -/
theorem defect : ImpossibleDuty rulebooksDuty :=
  impossible_of_periodEnd (by rw [dutyStart_eq]; decide)

theorem defect_any_count_within_year {p : Date} (hp : p ≤ inForce6_12.addDays 366) :
    ImpossibleDuty (rulebooksDutyBy p) := by
  apply impossible_of_periodEnd
  have h : inForce6_12.addDays 366 < dutyStart := by rw [inForce6_12_eq, dutyStart_eq]; decide +kernel
  rw [Date.le_def] at hp
  rw [Date.lt_def] at h ⊢
  omega

/-- The reading not taken: six months from 110/16's entry into force, 30 June 2017: meetable. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (rulebooksDutyBy ⟨2017, 6, 30⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2017, 6, 30⟩) rfl
    fun _ _ => ⟨⟨fun _ => true, fun _ => dutyStart⟩,
      fun _ => Or.inr ⟨rfl, Nat.le_refl _,
        show dutyStart ≤ (⟨2017, 6, 30⟩ : Date) by rw [dutyStart_eq]; decide⟩⟩

end BihLaw.Findings.Bih0523CrossCheck
