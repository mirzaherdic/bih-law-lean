import BihLaw.Defeasible

/-!
# BIH-0600, cross-check (MH-3978)

Second formalization, made from the claim and the law alone (`docs/method/cross-check.md`).

Zakon o unutarnjim poslovima of Posavina Canton, čl. 51. St. 2: 'Pismena opomena se izriče za povredu iz članka 47. (1) h)'.
St. 3: 'Disciplinska sankcija prestanak radnog odnosa izriče se u slučaju kada se ocjeni da su izvršene povrede službene dužnosti
izazvale teže posljedice za sigurnost u Županiji i da je prestanak radnog odnosa jedina odgovarajuća disciplinska sankcija za
nastale posljedice.' St. 3 speaks of the breaches of čl. 47 without leaving out item h).

One sanction is imposed for one breach: čl. 49 st. 1 speaks of 'rješenje o izricanju disciplinske sankcije', and where
termination is 'jedina odgovarajuća' a warning is not adequate. An inference; `no_collision_if_cumulative` is the other reading.
-/

namespace BihLaw.Findings.Bih0600CrossCheck

/-- What the breaches brought about. The two conditions of st. 3 are about this ('izazvale teže posljedice',
'odgovarajuća … za nastale posljedice'), so their open terms speak of it and not of which item was breached. -/
structure Consequences where
  /-- There were consequences for security in the canton. -/
  forSecurity : Bool
  /-- An investigation the canton's security depended on failed. -/
  investigationFailed : Bool

/-- The items of čl. 47: h) ('sprječavanje, izbjegavanje, ometanje ili na drugi način odgađanje provođenja disciplinskog
postupka protiv policijskog službenika, državnog službenika i namještenika') or another one. -/
inductive Item where
  | h | other
  deriving DecidableEq

/-- First-instance disciplinary proceedings against the director of police for one breach (čl. 48, 49). -/
structure Case where
  item : Item
  /-- The breach of duty has been established (čl. 46 st. 1, 47). -/
  established : Bool
  consequences : Consequences

/-- The sanctions of čl. 51 st. 1. -/
inductive Sanction where
  | writtenWarning | fine | termination
  deriving DecidableEq

def act (article : String) : Source where
  jurisdiction := .canton "Posavski"
  rank := .law
  act := "Zakon o unutarnjim poslovima Županije Posavske"
  gazette := "Narodne novine Županije Posavske 14/21"
  article := article

def graverConsequences : OpenTerm Consequences where
  term := "teže posljedice za sigurnost u Županiji"
  source := act "čl. 51 st. 3"
  decidedBy := "Neovisni odbor or the special commission (čl. 49 st. 1, 2); on appeal the body of čl. 50"
  why := "no provision says when consequences are graver"

def onlyAdequate : OpenTerm Consequences where
  term := "jedina odgovarajuća disciplinska sankcija za nastale posljedice"
  source := act "čl. 51 st. 3"
  decidedBy := "Neovisni odbor or the special commission (čl. 49 st. 1, 2); on appeal the body of čl. 50"
  why := "whether another sanction would be adequate is weighed in each case"

/-- Čl. 51 st. 2. -/
def warning : Norm Case Sanction where
  source := act "čl. 51 st. 2; čl. 47 tač. h"
  scope := fun s => s.established = true ∧ s.item = .h
  deontic := .duty fun _ c => c = .writtenWarning

/-- Čl. 51 st. 3. -/
def termination : Norm Case Sanction where
  source := act "čl. 51 st. 3"
  scope := fun s => s.established = true ∧ s.consequences.forSecurity = true ∧
    graverConsequences.Holds s.consequences ∧ onlyAdequate.Holds s.consequences
  deontic := .duty fun _ c => c = .termination

def grave : Consequences := ⟨true, true⟩

/-- The director held up disciplinary proceedings against an officer who passed on police information; the officer stayed at
their post and an investigation failed. -/
def witness : Case := ⟨.h, true, grave⟩

/-- Another breach (misuse of office, tač. b) with the same consequences. -/
def otherBreach : Case := ⟨.other, true, grave⟩

/-- A short delay of proceedings, with no consequences for security. -/
def mildDelay : Case := ⟨.h, true, ⟨false, false⟩⟩

theorem warning_applies : warning.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem termination_applies (d : Determined [graverConsequences, onlyAdequate] grave) :
    termination.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, d _ (by simp), d _ (by simp)⟩

theorem warning_not_narrower : ¬ MoreSpecific warning termination :=
  not_moreSpecific_of (t := mildDelay) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1)

theorem termination_not_narrower (d : Determined [graverConsequences, onlyAdequate] grave) :
    ¬ MoreSpecific termination warning :=
  not_moreSpecific_of (t := otherBreach) ⟨rfl, rfl, d _ (by simp), d _ (by simp)⟩
    (fun h => by cases h.2)

/-- The director of `witness` committed the breach of item h), so st. 2 orders a written warning. The board finds that it had graver
consequences for security and that only termination is adequate, so st. 3 orders termination. St. 2 also covers obstruction
without consequences, st. 3 also every other breach, so neither is the special rule, and no words order them. -/
theorem conflict (d : Determined [graverConsequences, onlyAdequate] grave) : GenuineConflict warning termination :=
  ⟨witness, ⟨warning_applies, termination_applies d, fun _ ⟨h1, h2⟩ => by cases h1.symm.trans h2⟩,
    unsettled_within_act_of_incomparable rfl warning_not_narrower (termination_not_narrower d)
      (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

/-- Control: where the board does not find both conditions of st. 3, only st. 2 applies. -/
theorem no_collision_if_not_determined {s : Case}
    (h : ¬ Determined [graverConsequences, onlyAdequate] s.consequences) : ¬ Collide warning termination s := by
  intro hc
  apply h
  intro t ht
  simp at ht
  rcases ht with rfl | rfl
  · exact hc.2.1.1.2.2.1
  · exact hc.2.1.1.2.2.2

/-- The reading not taken: st. 3 is compared with st. 2 only for the breach of item h). Then it is the rule for its graver cases
and prevails. -/
def terminationForH : Norm Case Sanction :=
  { termination with scope := fun s => s.item = .h ∧ termination.scope s }

theorem settled_if_item_h_alone : Settled terminationForH warning :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.1, h.1⟩, mildDelay, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.2.1⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

/-- The reading not taken: several sanctions may be imposed for one breach, and st. 2 does not say that the warning is the only
one. A warning beside the termination then keeps both. -/
theorem no_collision_if_cumulative :
    ∃ imposed : Sanction → Bool, imposed .writtenWarning = true ∧ imposed .termination = true :=
  ⟨fun _ => true, rfl, rfl⟩

end BihLaw.Findings.Bih0600CrossCheck
