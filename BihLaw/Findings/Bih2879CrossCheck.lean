import BihLaw.Defeasible

/-!
# BIH-2879, cross-check (MH-2744)

A person hands in a category A weapon to the police station in Županija Posavska. Zakon o oružju i streljivu čl. 65
st. 4 says that the station "neće postupati u skladu sa odredbama Kaznenog zakona Federacije Bosne i Hercegovine";
the FBiH Zakon o krivičnom postupku has every official report the offences they learn of (čl. 228 st. 1) and the
authorised official inform the prosecutor within seven days (čl. 233 st. 3).

Written from the articles in `corpus/` and the claim only. Changed after the comparison with the first module: 'osnovi sumnje'
is an open term here too, no longer a plain fact of the case.
-/

namespace BihLaw.Findings.Bih2879CrossCheck

open BihLaw

/-- A hand-in of a weapon, essential parts or ammunition at a police station. -/
structure HandIn where
  /-- Category A of the cantonal law (čl. 7 tač. a: "zabranjeno oružje"). -/
  categoryA : Bool
  /-- For the army, police or another body under special rules (čl. 3): the cantonal law does not apply. -/
  exemptBody : Bool
  /-- "uz prethodnu najavu" (čl. 65 st. 1). -/
  announced : Bool
  /-- "dobrovoljno predati" (čl. 65 st. 1). -/
  voluntary : Bool
  /-- "nadležnoj policijskoj stanici" (čl. 65 st. 1). -/
  competentStation : Bool
  /-- "zaprimljena prijava" for unlawful acquisition, possession, trade … before the hand-in (čl. 65 st. 4). -/
  reportedBefore : Bool
  /-- The person held it "neovlašćeno" before (KZ čl. 371 st. 1), not a finder who brings it in at once. -/
  heldUnauthorised : Bool
  /-- A firearm, ammunition or explosive "čija nabavka građanima uopće nije dozvoljena" (KZ čl. 371 st. 1). -/
  barredToCitizens : Bool
  /-- The longest prison sentence laid down for the offence, in years (KZ čl. 371 st. 1: three). -/
  maxPrison : Nat
  /-- The station's officer has learned of it, ("saznaju"). -/
  officerKnows : Bool

/-- What the station does about the offence. -/
structure Response where
  /-- It records and passes on a report of the offence. -/
  reports : Bool
  /-- The day after learning of it on which it informs the prosecutor, if it does. -/
  prosecutorOnDay : Option Nat

/-- KZ čl. 371 st. 1: "ko neovlašćeno drži vatreno oružje, municiju ili eksplozivne materije čija nabavka građanima
uopće nije dozvoljena". St. 3 ("Ko dobrovoljno preda … može se blaže kazniti") keeps the hand-in an offence. -/
def offence (s : HandIn) : Prop := s.heldUnauthorised = true ∧ s.barredToCitizens = true

/-- Čl. 65 st. 4 with st. 1 and čl. 3. The station leaves the offence alone: st. 5 has it "postupiti u skladu sa
odredbama Kaznenog zakona" where the weapon is not handed in, and all a police station can do with an offence of that
code is to report it and inform the prosecutor. -/
def canton : Norm HandIn Response where
  source := { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o oružju i streljivu",
              gazette := "Narodne novine Županije Posavske 4/18, 11/22, 8/25", article := "čl. 65 st. 4" }
  enacted := 20220721
  scope := fun s => s.categoryA = true ∧ s.exemptBody = false ∧ s.announced = true ∧ s.voluntary = true ∧
    s.competentStation = true ∧ s.reportedBefore = false
  deontic := .duty fun _ c => c.reports = false ∧ c.prosecutorOnDay = none

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, \
53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- Grounds for suspicion (čl. 233 st. 3). -/
def grounds : OpenTerm HandIn :=
  { term := "postoje osnovi sumnje", source := zkp "čl. 233 st. 3",
    decidedBy := "the authorised officer, under the prosecutor's supervision",
    why := "how much must be known for grounds for suspicion is weighed in each case" }

/-- Čl. 233 st. 3: "Ako postoje osnovi sumnje da je izvršeno krivično djelo za koje je zakonom propisana kazna zatvora
do pet godina, ovlaštena službena osoba je dužna obavijestiti tužitelja … najkasnije sedam dana od dana saznanja". No
exception for a hand-in; whether an amnesty covers the act is for the prosecutor to say (čl. 231 st. 3). -/
def informProsecutor : Norm HandIn Response where
  source := zkp "čl. 233 st. 3"
  enacted := 20030801
  scope := fun s => offence s ∧ s.maxPrison ≤ 5 ∧ s.officerKnows = true ∧ grounds.Holds s
  deontic := .duty fun _ c => ∃ d, c.prosecutorOnDay = some d ∧ d ≤ 7

/-- Čl. 228 st. 1: "Službene i odgovorne osobe u svim organima vlasti u Federaciji … dužne su da prijave krivična djela
o kojima su obaviještene ili za koja saznaju na koji drugi način", to an authorised official or the prosecutor. -/
def reportOffence : Norm HandIn Response where
  source := zkp "čl. 228 st. 1"
  enacted := 20030801
  scope := fun s => offence s ∧ s.officerKnows = true
  deontic := .duty fun _ c => c.reports = true ∨ c.prosecutorOnDay.isSome = true

/-- A person who has kept an automatic rifle at home without any authority announces it and hands it in at the
competent station; nobody had reported them, and the officer hears how long they had it. -/
def witness : HandIn :=
  { categoryA := true, exemptBody := false, announced := true, voluntary := true, competentStation := true,
    reportedBefore := false, heldUnauthorised := true, barredToCitizens := true, maxPrison := 3, officerKnows := true }

/-- In the witness case the canton has the station leave the offence alone, and čl. 233 st. 3 has the same officers
inform the prosecutor within seven days. The two laws are of different legal orders and neither gives way. -/
theorem conflict_prosecutor (h : Determined [grounds] witness) : GenuineConflict canton informProsecutor := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [canton, witness]),
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, by decide, rfl, h _ (List.mem_singleton.2 rfl)⟩, ?_⟩,
    unsettled_of_order_ne (by simp [canton, informProsecutor, zkp]) (fun h => h) (fun h => h)⟩
  intro c h
  obtain ⟨⟨_, hn⟩, d, hd, _⟩ := h
  rw [hn] at hd
  cases hd

/-- The same case against the general duty of čl. 228 st. 1, which needs no open term: the station leaves alone an
offence its officer has learned of and must report. -/
theorem conflict : GenuineConflict canton reportOffence := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [canton, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [reportOffence, offence, witness]), ?_⟩,
    unsettled_of_order_ne (by simp [canton, reportOffence, zkp]) (fun h => h) (fun h => h)⟩
  intro c h
  obtain ⟨⟨hr, hn⟩, h⟩ := h
  simp [hr, hn] at h

/-- Control: a finder who brings the weapon in at once has committed no offence; nothing collides. -/
theorem no_conflict_without_offence {s : HandIn} (h : s.heldUnauthorised = false) :
    ¬ GenuineConflictAt canton informProsecutor s := by
  intro hg
  have : s.heldUnauthorised = true := hg.1.2.1.1.1.1
  rw [h] at this; cases this

/-- Reading not taken: st. 4 only says that the station itself applies no penal provision, and leaves its duties under
the law on criminal procedure alone. -/
def cantonPenalOnly : Norm HandIn Response :=
  { canton with deontic := .duty fun _ _ => True }

/-- Control: on that reading nothing collides. It would leave st. 4 without effect, since no police station applies the
penalties of the code, and st. 5 without a meaning. -/
theorem no_conflict_if_penal_only : ¬ GenuineConflict cantonPenalOnly informProsecutor := by
  intro ⟨_, hg, _⟩
  exact hg.2.2 ⟨true, some 0⟩ ⟨trivial, 0, rfl, by omega⟩

end BihLaw.Findings.Bih2879CrossCheck
