import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0970: a loss of the cantonal health insurance institute that arose for objective reasons: covered from the cantonal budget 'u skladu sa raspoloživim sredstvima' (TK Zakon o Zavodu zdravstvenog osiguranja čl. 12 st. 3) vs 'u iznosu koji nedostaje' (FBiH Zakon o zdravstvenom osiguranju čl. 108)

Formalized in MH-888.

Tuzlanski kanton: Zakon o Zavodu zdravstvenog osiguranja Tuzlanskog kantona (Službene novine Tuzlanskog kantona 14/99,
15/13, 7/15, 14/16; amendments applied in `corpus/`, no official consolidated text). Federation: Zakon o zdravstvenom
osiguranju (Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22; likewise).

**Amount or timing (`Reading`).** The theorem rests on `.amount`: 'u skladu sa raspoloživim sredstvima u budžetu Kantona'
limits how much of the loss the budget covers.
* The words qualify 'pokrit će se' and name no instalment, later year or postponed payment.
* The paragraph's history. 14/99 printed st. 3 as: 'Ukoliko Vlada Kantona utvrdi da su gubici Kantonalnog zavoda nastali iz
  objektivnih razloga, gubici se pokrivaju iz budžeta Kantona, kao pomoć za likvidnost u iznosu koji nedostaje.' (the
  Bosnian text in the issue), the federal formula. 14/16 čl. 1 took 'u iznosu koji nedostaje' out and put the available
  funds in its place: the measure of the amount was exchanged, not a date added.
On `.timing` (the words say only that a payment waits for funds, the whole loss being covered in the end) nothing collides:
`no_collision_timing`.

Modelling choices.
* Situation: the institute's loss after its own income and reserve (KM), the funds available in the cantonal budget for it
  (after any change of the budget the canton makes), whether the Government has established objective reasons, and whether
  these are a declared natural disaster beyond the institute's influence. The Government's finding is an act that has been
  made, not an open term. For a disaster it is the same finding under both laws; the cantonal st. 4 is narrower elsewhere.
* Conduct: what the budget pays towards the loss at once and later. The federal law sets no date.
* Two legal orders. The cantonal law refers to the federal one for the institute's rights and duties (čl. 3 st. 1) and its
  funds (čl. 9 st. 1), but no clause of čl. 12 gives way to it, and the federal čl. 108 leaves nothing to cantonal law:
  `unsettled_of_order_ne`. No constitutional priority clause is encoded (as in BIH-0458).
-/

namespace BihLaw.Findings.Bih0970

open BihLaw

/-- A loss of the cantonal institute at the end of a year. -/
structure Loss where
  /-- What is still missing after the institute's regular income and reserve (KM). -/
  missing : Nat
  /-- Funds available for it in the cantonal budget (KM). -/
  available : Nat
  /-- The Government has established that the loss arose for objective reasons ('Ukoliko Vlada Kantona utvrdi'). -/
  objectiveEstablished : Bool
  /-- They are circumstances beyond the institute's influence, from a declared natural disaster (TK čl. 12 st. 4). -/
  declaredDisaster : Bool
  deriving Repr

/-- What the cantonal budget pays towards the loss (KM). -/
structure Cover where
  now : Nat
  later : Nat
  deriving Repr

/-- What 'u skladu sa raspoloživim sredstvima u budžetu Kantona' limits. -/
inductive Reading where
  /-- how much of the loss is covered -/
  | amount
  /-- only when it is paid -/
  | timing
  deriving DecidableEq, Repr

def tkSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o Zavodu zdravstvenog osiguranja Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 14/99, 15/13, 7/15, 14/16", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- TK čl. 12 st. 3 (14/16, in force 27 December 2016): "Ukoliko Vlada Kantona utvrdi da je višak rashoda nad prihodima
nastao iz objektivnih razloga i da se nije mogao podmiriti iz redovnih prihoda i rezerve Kantonalnog zavoda, pokrit će se
iz budžeta Kantona u skladu sa raspoloživim sredstvima u budžetu Kantona." St. 4: "Pod objektivnim razlozima iz stava 3.
ovog člana, podrazumijevaju se okolnosti na koje Kantonalni zavod nije mogao uticati, a nastale su usljed stanja prirodne
nesreće i/ ili elementarne nepogode proglašenih od strane nadležnih organa u skladu sa zakonom."

Conditions encoded: the Government's finding; objective reasons as st. 4 defines them; a loss that income and reserve do
not cover. Compliant on `.amount`: the budget covers the loss as far as the available funds reach (the proof uses only that
it covers no more than they allow). On `.timing`: no more than the available funds at once, the whole loss in the end. -/
def cantonal (r : Reading) : Norm Loss Cover :=
  { source := tkSrc "čl. 12 st. 3"
    enacted := 20161227
    scope := fun s => s.objectiveEstablished = true ∧ s.declaredDisaster = true ∧ 0 < s.missing
    deontic := .duty fun s c => match r with
      | .amount => c.now + c.later = min s.missing s.available
      | .timing => c.now ≤ s.available ∧ c.now + c.later = s.missing }

/-- FBiH čl. 108: "Ukoliko vlada kantona utvrdi da su gubici kantonalnog zavoda osiguranja nastali iz objektivnih
okolnosti, gubici se pokrivaju iz budžeta kantona kao pomoć za likvidnost u iznosu koji nedostaje."

Conditions encoded: the Government's finding; a loss with an amount missing. Compliant: the budget covers the amount that is
missing. -/
def federal : Norm Loss Cover :=
  { source := fbihSrc "čl. 108"
    enacted := 19980102
    scope := fun s => s.objectiveEstablished = true ∧ 0 < s.missing
    deontic := .duty fun s c => c.now + c.later = s.missing }

/-- Whenever both norms govern and the available funds are smaller than the missing amount, they collide. -/
theorem collide_of (s : Loss) (ho : s.objectiveEstablished = true) (hd : s.declaredDisaster = true)
    (h : s.available < s.missing) : Collide (cantonal .amount) federal s := by
  have hm : 0 < s.missing := by omega
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨ho, hd, hm⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c.now + c.later = min s.missing s.available := h1
  have h2' : c.now + c.later = s.missing := h2
  omega

/-- Witness (hypothetical amounts): 5 000 000 KM missing, 2 000 000 KM available. -/
def witness : Loss :=
  { missing := 5000000, available := 2000000, objectiveEstablished := true, declaredDisaster := true }

/-- The witness in words: after a declared flood the institute ends the year with 5 000 000 KM that its income and reserve do
not cover; the Government establishes that the loss arose for that reason; the cantonal budget has 2 000 000 KM available.
Under the cantonal law the budget covers 2 000 000 KM, under the federal law 5 000 000 KM. Two legal orders, neither norm
yields: genuine, on the reading that the available funds limit the amount. -/
theorem conflict : GenuineConflict (cantonal .amount) federal :=
  ⟨witness, collide_of witness rfl rfl (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if the words govern only when the money is paid, both can always be met. -/
theorem no_collision_timing (s : Loss) : ¬ Collide (cantonal .timing) federal s := by
  intro ⟨_, _, h⟩
  have e : min s.missing s.available + (s.missing - min s.missing s.available) = s.missing := by omega
  exact h ⟨min s.missing s.available, s.missing - min s.missing s.available⟩ ⟨⟨by show min _ _ ≤ _; omega, e⟩, e⟩

/-- Control: where the available funds suffice, both ask for the same cover. -/
theorem no_collision_funds_suffice (s : Loss) (hs : s.missing ≤ s.available) :
    ¬ Collide (cantonal .amount) federal s := by
  intro ⟨_, _, h⟩
  exact h ⟨s.missing, 0⟩ ⟨by show s.missing + 0 = min _ _; omega, rfl⟩

end BihLaw.Findings.Bih0970
