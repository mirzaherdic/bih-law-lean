import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2026 (rejected): the risk premium of an enterprise by its Z-score class: the percentages of the Z-score table and the rates of the matrix (FBiH Pravilnik o postupku izdavanja garancija, Prilog 2, Član 3)

Formalized in MH-1449.

Pravilnik o postupku izdavanja garancija (Službene novine Federacije BiH 98/25), Prilog 2:
* Član 3, Z-score table, column 'Premija rizika': Visoka 'Bazna stopa - 20%', Prihvatljiva 'Bazna stopa', Granična 'Bazna stopa +10%', Loša
  'Bazna stopa +20%', Vrlo loša 'Bazna stopa +30%';
* Član 3 st. 1: 'Stopa premije rizika se utvrđuje prema sljedećoj matrici: …', a rate for each class and maturity;
* Član 1 st. 3: 'Premija rizika se utvrđuje na osnovu procjene kreditne sposobnosti i ročnosti garantiranog duga, primjenom klasifikacijskih
  kriterija i pripadajućih matrica iz ovog priloga.'

**The reading** (`Reading`): what 'bazna stopa' is.
* `.ownRow`: the matrix's rate for the enterprise's own class; the table then adjusts it. This is how the annex uses the words: Član 2 st. 4 and
  Član 4 st. 4 speak of 'baznu stopu premije rizika utvrđenu prema klasifikaciji iz stava (2) ovog člana', and st. 2 is there the matrix with a
  rate for each class. Član 3 st. 3 has the same sentence (its 'stava (4)' is a wrong number: st. 4 is the time limit). So the base rate is set by
  classification and differs by class, and the matrix's rate is a step that a further percentage may follow (st. 2 and 3), not the final premium.
* `.acceptableRow`: the rate of the class whose premium is just 'Bazna stopa', with the matrix's rate as the final premium. The candidate took
  this one.

On the first reading every enterprise can be charged so that both provisions are honoured (`not_genuine`); only the second makes them collide
(`clash_if_acceptableRow`). For the second speaks that the first counts the class twice ('Vrlo loša', under five years: 2,00 % and 30 % more,
2,60 %); that is a result one may criticise, not a contradiction. The class 'Granična' has no row in the matrix (BIH-2007), so no pair arises
for it and it is left out of `Class`.
-/

namespace BihLaw.Findings.Bih2026

/-- The classes that both the table and the matrix have. -/
inductive Class where
  | visoka
  | prihvatljiva
  | losa
  | vrloLosa
  deriving Repr, DecidableEq

/-- 'Ročnost' in years: '< 5', '5 do 10', '10 do 15', '15 do 25'. -/
inductive Maturity where
  | under5
  | from5to10
  | from10to15
  | from15to25
  deriving Repr, DecidableEq

structure Enterprise where
  cls : Class
  maturity : Maturity
  deriving Repr

/-- Rates in ten-thousandths of a per cent (1,00 % is 10000). -/
structure Charge where
  /-- The 'bazna stopa'. -/
  base : Nat
  /-- The rate finally charged, before any reduction under st. 2. -/
  premium : Nat
  deriving Repr

inductive Reading where
  | ownRow
  | acceptableRow
  deriving Repr, DecidableEq

/-- The matrix of Član 3 st. 1, in hundredths of a per cent. -/
def matrix : Class → Maturity → Nat
  | .visoka, .under5 => 75
  | .visoka, .from5to10 => 90
  | .visoka, .from10to15 => 110
  | .visoka, .from15to25 => 130
  | .prihvatljiva, .under5 => 100
  | .prihvatljiva, .from5to10 => 120
  | .prihvatljiva, .from10to15 => 140
  | .prihvatljiva, .from15to25 => 160
  | .losa, .under5 => 150
  | .losa, .from5to10 => 175
  | .losa, .from10to15 => 200
  | .losa, .from15to25 => 225
  | .vrloLosa, .under5 => 200
  | .vrloLosa, .from5to10 => 225
  | .vrloLosa, .from10to15 => 250
  | .vrloLosa, .from15to25 => 275

/-- The column 'Premija rizika' of the Z-score table, in per cent of the base rate. -/
def percent : Class → Nat
  | .visoka => 80
  | .prihvatljiva => 100
  | .losa => 120
  | .vrloLosa => 130

def src : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku izdavanja garancija",
    gazette := "Službene novine Federacije BiH 98/25", article := "Prilog 2" }

/-- Član 3 st. 1. Compliant: the matrix's rate of the class is the base rate (`.ownRow`) or the final premium (`.acceptableRow`). -/
def matrixRule (r : Reading) : Norm Enterprise Charge :=
  { source := src
    enacted := 20251225
    scope := fun _ => True
    deontic := .duty fun e c =>
      match r with
      | .ownRow => c.base = matrix e.cls e.maturity * 100
      | .acceptableRow => c.premium = matrix e.cls e.maturity * 100 }

/-- The Z-score table. Compliant: the premium is the class's percentage of the base rate; on `.acceptableRow` the base rate is that of the row
'Prihvatljiva'. -/
def tableRule (r : Reading) : Norm Enterprise Charge :=
  { source := src
    enacted := 20251225
    scope := fun _ => True
    deontic := .duty fun e c =>
      c.premium * 100 = c.base * percent e.cls ∧ (r = .acceptableRow → c.base = matrix .prihvatljiva e.maturity * 100) }

/-- With the base rate as the annex uses the words, both provisions can be honoured for every class and maturity. -/
theorem not_genuine : ¬ GenuineConflict (matrixRule .ownRow) (tableRule .ownRow) :=
  fun ⟨e, ⟨_, _, h⟩, _⟩ =>
    h ⟨matrix e.cls e.maturity * 100, matrix e.cls e.maturity * percent e.cls⟩
      ⟨rfl, (Nat.mul_right_comm _ _ _), fun hr => Reading.noConfusion hr⟩

/-- Only on the other reading do they collide: 'Vrlo loša', under five years, 2,00 % by the matrix and 1,30 % by the table. -/
theorem clash_if_acceptableRow : GenuineConflict (matrixRule .acceptableRow) (tableRule .acceptableRow) :=
  ⟨⟨.vrloLosa, .under5⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun c ⟨h1, h2, h3⟩ => by
      have h1' : c.premium = 200 * 100 := h1
      have h2' : c.premium * 100 = c.base * 130 := h2
      have h3' : c.base = 100 * 100 := h3 rfl
      omega⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2026
