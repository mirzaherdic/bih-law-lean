import BihLaw.Defeasible

/-!
# BIH-3510, second formalization (MH-2512)

Written from the claim and the articles alone. The Constitution of Bosansko-podrinjski kanton has the municipal courts (čl. 57 st. 2) and the cantonal courts (čl. 38) founded by a
law of the canton, and čl. 23 tač. g gives the founding of both to the Assembly, which passes the canton's laws (čl. 23 tač. b). The
Federation's law on courts čl. 4 has the courts founded and abolished by that law itself; its čl. 22 st. 5 names the municipal court in
Goražde and čl. 25 tač. 5 the cantonal court in Goražde.

What the Constitution of the Federation says does not decide the pair: čl. VI.7 st. 2 has municipal courts founded "zakonom", without
saying whose, čl. V.11 st. 1 says only that the cantons have courts, and čl. IV.C.3 leaves the principles of "organizaciji svih sudova"
to federal laws and supplementary rules on organization and management to the cantonal legislature. Which level may found the courts is
a question of competence, which is not proved here.
-/

namespace BihLaw.Findings.Bih3510CrossCheck

/-- The courts of the law on courts, čl. 1. -/
inductive Court where
  | municipal
  | cantonal
  | supreme
  deriving Repr, DecidableEq

/-- A court in the Federation is to be founded. -/
structure Situation where
  court : Court
  /-- The court is one of Bosansko-podrinjski kanton. -/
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
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution, act := "Ustav Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04"
    article := "čl. 57 st. 2; čl. 38; čl. 23 tač. g" }

def courtsLawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21"
    article := "čl. 4; čl. 22 st. 5; čl. 25 tač. 5" }

/-- Čl. 57 st. 2: "Općinski sudovi se osnivaju Zakonom Bosansko-podrinjskog kantona Goražde i finansira ih Kantonalna vlast." Čl. 38:
"Kantonalni sudovi osnivaju se zakonom Kantona." Čl. 23 tač. g: the Assembly "osniva kantonalne i opštinske sudove i utvrđuje njihove
nadležnosti". Čl. 43 st. 2 lets the Assembly write "dopunska pravila o organizaciji i upravljanju", in accordance with a federal law;
it does not touch the founding. Nothing gives way to a federal law on it. -/
def byCanton : Norm Situation Founding :=
  { source := cantonSource
    scope := fun s => s.inCanton = true ∧ (s.court = .municipal ∨ s.court = .cantonal)
    deontic := .duty fun _ c => c = .cantonalLaw }

/-- Čl. 4: "Sudovi se osnivaju i ukidaju ovim Zakonom." The courts are the municipal and cantonal courts and the Supreme Court of the
Federation (čl. 1). Čl. 22 st. 5: "Općinski sud u Bosanskopodrinjskom kantonu – Goražde je Općinski sud u Goraždu …". Čl. 25 tač. 5:
"Kantonalni sud u Goraždu za područje Bosanskopodrinjskog kantona - Goražde". In force from 12. 7. 2005 (čl. 81). Its priority clause,
čl. 80 st. 2, speaks of "drugim zakonima u Federaciji", not of a constitution, so it is no `overrides` here; čl. 80 st. 4 tells the
cantonal assemblies to align "svoje zakone i druge propise" and suspends nothing. -/
def byFederalLaw : Norm Situation Founding :=
  { source := courtsLawSource
    enacted := 20050712
    scope := fun s => 20050712 ≤ s.day
    deontic := .duty fun _ c => c = .federalCourtsLaw }

/-- A municipal court in Goražde, to be founded in 2010. -/
def witness : Situation := { court := .municipal, inCanton := true, day := 20100101 }

/-- A constitution of a canton and a law of the Federation: two legal orders, and neither text gives way to the other. -/
theorem unsettled : ¬ Settled byCanton byFederalLaw ∧ ¬ Settled byFederalLaw byCanton :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-3510.** The municipal court of the witness situation is in the canton, so the canton's Constitution asks for a law of the
canton as its founding act; the law on courts is in force and asks that the court be founded by that law itself. -/
theorem conflict : GenuineConflict byCanton byFederalLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl (show 20050712 ≤ 20100101 by decide),
      fun c h => by
        have h₁ : c = Founding.cantonalLaw := h.1
        have h₂ : c = Founding.federalCourtsLaw := h.2
        rw [h₁] at h₂; cases h₂⟩,
    unsettled⟩

/-- The same for the cantonal court in Goražde. -/
def cantonalWitness : Situation := { court := .cantonal, inCanton := true, day := 20100101 }

theorem conflict_cantonal_court : GenuineConflictAt byCanton byFederalLaw cantonalWitness :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl (show 20050712 ≤ 20100101 by decide),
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
  rw [h] at h'
  rcases h' with h' | h' <;> cases h'

/-- Control: the conflict rests on one founding act per court. If a court could count as founded by two laws at once (each duty met by
its own law being among the founding acts), one conduct would meet both. -/
theorem compatible_if_two_founding_acts :
    ∃ acts : List Founding, Founding.cantonalLaw ∈ acts ∧ Founding.federalCourtsLaw ∈ acts :=
  ⟨[.cantonalLaw, .federalCourtsLaw], by decide, by decide⟩

end BihLaw.Findings.Bih3510CrossCheck
