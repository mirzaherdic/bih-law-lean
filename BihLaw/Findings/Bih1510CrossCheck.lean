import BihLaw.Defeasible

/-!
# BIH-1510, cross-check (MH-1417)

Second formalization, written without reading `BihLaw.Findings.Bih1510` or the finding's explanation (`docs/method/cross-check.md`), from the claim in MH-1417 and the
texts in `corpus/`.

**Canton**, čl. 109 st. 1 (4/09; heading "Vrijeme obavljanja inspekcijskog nadzora"): "Županijski inspektor dolazi slobodno i bez prethodne najave u bilo koje doba dana ili noći na mjesta
koja su podložna inspekcijskom nadzoru." No limit to working hours. St. 3 mentions them only for an inspection that cannot be finished in them (temporary sealing), and
sets no limit on when one may be made.

**Federation**, čl. 96 st. 1: "Inspektor može vršiti inspekcijski nadzor kod subjekta nadzora bez prethodne najave u bilo koje doba dana i noći u toku njegovog radnog vremena, na mjestu
koje je podložno inspekcijskom nadzoru, a, izuzetno, i izvan radnog vremena ukoliko postoji opravdana potreba za vršenje inspekcijskog nadzora kako je to navedeno u nalogu za inspekcijski
nadzor." A power given within limits ('u toku njegovog radnog vremena', 'izuzetno … ukoliko'), so outside them the inspection is not allowed: read as a duty not to
inspect outside working hours unless the order states a justified need.

**'Opravdana potreba'** is an open term, but the conflict does not need it: the witness's order states no need at all, and the ban is encoded in its weakest form (a stated need is taken
to be justified).

**The federal law governs this inspector.** Čl. 1: the law regulates "jedinstveni postupak inspekcijskog nadzora u Federaciji BiH". Čl. 2 tač. 1 defines 'inspekcijski
organ' as a federal body, but tač. 2 defines 'inspektor' as any "državni službenik sa posebnim ovlastima i odgovornostima". Part VII, where the cited article
stands, itself speaks of the cantonal inspector (čl. 137 st. 2, čl. 139: decisions "kantonalnog inspektora" under federal or state regulations) and says 'federalni
inspektor' where it means only that one (čl. 88, čl. 136 st. 1). Čl. 28 st. 12, 47 st. 3 and 158 have cantonal inspections carry out federal regulations. The federal norm is
therefore encoded only for an inspection of the application of a **federal regulation** (`federalRegulation`), where the ground is firmest; nothing is claimed for purely cantonal
regulations. The cantonal law covers the same inspection: čl. 71 st. 1 ("nad primjenom zakona i drugih propisa"), čl. 19 tač. r ("pored nadzora nad primjenom županijskih
propisa, … i drugih propisa").

**Special inspections.** Federal čl. 168 st. 3 lets a special law differ only where inspection is organised inside another administration body; the cantonal Uprava is
a separate inspection administration (čl. 18 st. 2), so that clause is an exception (`otherBody`), not a general yielding.
-/

namespace BihLaw.Findings.Bih1510CrossCheck

open BihLaw

/-- The cantonal inspection law, 4/09 with 12/25 applied. -/
def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

/-- The federal inspection law, in the version read. -/
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- An inspector could come now to a place subject to inspection. -/
structure Situation where
  /-- an inspector of the Županijska uprava za inspekcijske poslove -/
  cantonalInspector : Bool
  /-- the inspection is of the application of a federal regulation -/
  federalRegulation : Bool
  /-- inspection organised inside another body, with a special law providing otherwise (federal čl. 168 st. 3) -/
  otherBody : Bool
  /-- a place 'podložno inspekcijskom nadzoru' (both articles) -/
  placeSubjectToInspection : Bool
  /-- a dwelling used for business, without a court's order (canton čl. 77 st. 3 tač. a; federal čl. 62 st. 2 tač. 1) -/
  dwellingWithoutCourtOrder : Bool
  /-- the supervised person has working hours and it is now within them -/
  withinWorkingHours : Bool
  /-- the supervised person has working hours at all -/
  hasWorkingHours : Bool
  /-- the inspection order states a justified need to inspect outside working hours -/
  orderStatesNeed : Bool
  /-- imminent danger to life, health, property, the environment or the public interest (federal čl. 50) -/
  danger : Bool
  deriving Repr, DecidableEq

/-- Whether the inspector inspects now. -/
inductive Conduct where
  | inspectNow
  | doNot
  deriving Repr, DecidableEq

/-- Federal čl. 168 st. 3: inspection organised inside another administration body, for which a special law provides otherwise. -/
def specialLaw : Exception Situation :=
  { source := fbih "čl. 168 st. 3", holds := fun s => s.otherBody = true }

/-- Federal čl. 50 st. 1: under an imminent danger "inspekcijski nadzor izvršit će najbliži inspektor", with no word on an order. Read in the canton's favour: a full exception. -/
def imminentDanger : Exception Situation :=
  { source := fbih "čl. 50 st. 1", holds := fun s => s.danger = true }

/-- Canton čl. 77 st. 3 tač. a: a dwelling may be entered only on a court's order. -/
def dwelling : Exception Situation :=
  { source := zzh "čl. 77 st. 3 tač. a", holds := fun s => s.dwellingWithoutCourtOrder = true }

/-- Canton čl. 109 st. 1: may come at any time of day or night to a place subject to inspection. -/
def cantonal : Norm Situation Conduct :=
  { source := zzh "čl. 109 st. 1"
    enacted := 20090326
    scope := fun s => s.cantonalInspector = true ∧ s.placeSubjectToInspection = true
    exceptions := [dwelling]
    deontic := .permission fun _ _ => True }

/-- Federal čl. 96 st. 1: inspects a person with working hours only within them, or outside them where the order states a justified need. -/
def federal : Norm Situation Conduct :=
  { source := fbih "čl. 96 st. 1"
    enacted := 20140911
    scope := fun s => s.federalRegulation = true ∧ s.placeSubjectToInspection = true ∧ s.hasWorkingHours = true
    exceptions := [specialLaw, imminentDanger]
    deontic := .duty fun s c => c = .inspectNow → s.withinWorkingHours = true ∨ s.orderStatesNeed = true }

/-- At night, after a workshop has closed, a cantonal inspector supervising a federal law could inspect its open yard; the order states no need for an inspection outside working hours,
and there is no danger. -/
def witness : Situation :=
  { cantonalInspector := true, federalRegulation := true, otherBody := false, placeSubjectToInspection := true, dwellingWithoutCourtOrder := false
    withinWorkingHours := false, hasWorkingHours := true, orderStatesNeed := false, danger := false }

/-- In the witness the canton lets the inspector inspect now and the Federation does not. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, ⟨⟨⟨rfl, rfl⟩, by simp [cantonal, dwelling, witness]⟩,
      ⟨⟨rfl, rfl, rfl⟩, by simp [federal, specialLaw, imminentDanger, witness]⟩,
      ⟨.inspectNow, trivial, fun h => (h rfl).elim (fun x => Bool.noConfusion x) (fun x => Bool.noConfusion x)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: within working hours, or where the order states the need, nothing collides. -/
theorem no_conflict_within (s : Situation) (h : s.withinWorkingHours = true ∨ s.orderStatesNeed = true) :
    ¬ GenuineConflictAt cantonal federal s := by
  intro hg
  obtain ⟨_, _, hn⟩ := hg.1.2.2
  exact hn fun _ => h

end BihLaw.Findings.Bih1510CrossCheck
