import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0169, cross-check (MH-436)

Second formalization, written without reading `BihLaw.Findings.Bih0169` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-zdravstvenoj-zastiti/`.

**The act.** Zakon o zdravstvenoj zaštiti (Službeni glasnik Republike Srpske 57/22, 62/25, 59/26; no
official consolidated text, the corpus applies both amending laws). Both provisions are in the text as
62/25 left them: 62/25 čl. 8 replaced čl. 58 st. 6, and 62/25 čl. 70 changed čl. 224 st. 1 ("u
zdravstvenim ustanovama" → "u domu zdravlja") and deleted its st. 3, keeping the date.

* čl. 58 st. 2: "Tim porodične medicine vodi doktor medicine specijalista porodične medicine."
* čl. 58 st. 6: "Izuzetno od stava 2. ovog člana, tim porodične medicine može voditi i doktor medicine
  i doktor medicine specijalista druge grane medicine u skladu sa aktom o unutrašnjoj organizaciji i
  sistematizaciji radnih mjesta u domu zdravlja." No time limit.
* čl. 224 st. 1 (GLAVA XIX, transitional and final provisions): "Do potpunog sprovođenja modela
  porodične medicine na području Republike, poslove u timu porodične medicine u domu zdravlja mogu
  obavljati doktori medicine najkasnije do 31. decembra 2030. godine."
* čl. 224 st. 2: "Doktori medicine iz stava 1. ovog člana obavezni su da završe specijalizaciju iz
  porodične medicine najkasnije do 31. decembra 2030. godine."
* No other article of the act speaks of who may work in or lead a family medicine team (čl. 35, 37,
  73, 151, 163 name the team but not its staff).

**The collision.** On 15 January 2031 a doctor of medicine without a specialization leads a family
medicine team in a dom zdravlja, as the dom zdravlja's act on internal organisation and
systematisation of posts provides. Čl. 58 st. 6 allows it; čl. 224 st. 1, read *a contrario*, forbids
doctors of medicine work in a family medicine team in a dom zdravlja after 31 December 2030, and
leading the team is work in it. One act, the conditions cross (st. 6 also covers specialists of other
branches; čl. 224 also governs doctors the systematisation act does not name), no clause on priority:
genuine (`conflict`).

**Readings.**

* Čl. 224 st. 1 is read *a contrario* as a prohibition after the deadline ("mogu obavljati … najkasnije
  do 31. decembra 2030"), as st. 2 confirms by obliging those doctors to specialise by that day. The
  citation says so ("čl. 224 st. 1 (a contrario)").
* "doktor medicine" in čl. 58 st. 6 and čl. 224 is a doctor of medicine without a specialization: st. 6
  names "doktor medicine specijalista druge grane medicine" apart, and čl. 224 st. 2 obliges the
  "doktori medicine" to specialise. The witness is such a doctor.
* The prohibition begins at the earlier of the full implementation of the family medicine model and 1
  January 2031 ("Do potpunog sprovođenja …, najkasnije do …"). Whether the model is fully implemented
  is a fact the witness does not need (its date is after the deadline); it is a `Bool` that the
  witness sets to `false`, so no determination is hidden.
* "u skladu sa aktom o unutrašnjoj organizaciji i sistematizaciji radnih mjesta u domu zdravlja" is a
  condition of the permission: the dom zdravlja's act provides for the doctor leading the team. It also
  places the team in a dom zdravlja, as čl. 224 does.
* Leading a team is doing "poslove u timu": the conduct "leads the team" is allowed by st. 6 and is
  not "outside the team", the only conduct čl. 224 leaves lawful after the deadline.
* Dates are `YYYYMMDD` numbers compared as numbers, which orders days correctly (`Date.key`); no date
  arithmetic is done.
* Both provisions are of one act, consolidated, so *lex posterior* does not order them, though 62/25
  rewrote both.
-/

namespace BihLaw.Findings.Bih0169CrossCheck

open BihLaw

/-- The doctor's qualification. -/
inductive Qualification where
  | familyMedicineSpecialist
  /-- "doktor medicine specijalista druge grane medicine" -/
  | otherSpecialist
  /-- "doktor medicine", without a specialization -/
  | doctorOfMedicine
  deriving Repr, DecidableEq

/-- A doctor and a family medicine team, on a given day. -/
structure Situation where
  qualification : Qualification
  /-- the team is a family medicine team in a dom zdravlja -/
  familyTeamInDomZdravlja : Bool
  /-- the dom zdravlja's act on internal organisation and systematisation of posts provides for this
  doctor leading the team (čl. 58 st. 6) -/
  systematizationProvides : Bool
  /-- the day, as `YYYYMMDD` -/
  date : Nat
  /-- the family medicine model is fully implemented in the Republic (čl. 224 st. 1) -/
  modelFullyImplemented : Bool
  deriving Repr, DecidableEq

/-- What the doctor does in the team. -/
inductive Conduct where
  | leadsTeam
  | worksInTeamNotLeading
  | notInTeam
  deriving Repr, DecidableEq

def zzzSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službeni glasnik Republike Srpske 57/22, 62/25, 59/26", article }

/-- čl. 58 st. 6. Conditions: "tim porodične medicine", "doktor medicine i doktor medicine specijalista
druge grane medicine", "u skladu sa aktom o unutrašnjoj organizaciji i sistematizaciji radnih mjesta u
domu zdravlja". Permission: "može voditi". -/
def mayLead : Norm Situation Conduct :=
  { source := zzzSrc "čl. 58 st. 6",
    scope := fun s => s.familyTeamInDomZdravlja = true ∧
      (s.qualification = .doctorOfMedicine ∨ s.qualification = .otherSpecialist) ∧
      s.systematizationProvides = true,
    deontic := .permission fun _ c => c = .leadsTeam }

/-- čl. 224 st. 1 (a contrario). Conditions: "doktori medicine", "poslove u timu porodične medicine u
domu zdravlja", after "Do potpunog sprovođenja modela porodične medicine", "najkasnije do 31. decembra
2030. godine". Duty: no work in the team. -/
def notAfter2030 : Norm Situation Conduct :=
  { source := zzzSrc "čl. 224 st. 1 (a contrario)",
    scope := fun s => s.familyTeamInDomZdravlja = true ∧
      s.qualification = .doctorOfMedicine ∧
      (20301231 < s.date ∨ s.modelFullyImplemented = true),
    deontic := .duty fun _ c => c = .notInTeam }

/-- The witness: on 15 January 2031 a doctor of medicine without a specialization leads a family
medicine team in a dom zdravlja whose systematisation act provides for it; the model is not (yet)
fully implemented. -/
def witness : Situation :=
  { qualification := .doctorOfMedicine, familyTeamInDomZdravlja := true,
    systematizationProvides := true, date := 20310115, modelFullyImplemented := false }

theorem collide : Collide mayLead notAfter2030 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl (by decide)⟩,
    .leadsTeam, rfl, by decide⟩

/-- A specialist of another branch falls under st. 6 and not under čl. 224. -/
theorem mayLead_not_narrower : ¬ MoreSpecific mayLead notAfter2030 :=
  not_moreSpecific_of (t := { witness with qualification := .otherSpecialist })
    ⟨rfl, Or.inr rfl, rfl⟩ (fun h => by cases h.2.1)

/-- A doctor of medicine the systematisation act does not name falls under čl. 224 and not st. 6. -/
theorem notAfter2030_not_narrower : ¬ MoreSpecific notAfter2030 mayLead :=
  not_moreSpecific_of (t := { witness with systematizationProvides := false })
    ⟨rfl, rfl, Or.inl (by decide)⟩ (fun h => by cases h.2.2)

/-- One act, crossing conditions, no clause on priority: not settled either way. -/
theorem unsettled : ¬ Settled mayLead notAfter2030 ∧ ¬ Settled notAfter2030 mayLead :=
  unsettled_within_act_of_incomparable rfl mayLead_not_narrower notAfter2030_not_narrower
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On 15 January 2031 a doctor of medicine without a specialization leads a family medicine team in
a dom zdravlja, as its systematisation act provides. Čl. 58 st. 6 allows it; čl. 224 st. 1 (*a
contrario*) forbids doctors of medicine work in such a team after 31 December 2030. -/
theorem conflict : GenuineConflict mayLead notAfter2030 :=
  ⟨witness, collide, unsettled⟩

/-- Control: up to 31 December 2030, before the model is fully implemented, there is no collision. -/
theorem no_collision_until_2030 (s : Situation) (hd : s.date ≤ 20301231)
    (hm : s.modelFullyImplemented = false) : ¬ Collide mayLead notAfter2030 s := by
  intro hc
  rcases hc.2.1.1.2.2 with h | h
  · omega
  · rw [hm] at h; cases h

/-- Control: a specialist of another branch is outside čl. 224, so there is no collision. -/
theorem no_collision_other_specialist (s : Situation) (h : s.qualification = .otherSpecialist) :
    ¬ Collide mayLead notAfter2030 s := by
  intro hc
  have := hc.2.1.1.2.1
  rw [h] at this
  cases this

end BihLaw.Findings.Bih0169CrossCheck
