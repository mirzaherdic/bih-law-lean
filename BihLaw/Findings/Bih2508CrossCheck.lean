import BihLaw.Defects

/-!
# BIH-2508, cross-check (MH-3085): proof of continued conditions not delivered 'u propisanom roku'

Written from the claim and the articles, before the first module was opened. Zakon o materijalnoj podršci porodicama s djecom u Federaciji
Bosne i Hercegovine, Službene novine Federacije BiH 52/22, 58/24 (no official consolidated text; 58/24 is applied in `corpus/`).

* Čl. 16 tač. d: the right to the child allowance ends 'ukoliko zakonski zastupnik djeteta nije u propisanom roku dostavio dokaze o ispunjavanju
  uslova za nastavak ostvarivanja prava'.
* Čl. 15 st. 3 to 5 (58/24 čl. 6): the first-instance body checks the conditions at least once a year 'po službenoj dužnosti', and notes the result
  or ends the right. The representative is asked for nothing.
* Čl. 48: the Minister prescribes 'obrazac za podnošenje zahtjeva i potrebnu dokumentaciju'.

**Every provision read for a time limit:**

* The law: 15 days 'od nastale promjene' to *report a change* (čl. 25, 26) and 60 days to apply for the other benefit (čl. 20); the other
  limits bind authorities or payers. None is for proof that the conditions still hold.
* The rulebook 71/24, 4/25: čl. 26 repeats the check by the body, which also gets the documents; čl. 27 st. 2 lets the body ask the applicant for single documents, with no time
  limit. The limits of 'šest mjeseci', 'tri mjeseca' are the age of a document on the day of the application.
* Zakon o upravnom postupku (čl. 22 st. 3 of the law): čl. 97 st. 2 'Ako rokovi nisu određeni zakonom ili drugim propisom, određuje ih … službena
  osoba koja vodi postupak'. Čl. 140 st. 3 calls only the first kind 'propisani': '… rokove u kojima će se izvršiti, ako oni nisu propisani zakonom'.
* Cantonal laws with a yearly time for proofs (Bosansko-podrinjski kanton čl. 103 st. 3, 1 to 30 April) set it for their own allowance (čl. 98), which
  excludes the child allowance of this law.

**The weak point** is 'propisanom': if a time set by an official in one case counted, the rule would live (`live_if_official_time_counts`). The word means a time laid down by
a regulation, and the procedure law uses it so.
-/

namespace BihLaw.Findings.Bih2508CrossCheck

/-- What the legal representative has to do in a time limit. -/
inductive Act where
  | reportChange
  | proveContinuedConditions
  deriving DecidableEq

/-- Who set a time limit. -/
inductive Setter where
  /-- a law or other regulation: 'propisan' -/
  | regulation
  /-- the official who conducts the procedure (ZUP čl. 97 st. 2) -/
  | official
  deriving DecidableEq

/-- A time limit that runs for the representative of a child with the allowance. -/
structure Limit where
  act : Act
  setter : Setter
  days : Nat
  deriving DecidableEq

/-- The time limits regulations set for the representative: since 58/24 only čl. 25. -/
def prescribedToday : List Limit := [⟨.reportChange, .regulation, 15⟩]

/-- The limits that can run under a list of prescribed ones: these, and any an official sets. -/
def CanRun (prescribed : List Limit) (l : Limit) : Prop :=
  l ∈ prescribed ∨ l.setter = .official

/-- A child with the allowance and a time limit for its representative. -/
structure Case where
  hasAllowance : Bool
  limit : Limit
  /-- days after the start of the limit on which the act was done; `none` when it was not -/
  doneAfter : Option Nat

/-- Not done within the limit. -/
def Case.missed (s : Case) : Prop := ∀ d, s.doneAfter = some d → s.limit.days < d

/-- What becomes of the right. -/
inductive Outcome where
  | ends
  | goesOn

def source : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24"
    article := "čl. 16 tač. d" }

/-- Čl. 16 tač. d, given the prescribed limits and which setters count as 'propisan'. Conditions: a child with the allowance; a time limit that runs; for proof of
continued conditions; 'propisan'; missed. -/
def ending (prescribed : List Limit) (counts : Setter → Prop) : Norm Case Outcome :=
  { source := source
    scope := fun s => s.hasAllowance = true ∧ CanRun prescribed s.limit ∧ s.limit.act = .proveContinuedConditions ∧
      counts s.limit.setter ∧ s.missed
    deontic := .duty fun _ c => c = .ends }

/-- 'Propisan': set by a law or other regulation. -/
def byRegulation (x : Setter) : Prop := x = .regulation

/-- **BIH-2508.** No prescribed time limit for that proof exists, so none can be missed. -/
theorem defect : DeadRule (ending prescribedToday byRegulation) := by
  intro s ⟨_, hr, ha, hc, _⟩
  cases hr with
  | inl h =>
    have h' : s.limit = ⟨.reportChange, .regulation, 15⟩ := by simpa [prescribedToday] using h
    rw [h'] at ha
    cases ha
  | inr h =>
    rw [show s.limit.setter = .regulation from hc] at h
    cases h

/-- Control: any prescribed time for that proof, of whatever length, makes the rule live. -/
theorem live_if_prescribed (n : Nat) :
    ¬ DeadRule (ending (⟨.proveContinuedConditions, .regulation, n⟩ :: prescribedToday) byRegulation) :=
  not_deadRule_of_scope (s := ⟨true, ⟨.proveContinuedConditions, .regulation, n⟩, none⟩)
    ⟨rfl, Or.inl (List.mem_cons_self ..), rfl, rfl, fun _ h => by cases h⟩

/-- Control, reading not taken: if a time an official sets in the single case were 'propisan', the rule would live. -/
theorem live_if_official_time_counts : ¬ DeadRule (ending prescribedToday fun _ => True) :=
  not_deadRule_of_scope (s := ⟨true, ⟨.proveContinuedConditions, .official, 8⟩, none⟩)
    ⟨rfl, Or.inr rfl, rfl, trivial, fun _ h => by cases h⟩

end BihLaw.Findings.Bih2508CrossCheck
