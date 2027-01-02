import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2447: the daily break of a BPK police officer: outside working time (KU čl. 13 st. 2, 12 st. 3) vs inside the 40 hours of the week (ZPS čl. 109 st. 2)

Formalized in MH-1839.

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 2/26; "KU"), in force from 4. 2. 2026, applied from 1. 2. 2026 to 31. 12. 2026 and at most 90 days more (čl. 71, 73):
* čl. 12 st. 3: 'Sedmično radno vrijeme uposlenika je 40 sati.' St. 4: five working days, Monday to Friday, except where the work is organised in shifts or rotation.
* čl. 13 st. 1: a break of 30 minutes each working day. St. 2: 'Odmor u toku rada ne ulazi u radno vrijeme.' 'Uposlenici' are police officers too (čl. 1).

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka,
2/21 – ispravka, 11/21; amendments applied in `corpus/`, not an official consolidation; "ZPS"), čl. 109 st. 2: 'Sedmično radno vrijeme policijskog službenika u pravilu se raspoređuje na pet radnih dana i traje 40 sati, što uključuje odmor u toku radnog dana i sedmice
propisan Zakonom o radu.'

FBiH Zakon o radu (Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24) čl. 44 st. 3: 'Vrijeme odmora iz st. 1. i 2. ovog člana ne uračunava se u radno vrijeme.'

Reading the proof rests on: the 40 hours of ZPS čl. 109 st. 2 contain the daily break.
* For it: 'traje 40 sati, što uključuje odmor u toku radnog dana' says so. 'Propisan Zakonom o radu' tells which break is meant. The federal police law has the same clause without
  the weekly rest (Zakon o policijskim službenicima Federacije Bosne i Hercegovine čl. 98 st. 1: '40 sati sedmično, što uključuje odmor u toku radnog dana propisan važećim zakonima').
  Čl. 44 st. 3 of the Zakon o radu applies to police officers only where ZPS does not provide otherwise (ZPS čl. 108).
* Against it: 'i sedmice' cannot be taken so, since a weekly rest of at least 24 hours (Zakon o radu čl. 46) does not fit into 40 hours of work; and 'propisan Zakonom o radu' may bring in
  that law's whole rule, čl. 44 st. 3 included. Then the two texts agree (`no_collision_if_labour_law_rule`).
The text does not exclude the second reading; the finding keeps the doubt.

Modelling choices.
* Situation: an ordinary week of a police officer in full-time work from Monday to Friday, without shifts, rotation, overtime or a schedule of the commissioner's own (ZPS čl. 109 st. 4),
  by the minutes of break taken in it. These limits are in the situation type, so they bind both norms alike.
* Conduct: the minutes from arrival to departure, added up over the week, that make the full week.

Priority (`docs/method/conflicts.md`, "A collective agreement against a law").
* An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1): it stands below the law.
* ZPS čl. 108: 'Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori … primjenjuju se na policijskog službenika ukoliko nije drugačije
  određeno ovim Zakonom.' It names the law's rule as the one to apply and leaves the lower rule in the text as one that collides. Read as an exception that takes the
  case out of the agreement, nothing collides (`not_genuine_if_excluded`).
* KU čl. 3 st. 2 (the most favourable right) stands in the lower act. It settles nothing against a law that gives less; here the law gives more, and the agreement itself gives way
  (`not_genuine`, added in MH-2274).
-/

namespace BihLaw.Findings.Bih2447

open BihLaw

/-- An ordinary week of full-time work, Monday to Friday. -/
structure Week where
  /-- minutes of 'odmor u toku radnog dana' in the week -/
  breakMinutes : Nat
  deriving DecidableEq, Repr

/-- 40 hours, in minutes. -/
def fortyHours : Nat := 40 * 60

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

def zpsSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- KU čl. 12 st. 3 with čl. 13 st. 2 (quoted above): 40 hours of working time, breaks not counted.

Conditions: those of the situation type. Compliant: presence of 40 hours and the breaks on top. -/
def agreement : Norm Week Nat :=
  { source := kuSource "čl. 13 st. 2"
    enacted := 20260204
    scope := fun _ => True
    deontic := .duty fun w c => c = fortyHours + w.breakMinutes }

/-- ZPS čl. 109 st. 2 (quoted above): 40 hours, the breaks included.

Conditions: those of the situation type. Compliant: presence of 40 hours. -/
def law : Norm Week Nat :=
  { source := zpsSource "čl. 109 st. 2"
    enacted := 20191113
    scope := fun _ => True
    deontic := .duty fun _ c => c = fortyHours }

/-- Five days with the 30 minutes of KU čl. 13 st. 1. -/
def witness : Week := { breakMinutes := 5 * 30 }

/-- Wherever a break is taken, the two full weeks differ. -/
theorem collide_of_break (w : Week) (h : 0 < w.breakMinutes) : Collide agreement law w := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h₁, h₂⟩
  have h₁' : c = fortyHours + w.breakMinutes := h₁
  have h₂' : c = fortyHours := h₂
  omega

/-- A week of five days with a break of 30 minutes each: by the law the full week is 40 hours from arrival to departure, by the agreement 42 and a half. One schedule is set.
The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_break witness (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: without a break the two weeks are the same. -/
theorem no_collision_without_break : ¬ Collide agreement law ⟨0⟩ := fun h => h.2.2 fortyHours ⟨rfl, rfl⟩

/-- Control, the other reading: 'propisan Zakonom o radu' brings in čl. 44 st. 3 of that law, so the break is not counted here either. -/
def lawByLabourLaw : Norm Week Nat :=
  { law with deontic := .duty fun w c => c = fortyHours + w.breakMinutes }

theorem no_collision_if_labour_law_rule (w : Week) : ¬ Collide agreement lawByLabourLaw w := fun h => h.2.2 _ ⟨rfl, rfl⟩

/-- Control, the other reading of ZPS čl. 108: it takes what the law regulates out of the agreement. -/
def agreementExcluded : Norm Week Nat :=
  { agreement with exceptions := [{ source := zpsSource "čl. 108", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

/-- Added in MH-2274, after the cross-check. KU čl. 3 st. 2: 'Ako je neko pravo iz radnog odnosa različito uređeno drugim propisima … za uposlenike se primjenjuje najpovoljnije
pravo.' The agreement itself gives way where the law asks for a shorter presence. -/
def agreementMostFavourable : Norm Week Nat :=
  { agreement with exceptions := [{ source := kuSource "čl. 3 st. 2", holds := fun w => fortyHours < fortyHours + w.breakMinutes }] }

/-- With a break the law is always the more favourable, and without one the two weeks are the same: no conflict. The finding is rejected on this. -/
theorem not_genuine : ¬ GenuineConflict agreementMostFavourable law := by
  intro ⟨w, ⟨⟨_, he⟩, _, hc⟩, _⟩
  have h : ¬ fortyHours < fortyHours + w.breakMinutes := he _ (List.mem_singleton.2 rfl)
  exact hc fortyHours ⟨by show fortyHours = fortyHours + w.breakMinutes; omega, rfl⟩

end BihLaw.Findings.Bih2447
