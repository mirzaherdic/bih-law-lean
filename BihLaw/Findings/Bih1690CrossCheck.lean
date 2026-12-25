import BihLaw.Defeasible

/-!
# BIH-1690, cross-check (MH-1510)

Written from the claim and the corpus text, before the first module was opened.

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini:

* čl. 185 st. 19: 'Vozač kome je izdata vozačka dozvola za upravljanje motornim vozilom kategorije CE ima pravo upravljati
  motornim vozilom kategorije BE i C1E, a vozač kome je izdata vozačka dozvola kategorije DE ima pravo upravljati
  motornim vozilom kategorija BE i CE i potkategorije C1E i D1E.'
* čl. 185 st. 20: 'Pravo upravljanja motornim vozilom kategorija BE, CE i DE vozač stiče samo ako je prethodno stekao
  pravo upravljanja vozilima odgovarajućih kategorija B, C i D.'
* čl. 184a: DE needs D (st. 5); D needs 'kategorije B ili C ili D1 najmanje dvije godine' (st. 7); D1, C and C1 need B
  (st. 6, 8); CE needs C (st. 3). So DE can be reached without C. Čl. 185 st. 18 gives a holder of D the categories B, B1
  and D1, not C.

**Priority.** The answer turns on how the conditions are compared:

* paragraphs whole: st. 19 also gives C1E and D1E, st. 20 also covers DE vehicles: they cross (`conflict`);
* only the shared case (a DE holder, a CE vehicle), the earlier right to C being what st. 20 requires: st. 19 is
  strictly narrower and prevails as *lex specialis* (`settled_if_shared_case`);
* the same case, the missing right to C being a condition of a ban: they cross again (`conflict_if_ban`).
-/

namespace BihLaw.Findings.Bih1690CrossCheck

open BihLaw

/-- The licences a driver has been issued, each with čl. 184a met when it was. -/
structure Driver where
  b : Bool
  c : Bool
  d1 : Bool
  d : Bool
  ce : Bool
  de : Bool
  /-- Čl. 184a st. 3, 5, 6, 7 and 8 (the two years of st. 7 and 8 taken as passed). -/
  chain : (ce = true → c = true) ∧ (de = true → d = true) ∧ (c = true → b = true) ∧ (d1 = true → b = true) ∧
    (d = true → b = true ∨ c = true ∨ d1 = true)

/-- The combination driven. -/
inductive Combination where
  | be | ce | de | c1e | d1e
  deriving DecidableEq, Repr

structure Case where
  driver : Driver
  vehicle : Combination

/-- The right to the towing vehicle's category that st. 20 requires first (st. 18: C and D include B). -/
def hasCorresponding (s : Case) : Prop :=
  match s.vehicle with
  | .be => s.driver.b = true ∨ s.driver.c = true ∨ s.driver.d = true
  | .ce => s.driver.c = true
  | .de => s.driver.d = true
  | _ => True

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26"
    article }

/-- Čl. 185 st. 19, both halves. Conduct: `true` is driving the combination. -/
def derived : Norm Case Bool :=
  { source := src "čl. 185 st. 19"
    scope := fun s => (s.driver.ce = true ∧ (s.vehicle = .be ∨ s.vehicle = .c1e)) ∨
      (s.driver.de = true ∧ (s.vehicle = .be ∨ s.vehicle = .ce ∨ s.vehicle = .c1e ∨ s.vehicle = .d1e))
    deontic := .permission fun _ drives => drives = true }

/-- Čl. 185 st. 20: BE, CE and DE are driven only by one who first acquired the corresponding B, C or D. -/
def prior : Norm Case Bool :=
  { source := src "čl. 185 st. 20"
    scope := fun s => s.vehicle = .be ∨ s.vehicle = .ce ∨ s.vehicle = .de
    deontic := .duty fun s drives => drives = true → hasCorresponding s }

/-- B, then D after two years, then DE; never C. -/
def busDriver : Driver := ⟨true, false, false, true, false, true, by decide⟩

/-- A driver with B, D and DE but not C, in a CE combination: st. 19 gives the right to drive it, st. 20 denies it without
a prior right to C. Compared whole, the two paragraphs cross. -/
theorem conflict : GenuineConflict derived prior :=
  ⟨⟨busDriver, .ce⟩,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inr ⟨rfl, Or.inr (Or.inl rfl)⟩),
      Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)),
      true, rfl, fun h => Bool.false_ne_true (h rfl)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨busDriver, .c1e⟩) (Or.inr ⟨rfl, Or.inr (Or.inr (Or.inl rfl))⟩)
        (by simp [prior]))
      (not_moreSpecific_of (t := ⟨busDriver, .de⟩) (Or.inr (Or.inr rfl)) (by simp [derived]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- St. 19 for the shared case alone: a DE holder, a CE combination. -/
def derivedCE : Norm Case Bool :=
  { derived with scope := fun s => s.driver.de = true ∧ s.vehicle = .ce }

/-- St. 20 for CE alone. -/
def priorCE : Norm Case Bool :=
  { prior with scope := fun s => s.vehicle = .ce }

/-- A driver with B only. -/
def carDriver : Driver := ⟨true, false, false, false, false, false, by decide⟩

/-- Compared in the shared case, st. 19 is strictly narrower and prevails. -/
theorem settled_if_shared_case : Settled derivedCE priorCE :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, ⟨carDriver, .ce⟩, rfl, fun h => Bool.false_ne_true h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 20 for CE as a ban on those without a prior right to C. -/
def banCE : Norm Case Bool :=
  { source := src "čl. 185 st. 20"
    scope := fun s => s.vehicle = .ce ∧ s.driver.c = false
    deontic := .duty fun _ drives => drives = false }

/-- B, C, D and DE. -/
def fullDriver : Driver := ⟨true, true, false, true, false, true, by decide⟩

/-- Read as such a ban, st. 20 crosses with st. 19 in the shared case too. -/
theorem conflict_if_ban : GenuineConflict derivedCE banCE :=
  ⟨⟨busDriver, .ce⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      true, rfl, fun h => Bool.false_ne_true h.symm⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨fullDriver, .ce⟩) ⟨rfl, rfl⟩ (fun h => Bool.false_ne_true h.2.symm))
      (not_moreSpecific_of (t := ⟨carDriver, .ce⟩) ⟨rfl, rfl⟩ (fun h => Bool.false_ne_true h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1690CrossCheck
