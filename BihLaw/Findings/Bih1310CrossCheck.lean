import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1310, cross-check (MH-1281)

Second formalization, written without reading `BihLaw.Findings.Bih1310` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1281 and the texts in `corpus/`.

**The texts.**

* ZDK Zakon o plaćama i naknadama policijskih službenika (13/17, 4/22, 4/24, 16/25) čl. 7 st. 3: "Plaća iz stava (2) ovog
  člana povećava se za 0,6% za svaku punu godinu radnog staža, s tim da ukupno povećanje po ovom osnovu ne može biti veće
  od 20%." The rate was 0,5% until 4/24. Čl. 2 tač. a: the officer is one employed in the Police Administration of the
  cantonal Ministry.
* FBiH Zakon o plaćama i naknadama policijskih službenika (45/10) čl. 7 st. 3: "Plaća iz stava 2. ovog člana se povećava za
  0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne može biti veće od 20 %."
* The same law, čl. 31 st. 1: "Visina i način ostvarivanja plaća, naknada, dodataka na plaću, koeficijenti i platni razredi
  policijskih službenika u kantonalnim ministarstvima unutrašnjih poslova …, utvrdit će se kantonalnim propisom koji će
  sadržavati načela iz člana 4. ovog zakona i biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona."

**Readings.**

* Čl. 2 tač. 1 of the federal law limits 'policijski službenik' to the federal interior bodies, so čl. 7 st. 3 reaches a
  cantonal officer only through čl. 31 st. 1.
* 'Usklađen sa … čl. 7': čl. 7 st. 3 is a fixed figure, not a range ('povećava se za 0,5 %'), so a cantonal rule is in line
  with it when it gives the increase it gives. Where the federal law leaves the canton room it says so: čl. 33 (coefficients,
  between 80% and 90%) and čl. 34 (amount of the supplements and allowances). The seniority increase is neither: čl. 6 st. 1
  counts it into the basic salary, and the supplement is that of čl. 10. The conflict needs only that the increase may not
  exceed the federal one (`conflict_as_ceiling`); it would fall only if 0,5% were a mere minimum, which the text does not say.
* The increase is counted in tenths of a percent of the salary of st. 2: 0,6% is 6, 20% is 200.

**After the comparison (MH-1281).** The first module holds 'usklađen' to be an open term, and it is right that the text
does not decide it: čl. 31 st. 1 leaves the 'visina' of pay to the canton, and it asks for alignment with čl. 9 in the same
words, though čl. 33 lets the canton set other coefficients. So `conflict` here holds on the reading above, not on the text
alone; `compatible_if_minimum`, added after the comparison, is the other side. The finding stays a candidate.
-/

namespace BihLaw.Findings.Bih1310CrossCheck

open BihLaw

/-- The body in which the police officer is employed. -/
inductive Organ where
  /-- Uprava policije of the Ministry of the Interior of Zeničko-dobojski kanton -/
  | upravaPolicijeZDK
  /-- the interior ministry of another canton -/
  | drugoKantonalnoMinistarstvo
  /-- an interior body of the Federation -/
  | federalniOrgan
  deriving Repr, DecidableEq

/-- The monthly pay of a police officer is computed. -/
structure Situation where
  organ : Organ
  /-- full years of service ('puna godina radnog staža') -/
  punihGodina : Nat
  /-- the month the pay is for, `YYYYMM` -/
  mjesec : Nat
  deriving Repr, DecidableEq

/-- `stopa` for each full year, together at most 20%, in tenths of a percent. -/
def povecanje (stopa godina : Nat) : Nat := min (stopa * godina) 200

/-- ZDK čl. 7 st. 3 as amended by 4/24: an officer of the cantonal Police Administration (čl. 2 tač. a), with at least one
full year of service, for pay from January 2024 (4/24 applies from 1. 1. 2024). -/
def kanton : Norm Situation Nat where
  source :=
    { jurisdiction := .canton "Zeničko-dobojski", rank := .law
      act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona"
      gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25", article := "čl. 7 st. 3" }
  enacted := 20240224
  scope s := s.organ = .upravaPolicijeZDK ∧ 1 ≤ s.punihGodina ∧ 202401 ≤ s.mjesec
  deontic := .duty fun s c => c = povecanje 6 s.punihGodina

/-- FBiH čl. 31 st. 1 with čl. 7 st. 3: the pay of an officer of a cantonal ministry ('u kantonalnim ministarstvima
unutrašnjih poslova'), with at least one full year of service; the law is in force from 30. 7. 2010 (čl. 41). -/
def federacija : Norm Situation Nat where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 45/10", article := "čl. 31 st. 1; čl. 7 st. 3" }
  enacted := 20100730
  scope s := s.organ ≠ .federalniOrgan ∧ 1 ≤ s.punihGodina ∧ 201008 ≤ s.mjesec
  deontic := .duty fun s c => c = povecanje 5 s.punihGodina

/-- An officer of the ZDK Police Administration with ten full years of service, paid for November 2025. -/
def svjedok : Situation := ⟨.upravaPolicijeZDK, 10, 202511⟩

/-- The canton increases the witness's salary by 6%, the federal law asks for 5%. No clause orders the two laws, which are of
different legal orders. -/
theorem conflict : GenuineConflict kanton federacija := by
  refine ⟨svjedok, ⟨⟨⟨rfl, by decide, by decide⟩, by intro e he; cases he⟩,
      ⟨⟨by decide, by decide, by decide⟩, by intro e he; cases he⟩, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h1, h2⟩
  have e1 : povecanje 6 svjedok.punihGodina = 60 := by decide
  have e2 : povecanje 5 svjedok.punihGodina = 50 := by decide
  have h1' := h1.trans e1
  have h2' := h2.trans e2
  omega

/-- The federal rule read only as a maximum. -/
def federacijaNajvise : Norm Situation Nat :=
  { federacija with deontic := .duty fun s c => c ≤ povecanje 5 s.punihGodina }

/-- The conflict stands also when 'usklađen' forbids only more than the federal increase. -/
theorem conflict_as_ceiling : GenuineConflict kanton federacijaNajvise := by
  refine ⟨svjedok, ⟨⟨⟨rfl, by decide, by decide⟩, by intro e he; cases he⟩,
      ⟨⟨by decide, by decide, by decide⟩, by intro e he; cases he⟩, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h1, h2⟩
  have e1 : povecanje 6 svjedok.punihGodina = 60 := by decide
  have e2 : povecanje 5 svjedok.punihGodina = 50 := by decide
  have h1' := h1.trans e1
  have h2' := Nat.le_trans h2 (Nat.le_of_eq e2)
  omega

/-- Added after the comparison: with 0,5% read as a minimum, the cantonal increase honours both laws in every situation. -/
theorem compatible_if_minimum (s : Situation) :
    ¬ Collide kanton { federacija with deontic := .duty fun s c => povecanje 5 s.punihGodina ≤ c } s := by
  intro ⟨_, _, h⟩
  refine h (povecanje 6 s.punihGodina) ⟨rfl, ?_⟩
  show povecanje 5 s.punihGodina ≤ povecanje 6 s.punihGodina
  unfold povecanje
  omega

/-- The rules differ exactly from the first to the 39th full year; from the 40th both reach 20%. -/
theorem differ_iff (g : Nat) : povecanje 6 g ≠ povecanje 5 g ↔ 1 ≤ g ∧ g < 40 := by
  unfold povecanje
  omega

end BihLaw.Findings.Bih1310CrossCheck
