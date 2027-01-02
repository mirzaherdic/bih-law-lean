import BihLaw.Defeasible

/-!
# BIH-4424: exceptional aid in Kanton 10: the centre grants it with the prior consent of the ministry or of the founder (law čl. 49 st. 2) vs the file always goes to the ministry for consent (instruction čl. 4 st. 4)

Formalized in MH-3759. Law 5/98, 6/23; instruction 3/21, 8/21 (amendments applied in `corpus/`).

Law, in the text of 6/23:
* čl. 49 st. 1: 'Izuzetna novčana pomoć može se odobriti osobi kojoj za podmirenje potrebe iz članka 48. stavka 1. treba osigurati iznos veći od trostrukog
  iznosa osnovice iz članka 20. stavak 1. ovoga Zakona.'
* st. 2: 'O dodjeli izuzetne pomoći odlučuje centar za socijalnu skrb uz prethodnu suglasnost ministarstva ili osnivača.'
* st. 3: up to three of the highest one-off aids, and once in a calendar year.
In 5/98 (čl. 48) the centre had to obtain 'prethodnu suglasnost osnivača' alone: 6/23 added the ministry as an alternative and did not put it in the founder's place.
* čl. 98 st. 2: a centre is founded by the municipality. Čl. 229, 230: the one-off aid is paid by the canton, 'druge pomoći' by the municipality.

Instruction čl. 4 st. 4: 'Zahtjev za ostvarivanje prava na izuzetnu pomoć podnosi se nadležnom centru za socijalnu skrb, odnosno službi nadležnoj za poslove
socijalne skrbi, koji po kompletiranju predmeta i izradi socijalne anamneze spis dostavlja Ministarstvu na suglasnost.'

**Readings.**
* Of the law (`Who`). Taken: `either`, the consent of one of the two is enough, as 'ili' says. `payer`: of whoever pays.
* Of the instruction (`cantonOnly`). Taken: every exceptional aid. Its čl. 4 st. 1 names money 'iz proračuna županije' for the one-off aid alone, before
  'odnosno izuzetnu pomoć'.
* Nothing collides only if **both** other readings hold (`no_collision_if_payer_and_canton_only`); one alone is not enough
  (`conflict_if_canton_only`, `conflict_if_payer`). No words decide on both.

The centre can honour both norms by asking the ministry as well (`both_can_be_kept`): the clash is with the freedom the law gives, a `permission_conflict`.
-/

namespace BihLaw.Findings.Bih4424

open BihLaw

/-- A request for the exceptional aid. -/
structure Situation where
  /-- čl. 49 st. 1: the need is above three times the base -/
  needAboveTriple : Bool
  /-- čl. 49 st. 3: already granted in this calendar year -/
  grantedThisYear : Bool
  /-- the aid is paid from the budget of the canton; if not, from that of the founding municipality -/
  paidByCanton : Bool

structure Conduct where
  granted : Bool
  /-- čl. 49 st. 3: at most three of the highest one-off aids -/
  withinLimit : Bool
  founderConsents : Bool
  ministryConsents : Bool
  /-- the file was sent to the ministry for consent -/
  sentToMinistry : Bool

/-- Whose consent čl. 49 st. 2 asks for. -/
inductive Who where
  | either
  | payer

def law (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi"
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article }

def instruction (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw, act := "Naputak za primjenu Zakona o socijalnoj skrbi"
    gazette := "Narodne novine Hercegbosanske županije 3/21, 8/21", article }

def Consent (w : Who) (s : Situation) (c : Conduct) : Prop :=
  match w with
  | .either => c.ministryConsents = true ∨ c.founderConsents = true
  | .payer => if s.paidByCanton = true then c.ministryConsents = true else c.founderConsents = true

/-- Law čl. 49 st. 1 to 3 (quoted above). -/
def centreDecides (w : Who) : Norm Situation Conduct :=
  { source := law "čl. 49 st. 2", enacted := 20230802
    scope := fun s => s.needAboveTriple = true ∧ s.grantedThisYear = false
    deontic := .permission fun s c => c.granted = true ∧ c.withinLimit = true ∧ Consent w s c }

/-- Instruction čl. 4 st. 4 (quoted above): no exceptional aid is granted unless the file went to the ministry. What the exceptional aid is, the law says. -/
def fileToMinistry (cantonOnly : Bool) : Norm Situation Conduct :=
  { source := instruction "čl. 4 st. 4", enacted := 20210430
    scope := fun s => s.needAboveTriple = true ∧ (cantonOnly = true → s.paidByCanton = true)
    deontic := .duty fun _ c => c.granted = true → c.sentToMinistry = true }

/-- A family after a fire needs more than three times the base; `canton` says who pays. -/
def afterFire (canton : Bool) : Situation := { needAboveTriple := true, grantedThisYear := false, paidByCanton := canton }

/-- The centre grants the aid with the founding municipality's consent and does not ask the ministry. -/
def withFounder : Conduct :=
  { granted := true, withinLimit := true, founderConsents := true, ministryConsents := false, sentToMinistry := false }

theorem unsettled (w : Who) (b : Bool) :
    ¬ Settled (centreDecides w) (fileToMinistry b) ∧ ¬ Settled (fileToMinistry b) (centreDecides w) :=
  unsettled_of_rank_ne (by show Rank.law ≠ Rank.bylaw; decide) (fun h => h) (fun h => h)

/-- The municipality that founded the centre pays the aid and has consented. The law lets the centre grant it; the instruction asks that the file go to the ministry
for consent first. A bylaw against its law: no rule reconciles them. -/
theorem conflict : GenuineConflict (centreDecides .either) (fileToMinistry false) :=
  ⟨afterFire false, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Bool.noConfusion h⟩,
    withFounder, ⟨rfl, rfl, Or.inr rfl⟩, fun h => Bool.noConfusion (h rfl)⟩, unsettled _ _⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails (centreDecides .either) (fileToMinistry false) (afterFire false) :=
  (superior_beats_posterior (a := centreDecides .either) (b := fileToMinistry false) (s := afterFire false) rfl
    (by show Rank.Above .law .bylaw; decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩) (Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Bool.noConfusion h⟩)).2

/-! ## Controls -/

/-- If the instruction means only aid from the canton's budget, the law's 'ili' still lets the founder's consent do there. -/
theorem conflict_if_canton_only : GenuineConflict (centreDecides .either) (fileToMinistry true) :=
  ⟨afterFire true, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => rfl⟩,
    withFounder, ⟨rfl, rfl, Or.inr rfl⟩, fun h => Bool.noConfusion (h rfl)⟩, unsettled _ _⟩

/-- If the law means the consent of whoever pays, the instruction still sends the municipality's own aid to the ministry. -/
theorem conflict_if_payer : GenuineConflict (centreDecides .payer) (fileToMinistry false) :=
  ⟨afterFire false, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Bool.noConfusion h⟩,
    withFounder, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion (h rfl)⟩, unsettled _ _⟩

/-- If both hold, the law and the instruction ask for the same: a consent of the ministry presupposes that it got the file (`sent`). -/
theorem no_collision_if_payer_and_canton_only (s : Situation) (sent : ∀ c : Conduct, c.ministryConsents = true → c.sentToMinistry = true) :
    ¬ Collide (centreDecides .payer) (fileToMinistry true) s := by
  intro ⟨_, hb, c, ⟨_, _, hc⟩, hn⟩
  have hp : s.paidByCanton = true := hb.1.2 rfl
  simp only [Consent, hp, if_true] at hc
  exact hn fun _ => sent c hc

/-- The centre can keep both norms by asking the ministry as well. -/
theorem both_can_be_kept : ∃ c : Conduct, c.granted = true ∧ c.withinLimit = true ∧ Consent .either (afterFire false) c ∧ c.sentToMinistry = true :=
  ⟨{ withFounder with ministryConsents := true, sentToMinistry := true }, rfl, rfl, Or.inr rfl, rfl⟩

end BihLaw.Findings.Bih4424
