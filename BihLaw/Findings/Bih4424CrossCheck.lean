import BihLaw.Defeasible

/-!
# BIH-4424, cross-check (MH-3957): exceptional aid in Kanton 10 with the founder's consent

Written from the articles, before the first module was opened.

* Zakon o socijalnoj skrbi (NN HBŽ 5/98, 6/23) čl. 49 st. 1: 'Izuzetna novčana pomoć može se odobriti osobi kojoj za podmirenje potrebe iz članka 48. stavka 1. treba
  osigurati iznos veći od trostrukog iznosa osnovice …'; st. 2 (6/23): 'O dodjeli izuzetne pomoći odlučuje centar za socijalnu skrb uz prethodnu suglasnost
  ministarstva ili osnivača.'; st. 3: up to three maximal one-off aids, once in a calendar year.
* Naputak (NN HBŽ 3/21, 8/21) čl. 4 st. 4: 'Zahtjev za ostvarivanje prava na izuzetnu pomoć podnosi se nadležnom centru za socijalnu skrb, odnosno službi nadležnoj za
  poslove socijalne skrbi, koji po kompletiranju predmeta i izradi socijalne anamneze spis dostavlja Ministarstvu na suglasnost.'

The Naputak is older than the words of 6/23. They did not create the collision: 5/98 čl. 48 asked for the prior consent 'osnivača' alone.

**'Ili'.** Either the centre may take the consent of one of the two, or each consents where it pays (the act does not say so; čl. 174a st. 2 divides the *review* 'u
okviru prava koja financira'). The result does not depend on it: the witness is aid from the budget of the municipality that founded the centre (čl. 12 st. 2, 98
st. 2, 230), so the founder's consent is enough on both (`conflict_if_payer_consents`). The Naputak's words 'za sredstva koja se isplaćuju iz proračuna
županije' (čl. 4 st. 1) stand in brackets after one-off aid, not exceptional aid; if they limited st. 4 too, the second reading would leave no collision
(`no_conflict_if_both_by_payer`). That takes two steps neither text makes.
-/

namespace BihLaw.Findings.Bih4424CrossCheck

structure Case where
  /-- The need asks for more than three times the base (čl. 49 st. 1). -/
  needAboveLimit : Bool
  /-- Exceptional aid was already given this calendar year (čl. 49 st. 3). -/
  alreadyGiven : Bool
  /-- The amount is within three maximal one-off aids (čl. 49 st. 3). -/
  withinCeiling : Bool
  /-- A centre with a founder decides (not a municipal service, čl. 239 st. 2). -/
  centre : Bool
  /-- Begun by an application (the Naputak speaks of 'zahtjev'), its file completed and the social anamnesis made. -/
  applicationComplete : Bool
  /-- Paid from the canton's budget; otherwise from the founder's. -/
  cantonPays : Bool

/-- How the centre proceeds. -/
structure Conduct where
  grants : Bool
  founderConsents : Bool
  ministryConsents : Bool
  /-- The file is sent to the ministry for consent before the decision. -/
  sentToMinistry : Bool

def law : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi"
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article := "čl. 49" }

def instruction : Source :=
  { jurisdiction := .canton "10", rank := .bylaw, act := "Naputak za primjenu Zakona o socijalnoj skrbi"
    gazette := "Narodne novine Hercegbosanske županije 3/21, 8/21", article := "čl. 4 st. 4" }

def LawScope (s : Case) : Prop :=
  s.needAboveLimit = true ∧ s.alreadyGiven = false ∧ s.withinCeiling = true ∧ s.centre = true

/-- Čl. 49: with the prior consent of the ministry or of the founder the centre may grant the aid. -/
def power : Norm Case Conduct :=
  { source := law
    enacted := 20230802
    scope := LawScope
    deontic := .permission fun _ c => c.grants = true ∧ (c.ministryConsents = true ∨ c.founderConsents = true) }

/-- Čl. 4 st. 4: no grant on an application without the file having gone to the ministry for its consent. -/
def sendFile : Norm Case Conduct :=
  { source := instruction
    enacted := 20210430
    scope := fun s => s.needAboveLimit = true ∧ s.applicationComplete = true
    deontic := .duty fun _ c => c.grants = true → c.sentToMinistry = true ∧ c.ministryConsents = true }

/-- Aid of an applicant with a complete file, above the limit of one-off aid, from the budget of the municipality that founded the centre. -/
def witness : Case :=
  { needAboveLimit := true, alreadyGiven := false, withinCeiling := true, centre := true, applicationComplete := true, cantonPays := false }

/-- The centre grants with the founder's consent and does not ask the ministry. -/
def founderOnly : Conduct := { grants := true, founderConsents := true, ministryConsents := false, sentToMinistry := false }

/-- The witness: the founder has agreed and the centre grants without the ministry. The law allows it; the Naputak wants the ministry's consent in every case. A bylaw
against its law: no rule reconciles them, though the law is also the later act. -/
theorem conflict : GenuineConflict power sendFile :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      founderOnly, ⟨rfl, Or.inr rfl⟩, fun h => Bool.noConfusion (h rfl).1⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Čl. 49 st. 2 if each body consents where it pays. -/
def powerByPayer : Norm Case Conduct :=
  { power with
    deontic := .permission fun s c => c.grants = true ∧ (if s.cantonPays then c.ministryConsents = true else c.founderConsents = true) }

/-- The conflict stays on that reading. -/
theorem conflict_if_payer_consents : GenuineConflict powerByPayer sendFile :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      founderOnly, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h rfl).1⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Čl. 4 st. 4 if it governed only aid from the canton's budget, and sending the file were only the way to the consent. -/
def sendFileCanton : Norm Case Conduct :=
  { sendFile with
    scope := fun s => s.needAboveLimit = true ∧ s.applicationComplete = true ∧ s.cantonPays = true
    deontic := .duty fun _ c => c.grants = true → c.ministryConsents = true }

/-- Only with both limits, neither written, does nothing collide. -/
theorem no_conflict_if_both_by_payer : ¬ GenuineConflict powerByPayer sendFileCanton := by
  intro ⟨s, ⟨_, hb, c, ⟨_, hc⟩, hn⟩, _⟩
  have hp : s.cantonPays = true := hb.1.2.2
  rw [hp] at hc
  exact hn fun _ => hc

end BihLaw.Findings.Bih4424CrossCheck
