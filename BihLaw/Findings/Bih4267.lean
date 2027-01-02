import BihLaw.Defects

/-!
# BIH-4267 (rejected): fifteen days to correct a declaration (Posavina law on officials' property čl. 21 st. 1)

Recorded as a `dead_rule` (MH-3001), rejected in MH-3692. Text: Narodne novine Županije Posavske 10/26 as published, applied from 1. 1. 2027 (čl. 27); no amendment found.

* čl. 21 st. 1: 'Nositelj javne funkcije koji ne prijavi imovinu ili poklon Uredu ili daje lažne podatke o imovini ili poklonu, u namjeri da prikrije podatke o imovini i poklonu, ima rok od 15 dana da ispravi svoju prijavu ako je došlo do
  pogreške slučajno, u suprotnom krši obveze utvrđene ovim Zakonom, a koja kršenja ne predstavljaju obilježja kaznenih djela, kaznit će se: …'
* čl. 18 st. 3: 'Ako se utvrde materijalne pogreške ili nepravilno popunjene prijave ili je prijava nepotpuna Ured obavještava podnositelja prijave koji je u roku od 15 dana od primanja obavijesti, obvezan prijavu ispravi ili dopuniti.'
* Decree on the Register (15/26) čl. 13 st. 3: 'U slučaju utvrđivanja materijalne greške, greške u popunjavanju ili nepotpune prijave, postupit će se kako je propisano člankom 21. Zakona.'

**Why the candidate is rejected** (`Reading.twoBranches`). The sentence sets two cases against each other: 'ako je došlo do pogreške slučajno' the official may correct, 'u suprotnom' the official is in breach and is fined. The words on
intent describe the opposite case, the one that is fined; they are no further condition of the period. If intent were a condition of both, 'ako … slučajno' and 'u suprotnom' would part nothing. Čl. 18 st. 3 gives the same fifteen days for
errors, and the decree sends errors in declarations to čl. 21, so those who apply the law have the period work. Read so, the rule has cases (`live`). An inference from badly built words, not a clause.

It has cases also if the intent belongs only to 'daje lažne podatke', the limb it stands next to (`live_if_intent_only_with_false_data`). **Control**: with the intent joined to both limbs and to the accident, no case is left
(`dead_if_all_joined`).
-/

namespace BihLaw.Findings.Bih4267

open BihLaw

/-- How the fault in the declaration came about. One fault has one of these. -/
inductive Uzrok where
  /-- 'u namjeri da prikrije podatke' -/
  | namjera
  /-- 'slučajno' -/
  | slucajno
  deriving DecidableEq, Repr

/-- A holder of public office and one fault in what was declared. -/
structure Slucaj where
  /-- 'nositelj javne funkcije' -/
  nositelj : Bool
  /-- property or a gift is not declared to the Office -/
  nijePrijavio : Bool
  /-- false data on property or a gift are given -/
  lazniPodaci : Bool
  uzrok : Uzrok
  /-- day of the fault (YYYYMMDD) -/
  datum : Nat
  deriving DecidableEq, Repr

inductive Reading where
  /-- intent describes the opposite case, the one that is fined (the reading followed) -/
  | twoBranches
  /-- intent is a condition of false data only -/
  | intentWithFalseData
  /-- intent is a condition of both limbs, and the accident is a further one -/
  | allJoined
  deriving DecidableEq, Repr

/-- Whose fault the sentence speaks of before it gives the period. -/
def Opisan : Reading → Slucaj → Prop
  | .twoBranches, s => s.nijePrijavio = true ∨ s.lazniPodaci = true
  | .intentWithFalseData, s => s.nijePrijavio = true ∨ (s.lazniPodaci = true ∧ s.uzrok = .namjera)
  | .allJoined, s => (s.nijePrijavio = true ∨ s.lazniPodaci = true) ∧ s.uzrok = .namjera

/-- čl. 21 st. 1, the period (quoted above). Conditions: a holder of public office; property or a gift not declared, or false data on it, on the reading `r`; the error came about by accident; the law applies (čl. 27). The conduct is the number
of days after which the declaration is corrected. -/
def rok (r : Reading) : Norm Slucaj Nat :=
  { source := { jurisdiction := .canton "Posavski", rank := .law,
                act := "Zakon o prijavi i postupku provjere podataka o imovini nositelja javnih funkcija u Županiji Posavskoj",
                gazette := "Narodne novine Županije Posavske 10/26", article := "čl. 21 st. 1" }
    enacted := 20260912
    scope := fun s => s.nositelj = true ∧ 20270101 ≤ s.datum ∧ Opisan r s ∧ s.uzrok = .slucajno
    deontic := .permission fun _ dana => dana ≤ 15 }

/-- A mayor's yearly declaration of February 2027 leaves out, by oversight, a savings account. -/
def previd : Slucaj := { nositelj := true, nijePrijavio := true, lazniPodaci := false, uzrok := .slucajno, datum := 20270215 }

/-- **The rejection.** The period has a case: the honest oversight. -/
theorem live : ¬ DeadRule (rok .twoBranches) :=
  not_deadRule_of_scope (s := previd) ⟨rfl, by decide, Or.inl rfl, rfl⟩

/-- So too if only false data must be given with intent. -/
theorem live_if_intent_only_with_false_data : ¬ DeadRule (rok .intentWithFalseData) :=
  not_deadRule_of_scope (s := previd) ⟨rfl, by decide, Or.inl rfl, rfl⟩

/-- Control: the reading not taken. One fault is not both meant and accidental. -/
theorem dead_if_all_joined : DeadRule (rok .allJoined) := by
  intro s ⟨_, _, ⟨_, h⟩, h'⟩
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih4267
