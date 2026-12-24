import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1328: minimum wage in Kanton 10: set by the cantonal Government (K10 čl. 78 st. 1) vs by the Government of the Federation (FBiH čl. 78 st. 1): no conflict

Formalized in MH-1002. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o radu
(Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "FBiH"; the corpus's consolidation, not an official one).

* K10 čl. 78 st. 1: 'Vlade Hercegbosanske županije utvrđuje najnižu plaću nakon konzultacija s Gospodarsko-socijalnim vijećem za teritorij
  Hercegbosanske županije.' (printed 'Vlade' for 'Vlada')
* FBiH čl. 78 st. 1: 'Vlada Federacije utvrđuje najnižu plaću nakon konsultacija sa Ekonomsko-socijalnim vijećem.'
* St. 3 of both: each Government adopts the method of calculating its own minimum wage ('najniže plaće iz stavka (1) ovog članka').

**Why no conflict.** The two norms bind two different bodies, and each names only its own. Neither says that the other Government may
not set an amount, or that only one amount exists. Each Government can do what its own law asks (`no_collision`). For employers a 'najniža
plaća' is a floor, and neither article allows an employer to pay less than the other law's amount: a wage at the higher of the two is
at least both (`higher_wage_meets_both`). Two floors do not clash. This differs from BIH-0883, where one approval is given by one body,
and from BIH-1327, where the cantonal law expressly allows the dismissal the federal law forbids.

**What it rests on.** If 'utvrđuje najnižu plaću' meant that one single amount is *the* minimum wage and one body alone sets it, the two
would collide (`collide_if_single`). Neither text says so. Whether the canton may set a minimum wage at all is a question of
competence, which this framework cannot decide and the finding does not claim.
-/

namespace BihLaw.Findings.Bih1328

/-- The territory and period a minimum wage is set for: Kanton 10, which is in the Federation. Nothing in either article distinguishes
cases, so the situation carries only whether a special law regulates the matter otherwise (čl. 1). -/
structure Case where
  specialLaw : Bool
  deriving Repr

/-- A Government's decision on the minimum wage. -/
structure Decision where
  /-- The amount, in fening a month. -/
  amount : Nat
  /-- Its economic and social council was consulted first. -/
  consulted : Bool
  deriving Repr

/-- What the two Governments do. -/
structure Decisions where
  cantonal : Option Decision
  federal : Option Decision
  deriving Repr

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- A Government has set its minimum wage after the consultations. -/
def Set (d : Option Decision) : Prop := ∃ x, d = some x ∧ x.consulted = true

/-- K10 čl. 78 st. 1 (quoted above). Exception: čl. 1. Compliant: the cantonal Government sets a minimum wage after consultations. -/
def cantonalSets : Norm Case Decisions :=
  { source := k10Src "čl. 78 st. 1"
    enacted := 20220921
    scope := fun _ => True
    exceptions := [specialLaw (k10Src "čl. 1")]
    deontic := .duty fun _ c => Set c.cantonal }

/-- FBiH čl. 78 st. 1 (quoted above). Exception: čl. 1. Compliant: the Federal Government sets a minimum wage after consultations. -/
def federalSets : Norm Case Decisions :=
  { source := fbihSrc "čl. 78 st. 1"
    scope := fun _ => True
    exceptions := [specialLaw (fbihSrc "čl. 1")]
    deontic := .duty fun _ c => Set c.federal }

/-- Both norms govern the canton, so the absence of a collision does not come from their scopes. -/
theorem both_apply : cantonalSets.applies ⟨false⟩ ∧ federalSets.applies ⟨false⟩ := by
  constructor
  · exact ⟨trivial, by simp [cantonalSets, specialLaw]⟩
  · exact ⟨trivial, by simp [federalSets, specialLaw]⟩

/-- Each Government sets its own amount: both norms are honoured. -/
theorem no_collision (s : Case) : ¬ Collide cantonalSets federalSets s :=
  fun ⟨_, _, h⟩ => h ⟨some ⟨100000, true⟩, some ⟨90000, true⟩⟩ ⟨⟨_, rfl, rfl⟩, ⟨_, rfl, rfl⟩⟩

/-- The candidate is no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict cantonalSets federalSets :=
  fun ⟨s, h, _⟩ => no_collision s h

/-- Whatever the two amounts, a wage at the higher one is at least both. -/
theorem higher_wage_meets_both (cantonal federal : Nat) :
    cantonal ≤ max cantonal federal ∧ federal ≤ max cantonal federal :=
  ⟨Nat.le_max_left _ _, Nat.le_max_right _ _⟩

/-- The two Governments, as setters of one single amount: the reading not taken. -/
inductive Setter where
  | cantonalGovernment
  | federalGovernment
  deriving Repr, DecidableEq

def cantonalSingle : Norm Case Setter :=
  { source := k10Src "čl. 78 st. 1", scope := fun _ => True, exceptions := [specialLaw (k10Src "čl. 1")],
    deontic := .duty fun _ c => c = .cantonalGovernment }

def federalSingle : Norm Case Setter :=
  { source := fbihSrc "čl. 78 st. 1", scope := fun _ => True, exceptions := [specialLaw (fbihSrc "čl. 1")],
    deontic := .duty fun _ c => c = .federalGovernment }

/-- Control: if there were one minimum wage set by one body alone, the norms would collide. The rejection rests on that not being
what the articles say. -/
theorem collide_if_single : Collide cantonalSingle federalSingle ⟨false⟩ := by
  refine ⟨⟨trivial, ?_⟩, ⟨trivial, ?_⟩, ?_⟩
  · simp [cantonalSingle, specialLaw]
  · simp [federalSingle, specialLaw]
  · intro c ⟨h1, h2⟩
    rw [h1] at h2
    exact Setter.noConfusion h2

end BihLaw.Findings.Bih1328
