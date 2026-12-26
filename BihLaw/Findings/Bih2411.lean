import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2411: values of the pay coefficients and the allowances of BPK police officers by a special law (čl. 107 st. 1) vs the Government's decree on pay, allowances and the pay slip (čl. 141 tač. f): no conflict, a decree that leaves the values to the special law honours both

Rejected in MH-1819.

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 –
ispravka, 2/21 – ispravka, 11/21):
* čl. 107 st. 1: 'Posebnim zakonom utvrđuje se vrijednost koeficijenata za platne razrede iz člana 97. ovog Zakona, te kriteriji, uvjeti i
  iznosi naknada iz članova 103. i 106. ovog Zakona.' St. 2: the right to a 'platna lista'.
* čl. 141 tač. f: 'U roku od šest mjeseci od dana stupanja na snagu ovog Zakona, Vlada Kantona donijet će uredbe o: … plaćama, naknadama i
  platnoj listi (član 107).'
* čl. 97 st. 1: the common base 'koju određuje Vlada Kantona'. St. 3: the value of the coefficients 'utvrđuje nadležni organ propisom iz
  člana 107'.
* čl. 102, 104, 105: compensation of pay, severance and funeral costs, allowances čl. 107 st. 1 does not name.

**Why the decree can be one that leaves the values to the special law.**
* Čl. 141 tač. f names what the decree is about. It does not say that the decree sets the coefficients or the amounts, as the law of
  another canton says of its bylaw (Zakon o policijskim službenicima Unsko-sanskog kantona čl. 95: 'Vlada Kantona podzakonskim aktom
  utvrđuje koeficijente za činove').
* Such a decree has matter of its own under each of its three heads: the base, which čl. 97 st. 1 gives the Government; how pay is
  calculated and paid out; how the allowances, also those of čl. 102, 104 and 105, are claimed and paid; the form of the pay slip.
* Čl. 97 st. 3 points to 'propis iz člana 107', and čl. 107 names one act for the values, the special law.

What the rejection does not say: that the decree actually adopted (6/22, 16/23) keeps to this. It sets the coefficients itself (čl. 8), which
is a defect of the decree against čl. 107 st. 1 (`BihLaw.Findings.Bih3236`), not a clash of the law's two provisions.

Modelling choices.
* Conduct: which of the matters each of the two acts regulates, once both organs have acted.
* Čl. 107 st. 1 is taken in full: the special law sets the two matters **and** the decree does not set them.
* Čl. 141 tač. f is taken in full: the decree regulates something under each of its three heads. Its time limit is left out: the decree
  so described does not have to wait for the special law.
* `collide_if_decree_sets_values` shows what the rejection rests on: read as ordering the Government to set the values, čl. 141 tač. f would
  collide with čl. 107 st. 1.
-/

namespace BihLaw.Findings.Bih2411

open BihLaw BihLaw.Patterns

/-- The heads of čl. 141 tač. f. -/
inductive Head where
  /-- 'plaćama' -/
  | pay
  /-- 'naknadama' -/
  | allowances
  /-- 'platnoj listi' -/
  | paySlip
  deriving DecidableEq, Repr

/-- The matters a rule on police pay can regulate. -/
inductive Matter where
  /-- 'vrijednost koeficijenata za platne razrede' (čl. 107 st. 1) -/
  | coefficientValues
  /-- 'kriteriji, uvjeti i iznosi naknada iz članova 103. i 106.' (čl. 107 st. 1) -/
  | allowanceTerms
  /-- the common base (čl. 97 st. 1) -/
  | base
  /-- how pay is calculated and paid out -/
  | payProcedure
  /-- how allowances are claimed and paid -/
  | allowanceProcedure
  /-- the form of the pay slip (čl. 107 st. 2) -/
  | slipForm
  deriving DecidableEq, Repr

/-- The head a matter falls under. -/
def Matter.head : Matter → Head
  | .coefficientValues => .pay
  | .allowanceTerms => .allowances
  | .base => .pay
  | .payProcedure => .pay
  | .allowanceProcedure => .allowances
  | .slipForm => .paySlip

/-- The matters čl. 107 st. 1 reserves to the special law. -/
def Matter.reserved : Matter → Bool
  | .coefficientValues => true
  | .allowanceTerms => true
  | _ => false

/-- What the two acts regulate. -/
structure Rules where
  bySpecialLaw : Matter → Bool
  byDecree : Matter → Bool

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- Čl. 107 st. 1 (quoted above): the reserved matters are set by the special law, and not by the decree.

No condition: the values are to be set for the police officers of the canton (the one situation). -/
def bySpecialLaw : Norm Unit Rules :=
  { source := bpkSource "čl. 107 st. 1"
    enacted := 20191113
    scope := fun _ => True
    deontic := .duty fun _ r => ∀ m, m.reserved = true → r.bySpecialLaw m = true ∧ r.byDecree m = false }

/-- Čl. 141 tač. f (quoted above): the Government adopts a decree on pay, allowances and the pay slip.

No condition: a standing order to the Government. -/
def governmentDecree : Norm Unit Rules :=
  { source := bpkSource "čl. 141 tač. f"
    enacted := 20191113
    scope := fun _ => True
    deontic := .duty fun _ r => ∀ h : Head, ∃ m, m.head = h ∧ r.byDecree m = true }

/-- A special law with the reserved matters and a decree with all the others. -/
def divided : Rules := { bySpecialLaw := Matter.reserved, byDecree := fun m => !m.reserved }

/-- Both are honoured by that division. -/
theorem compatible (u : Unit) : ¬ Collide bySpecialLaw governmentDecree u := by
  intro h
  refine h.2.2 divided ⟨?_, ?_⟩
  · intro m hm
    exact ⟨hm, by show (!m.reserved) = false; rw [hm]; rfl⟩
  · intro hd
    cases hd
    · exact ⟨.base, rfl, rfl⟩
    · exact ⟨.allowanceProcedure, rfl, rfl⟩
    · exact ⟨.slipForm, rfl, rfl⟩

/-- So the two provisions are in no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict bySpecialLaw governmentDecree := not_genuine_of_no_collide compatible

/-- The reading not taken: čl. 141 tač. f as ordering the Government to set the values itself. -/
def decreeSetsValues : Norm Unit Rules :=
  { governmentDecree with deontic := .duty fun _ r => ∀ m, m.reserved = true → r.byDecree m = true }

/-- On that reading the two would collide: the rejection rests on čl. 141 tač. f not saying who sets the values. -/
theorem collide_if_decree_sets_values (u : Unit) : Collide bySpecialLaw decreeSetsValues u := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro r ⟨h₁, h₂⟩
  have a : r.byDecree .coefficientValues = false := (h₁ .coefficientValues rfl).2
  have b : r.byDecree .coefficientValues = true := h₂ .coefficientValues rfl
  rw [a] at b
  cases b

end BihLaw.Findings.Bih2411
