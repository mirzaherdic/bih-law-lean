import BihLaw.Defeasible

/-!
# BIH-3829, blind cross-check (MH-2579)

Independent second formalization, from the claim and the corpus text only. The Brčko Tax Administration controls a filed return and
issues a ruling that sets more tax. The payer appeals in time. Čl. 45 st. 3 (chapter IX, control) says the appeal does not suspend
enforcement of the ruling; čl. 47 st. 3 (chapter X, assessment) says it does.
-/

namespace BihLaw.Findings.Bih3829CrossCheck

/-- Zakon o Poreznoj upravi of Brčko District, at the article given. -/
def zpu (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 11/20"
    article }

/-- Who appeals. -/
inductive Appellant where
  | payer | legalInterest | other
  deriving DecidableEq

/-- One ruling of the Tax Administration and one appeal against it. -/
structure Situation where
  /-- the ruling determines a tax obligation (čl. 44, 45 st. 1) -/
  determinesTax : Bool
  /-- it follows a control and its record (čl. 43, 44) -/
  afterControl : Bool
  /-- čl. 46 st. 3 tač. b: the obligation reported in a filed return is adjusted to the results of the control and other information -/
  adjustsReturn : Bool
  /-- čl. 46 st. 3 tač. c: the return was prepared by the Tax Administration ex officio (čl. 25) -/
  exOfficioReturn : Bool
  /-- čl. 46 st. 4: the ruling is one on an additional obligation -/
  additional : Bool
  appellant : Appellant
  /-- days from service of the ruling to the appeal (čl. 45 st. 1, 47 st. 2: eight) -/
  days : Nat
  /-- čl. 85 st. 1: the case was open when the law entered into force, so the old law governs it -/
  oldCase : Bool

/-- What the authorities take the appeal to do. -/
structure Conduct where
  /-- the appeal by itself holds enforcement of the ruling back until it is decided -/
  suspends : Bool

def oldCases : Exception Situation := { source := zpu "čl. 85 st. 1", holds := fun s => s.oldCase = true }

/-- Čl. 45 st. 1: 'Na rješenja o utvrđivanju poreznih obaveza porezni obveznik ima pravo žalbe u roku od osam dana od dana dostavljanja
rješenja'; st. 3: 'Žalba ne odlaže izvršenje rješenja'. The ruling is that of čl. 44, issued after the control record. -/
def notSuspended : Norm Situation Conduct where
  source := zpu "čl. 45 st. 1, 3, čl. 44"
  scope s := s.determinesTax = true ∧ s.afterControl = true ∧ s.appellant = .payer ∧ s.days ≤ 8
  exceptions := [oldCases]
  deontic := .duty fun _ c => c.suspends = false

/-- Čl. 47 st. 1: 'Protiv rješenja iz člana 46 stava 4 ovog zakona, žalbu može uložiti porezni obveznik, kao i drugo lice koje ima pravni
interes'; st. 2: eight days; st. 3: 'Žalba odlaže izvršenje rješenja'. Čl. 46 st. 4: rulings on an additional obligation in the cases of
st. 3 tač. b and c. -/
def suspended : Norm Situation Conduct where
  source := zpu "čl. 47 st. 1, 2, 3, čl. 46 st. 3, 4"
  scope s := s.determinesTax = true ∧ s.additional = true ∧ (s.adjustsReturn = true ∨ s.exOfficioReturn = true) ∧
    (s.appellant = .payer ∨ s.appellant = .legalInterest) ∧ s.days ≤ 8
  exceptions := [oldCases]
  deontic := .duty fun _ c => c.suspends = true

/-- A payer filed a return; a control found more tax; the ruling sets the difference and the payer appeals on the fifth day. -/
def witness : Situation :=
  { determinesTax := true, afterControl := true, adjustsReturn := true, exOfficioReturn := false, additional := true
    appellant := .payer, days := 5, oldCase := false }

/-- A control of a payer who filed no return: čl. 45 alone. -/
def noReturn : Situation := { witness with adjustsReturn := false }

/-- A ruling on a return prepared ex officio, without a control: čl. 47 alone. -/
def noControl : Situation := { witness with afterControl := false, adjustsReturn := false, exOfficioReturn := true }

/-- Neither article is narrower, and none has a clause on priority. -/
theorem unsettled : ¬ Settled notSuspended suspended ∧ ¬ Settled suspended notSuspended :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noReturn) (by simp [notSuspended, noReturn, witness]) (by simp [suspended, noReturn, witness]))
    (not_moreSpecific_of (t := noControl) (by simp [suspended, noControl, witness]) (by simp [notSuspended, noControl, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness's ruling follows a control (čl. 44) and adjusts a filed return to its results (čl. 46 st. 3 tač. b), so the payer's
appeal falls under both articles: under one it holds enforcement back, under the other it does not. -/
theorem conflict : GenuineConflict notSuspended suspended := by
  refine ⟨witness, ⟨⟨by simp [notSuspended, witness], ?_⟩, ⟨by simp [suspended, witness], ?_⟩, ?_⟩, unsettled⟩
  · simp [notSuspended, oldCases, witness]
  · simp [suspended, oldCases, witness]
  · intro c ⟨h1, h2⟩
    simp only [] at h1 h2
    rw [h1] at h2; cases h2

/-- The wider reading of čl. 45: every ruling that determines tax, whether or not a control came first. -/
def notSuspendedWide : Norm Situation Conduct :=
  { notSuspended with scope := fun s => s.determinesTax = true ∧ s.appellant = .payer ∧ s.days ≤ 8 }

/-- Control: the conditions cross on the wider reading too, because čl. 47 also gives the appeal to others with a legal interest. -/
theorem unsettled_wide : ¬ Settled notSuspendedWide suspended ∧ ¬ Settled suspended notSuspendedWide :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noReturn) (by simp [notSuspendedWide, noReturn, witness]) (by simp [suspended, noReturn, witness]))
    (not_moreSpecific_of (t := { witness with appellant := .legalInterest }) (by simp [suspended, witness])
      (by simp [notSuspendedWide, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 47 compared only for appeals of the payer. -/
def suspendedPayer : Norm Situation Conduct :=
  { suspended with scope := fun s => suspended.scope s ∧ s.appellant = .payer }

/-- Control, the main objection: with čl. 45 read widely **and** only the payer's appeals compared, čl. 47 is the special rule. -/
theorem settled_if_wide_and_payer_only : Settled suspendedPayer notSuspendedWide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2, h.1.2.2.2.2⟩, noReturn, by simp [notSuspendedWide, noReturn, witness],
      by simp [suspendedPayer, suspended, noReturn, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3829CrossCheck
