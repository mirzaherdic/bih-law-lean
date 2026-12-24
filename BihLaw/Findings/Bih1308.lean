import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal
import BihLaw.Patterns.Numeric

/-!
# BIH-1308: severance of a ŽZH civil servant dismissed in the revision with exactly five years of insurance service: coefficient 1,33 ('do 5 godina') vs 2,00 ('od 5 do 10 godina') (Zakon o državnim službenicima čl. 78 st. 2 tač. a, b)

Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (Narodne novine Županije
Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13, the amendments applied in `corpus/`; none touches čl. 75 to 80). Formalized in
MH-990, on the endpoint reading of BIH-0804.

The texts.
* Čl. 78 st. 1: 'Službenik u tijelu državne službe kojem, u smislu članka 75. ovog Zakona, prestane radni odnos ima pravo na
  otpremninu u visini njegove neto mjesečne plaće …'.
* Čl. 78 st. 2: 'Otpremnina iz stavka 1. ovog članka, isplaćuje se državnom službeniku za ukupan radni staž osiguranja, a
  utvrđuje se tako da se prosječna plaća iz stavka 1. ovog članka, pomnoži sa koeficijentom, i to za: Radni staž osiguranja
  Koeficijent a) do 5 godina 1,33 b) od 5 do 10 godina 2,00 c) od 10 do 20 godina 2,66 d) preko 20 godina 3,00'.

**Does it still govern a case?** Decided first, as the issue asks: that cannot be excluded, and the text is in force.
* The revision concerns servants employed on 18. 11. 2008 whose revision was not finished (čl. 75 st. 1), and čl. 77 has it done
  'najkasnije u roku od godinu dana'. So the cases belong almost all to 2008 and 2009. But čl. 77 is a duty of the
  Agency with no consequence for a late decision, and čl. 78 does not repeat it as a condition: an employment ended late 'u
  smislu članka 75.' is under čl. 78 all the same. Whether any revision is still open was not found out.
* No law ended čl. 78 as such. The pay law 14/26 čl. 57 st. 1 tač. f ended, from 1. 6. 2026, the provisions 'koje se odnose
  na plaće i naknade državnih službenika u županijskim tijelima državne službe'; the pay law counts severance among the
  'naknade' (čl. 11 st. 1 tač. g). Its čl. 58 lets procedures begun before it entered into force (18. 6. 2026) end under the older
  rules. Read at its widest, this takes cantonal servants out for procedures begun since (`ended`), and leaves
  municipal and city servants (čl. 1 st. 1) untouched. The witness is a municipal servant; the collision there does not depend
  on the date (`collide_municipal`).
* This is the difference from BIH-0711, rejected because a later law had ended both of its provisions for everyone.

Readings the proof rests on.
* 'Do 5 godina' and 'od 5 do 10 godina' both include five years (as in BIH-0804). The table supports it for 'do': its last row is
  'preko 20 godina', so exactly 20 years have a row only if 'od 10 do 20 godina' includes 20. Read 'do 5' as below five and
  the collision disappears (`apart_if_exclusive`): the finding's doubt.
* One severance is fixed, by one coefficient.

What does not decide it. Two rows of one paragraph; they cross (four years: the first only; six: the second only). The act
has no most-favourable-right clause; čl. 54 applies the labour law only 'osim ako ovim Zakonom nije drugačije utvrđeno'.

Modelling choices. Service in whole months; the coefficient in hundredths.
-/

namespace BihLaw.Findings.Bih1308

open BihLaw BihLaw.Patterns

/-- A civil servant whose severance pay is being fixed. -/
structure Servant where
  /-- The employment ended in the revision, 'u smislu članka 75.' (čl. 78 st. 1). -/
  endedInRevision : Bool
  /-- The body is cantonal; otherwise municipal or of a city (čl. 1 st. 1). -/
  cantonalBody : Bool
  /-- The day the procedure for the severance began (pay law čl. 58). -/
  begun : Date
  /-- Total insurance service ('ukupan radni staž osiguranja'). -/
  service : Qty .month
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13", article }

/-- Pay law 14/26 čl. 57 st. 1 tač. f: "[Danom primjene ovoga Zakona prestaju važiti:] odredbe Zakona o državnim službenicima …
koje se odnose na plaće i naknade državnih službenika u županijskim tijelima državne službe", with čl. 58: "Svi postupci za
ostvarivanje naknada i drugih materijalnih prava započeti prije stupanja na snagu ovoga Zakona, okončat će se po odredbama
propisa po kojim su započeti." Read as reaching the severance of čl. 78, the widest reading. -/
def ended : Exception Servant :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke",
        gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article := "čl. 57 st. 1 tač. f, čl. 58" }
    holds := fun s => s.cantonalBody = true ∧ (⟨2026, 6, 18⟩ : Date) ≤ s.begun }

/-- A row of the table of čl. 78 st. 2.

Conditions encoded: the employment ended in the revision of čl. 75; the length of insurance service. Exception: `ended`.
Compliant: the severance is fixed with the coefficient of the row, in hundredths. -/
def row (item : String) (band : Band .month) (coefficient : Nat) : Norm Servant Nat :=
  { source := src ("čl. 78 st. 2 tač. " ++ item)
    enacted := 20081118
    scope := fun s => s.endedInRevision = true ∧ band.Contains s.service
    exceptions := [ended]
    deontic := .duty fun _ c => c = coefficient }

/-- Čl. 78 st. 2 tač. a: "do 5 godina 1,33", five included. -/
def upToFive : Norm Servant Nat := row "a" { lower := .none, upper := .atMost (years 5) } 133

/-- Čl. 78 st. 2 tač. b: "od 5 do 10 godina 2,00", both ends included. -/
def fiveToTen : Norm Servant Nat := row "b" { lower := .atLeast (years 5), upper := .atMost (years 10) } 200

/-- Čl. 78 st. 2 tač. c: "od 10 do 20 godina 2,66", both ends included. -/
def tenToTwenty : Norm Servant Nat := row "c" { lower := .atLeast (years 10), upper := .atMost (years 20) } 266

/-- A municipal civil servant dismissed in the revision, by the day the procedure began and the years of service. -/
def municipal (day : Date) (n : Nat) : Servant :=
  { endedInRevision := true, cantonalBody := false, begun := day, service := years n }

/-- Two rows with different coefficients collide for a municipal servant whose service is in both. -/
theorem collide_rows {i₁ i₂ : String} {b₁ b₂ : Band .month} {c₁ c₂ : Nat} (day : Date) (n : Nat)
    (h₁ : b₁.Contains (years n)) (h₂ : b₂.Contains (years n)) (hne : c₁ ≠ c₂) :
    Collide (row i₁ b₁ c₁) (row i₂ b₂ c₂) (municipal day n) := by
  have hx : ∀ e ∈ [ended], ¬ e.holds (municipal day n) := by
    intro e he
    rw [List.mem_singleton] at he
    subst he
    exact fun h => Bool.noConfusion h.1
  exact ⟨⟨⟨rfl, h₁⟩, hx⟩, ⟨⟨rfl, h₂⟩, hx⟩, fun _ h => hne (h.1.symm.trans h.2)⟩

/-- Whenever the procedure began, the first two rows collide at exactly five years for a municipal servant. -/
theorem collide_municipal (day : Date) : Collide upToFive fiveToTen (municipal day 5) :=
  collide_rows day 5 ⟨trivial, by decide⟩ ⟨by decide, by decide⟩ (by decide)

/-- A day within the year of čl. 77. -/
def inTheYear : Date := ⟨2009, 6, 1⟩

/-- The witness in words: the Agency finds in June 2009 that a municipal civil servant with exactly five years of insurance
service does not meet the conditions, and the employment ends. Five years are 'do 5 godina', coefficient 1,33, and 'od 5 do 10
godina', 2,00. One severance is fixed. One paragraph, neither row narrower, no clause on priority. -/
theorem conflict : GenuineConflict upToFive fiveToTen :=
  genuine_of_one_act (collide_municipal inTheYear) rfl
    (t₁ := municipal inTheYear 4) (t₂ := municipal inTheYear 6)
    ⟨rfl, trivial, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same at exactly ten years: 2,00 against 2,66. -/
theorem conflict_at_ten : GenuineConflict fiveToTen tenToTwenty :=
  genuine_of_one_act
    (collide_rows inTheYear 10 ⟨by decide, by decide⟩ ⟨by decide, by decide⟩ (by decide)) rfl
    (t₁ := municipal inTheYear 6) (t₂ := municipal inTheYear 15)
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- What the pay law may have ended: for a cantonal servant and a procedure begun on 18. 6. 2026 or later, no genuine
conflict, on the reading of `ended`. -/
theorem not_genuine_cantonal_since (s : Servant) (hc : s.cantonalBody = true) (hd : (⟨2026, 6, 18⟩ : Date) ≤ s.begun) :
    ¬ GenuineConflictAt upToFive fiveToTen s :=
  fun hg => not_collide_of_defeated_left ⟨ended, List.mem_singleton.mpr rfl, hc, hd⟩ hg.1

/-- Control, the other reading: with 'do 5 godina' read as below five years the first two rows never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.none, .below (years 5)⟩ : Band .month)
    ⟨.atLeast (years 5), .atMost (years 10)⟩ :=
  Band.halfOpen_disjoint _ _ _

end BihLaw.Findings.Bih1308
