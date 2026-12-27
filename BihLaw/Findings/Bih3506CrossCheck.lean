import BihLaw.Defeasible

/-!
# BIH-3506, second formalization (MH-2512)

Written from the claim and the articles alone. The Constitution of Zeničko-dobojski kanton čl. 83 has the municipal courts founded by a law of the canton. The Federation's law on
courts čl. 4 has the courts founded and abolished by that law itself, and its čl. 22 st. 4 lists the municipal courts of this canton.
The cantonal court is not part of this finding: čl. 58 of the Constitution says only "zakonom".

What the Constitution of the Federation says does not decide the pair: čl. VI.7 st. 2 has municipal courts founded "zakonom", without
saying whose, čl. V.11 st. 1 says only that the cantons have courts, and čl. IV.C.3 leaves the principles of "organizaciji svih sudova"
to federal laws and supplementary rules on organization and management to the cantonal legislature. Which level may found the courts is
a question of competence, which is not proved here.
-/

namespace BihLaw.Findings.Bih3506CrossCheck

/-- The courts of the law on courts, čl. 1. -/
inductive Court where
  | municipal
  | cantonal
  | supreme
  deriving Repr, DecidableEq

/-- A court in the Federation is to be founded. -/
structure Situation where
  court : Court
  /-- The court is one of Zeničko-dobojski kanton. -/
  inCanton : Bool
  /-- The day of the founding (`YYYYMMDD`). -/
  day : Nat
  deriving Repr, DecidableEq

/-- The act that founds the court. A court comes into being once, so it has one founding act. -/
inductive Founding where
  | cantonalLaw
  | federalCourtsLaw
  | other
  deriving Repr, DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .constitution, act := "Ustav Zeničko-dobojskog kantona"
    gazette := "Službene novine Federacije BiH 7/96; Službene novine Zeničko-dobojskog kantona 1/96, 10/00, 8/04, 10/04 (amandmani i ispravka)"
    article := "čl. 83" }

def courtsLawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21"
    article := "čl. 4; čl. 22 st. 4" }

/-- Čl. 83: "Općinski sudovi osnivaju se zakonom Kantona." No condition beyond the kind of court and the canton. Čl. 84 says for which
area a court is founded, and čl. 61 st. 2 lets the Assembly write "dopunska pravila o organizaciji i upravljanju", in accordance with
a federal law; neither touches the founding or gives way to a federal law on it. -/
def byCanton : Norm Situation Founding :=
  { source := cantonSource
    scope := fun s => s.inCanton = true ∧ s.court = .municipal
    deontic := .duty fun _ c => c = .cantonalLaw }

/-- Čl. 4: "Sudovi se osnivaju i ukidaju ovim Zakonom." The courts are the municipal and cantonal courts and the Supreme Court of the
Federation (čl. 1). Čl. 22 st. 4: "Općinski sudovi u Zeničko-dobojskom kantonu su: …", six courts. In force from 12. 7. 2005 (čl. 81).
Its priority clause, čl. 80 st. 2, speaks of "drugim zakonima u Federaciji", not of a constitution, so it is no `overrides` here;
čl. 80 st. 4 tells the cantonal assemblies to align "svoje zakone i druge propise" and suspends nothing. -/
def byFederalLaw : Norm Situation Founding :=
  { source := courtsLawSource
    enacted := 20050712
    scope := fun s => 20050712 ≤ s.day
    deontic := .duty fun _ c => c = .federalCourtsLaw }

/-- A municipal court in the canton, such as the one in Žepče that čl. 22 st. 4 tač. 6 lists, to be founded in 2010. -/
def witness : Situation := { court := .municipal, inCanton := true, day := 20100101 }

/-- A constitution of a canton and a law of the Federation: two legal orders, and neither text gives way to the other. -/
theorem unsettled : ¬ Settled byCanton byFederalLaw ∧ ¬ Settled byFederalLaw byCanton :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-3506.** The municipal court of the witness situation is in the canton, so the canton's Constitution asks for a law of the
canton as its founding act; the law on courts is in force and asks that the court be founded by that law itself. -/
theorem conflict : GenuineConflict byCanton byFederalLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (show 20050712 ≤ 20100101 by decide),
      fun c h => by
        have h₁ : c = Founding.cantonalLaw := h.1
        have h₂ : c = Founding.federalCourtsLaw := h.2
        rw [h₁] at h₂; cases h₂⟩,
    unsettled⟩

/-- Control: before the law on courts was in force nothing collides. -/
theorem no_conflict_before (s : Situation) (h : s.day < 20050712) : ¬ GenuineConflictAt byCanton byFederalLaw s :=
  fun hg => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hg.1.2.1.1)

/-- Control: the Supreme Court is no court of the canton's rule. -/
theorem no_conflict_supreme (s : Situation) (h : s.court = .supreme) : ¬ GenuineConflictAt byCanton byFederalLaw s := by
  intro hg
  have h' := hg.1.1.1.2
  rw [h] at h'; cases h'

/-- Control: the conflict rests on one founding act per court. If a court could count as founded by two laws at once (each duty met by
its own law being among the founding acts), one conduct would meet both. -/
theorem compatible_if_two_founding_acts :
    ∃ acts : List Founding, Founding.cantonalLaw ∈ acts ∧ Founding.federalCourtsLaw ∈ acts :=
  ⟨[.cantonalLaw, .federalCourtsLaw], by decide, by decide⟩

end BihLaw.Findings.Bih3506CrossCheck
