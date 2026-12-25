import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1410, cross-check (MH-1343)

Second formalization, written without reading `BihLaw.Findings.Bih1410` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**The cantonal rule.** Zakon o policijskim službenicima Kantona Sarajevo (25/06, 4/08) čl. 86 tač. b: "radni staž:
plaća se uvećava za 0,6% za svaku punu godinu radnog staža, s tim da ukupno povećanje ne može biti veće od 20%."
The law of 2018 (38/18) repealed that law, but čl. 133 st. 2 keeps čl. 84 to 96 of it: "će se nastaviti primjenjivati
do donošenja Zakona o platama i naknadama policijskih službenika Kantona Sarajevo". The law of 2018 governs the
police officers "zaposlene u Upravi policije Ministarstva unutrašnjih poslova Kantona Sarajevo" (čl. 2 st. 1), those
of its employees "koji su ovlašteni da primjenjuju policijska ovlaštenja" (st. 2). In force from 21. 9. 2018.

**The federal rule.** Zakon o plaćama i naknadama policijskih službenika FBiH (45/10; in force from 30. 7. 2010):

* čl. 7 st. 3: "Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno
  povećanje ne može biti veće od 20 %." By čl. 2 st. 1 tač. 1 the law's own 'policijski službenik' is a federal one, so
  this article alone does not reach a cantonal officer.
* čl. 31 st. 1 does: "Visina i način ostvarivanja plaća, naknada, dodataka na plaću, koeficijenti i platni razredi
  policijskih službenika u kantonalnim ministarstvima unutrašnjih poslova …, utvrdit će se kantonalnim propisom koji
  će sadržavati načela iz člana 4. ovog zakona i biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona."
  čl. 35 gave the cantons 90 days for that regulation, over long before 2018.

**Readings.**

* 'usklađen sa … čl. … 7.': the cantonal rule on the seniority increase must give the increase of čl. 7 st. 3. That
  paragraph gives one figure for each year and a ceiling only for the total, so 0,5 % is not a ceiling or a floor under
  which a canton may choose. `clash_as_ceiling` shows the pair collides also if 0,5 % is read as the most a canton
  may give; only as a minimum would it not (`no_clash_as_floor`), and nothing in the paragraph says 'najmanje'.
* čl. 33 (basic pay in a canton at most 90 % of the federal, coefficients at least 80 %) concerns the coefficients and
  the basic pay, not the rate for years of service; čl. 34 leaves supplements ('dodaci') and allowances to the
  cantonal government, and the seniority increase is neither (čl. 6 st. 1, čl. 10 st. 1).
* Conduct is the total seniority increase applied, as a percentage of the salary it is added to, in basis points.
  Both articles call the base 'plaća'; the federal st. 3 names that of st. 2. The rates are compared, not KM amounts.
* 'puna godina radnog staža' is the same in both; nothing in either text gives it another meaning.

**Priority.** A cantonal and a federal norm: specialis and posterior do not reach across legal orders, and neither
text yields to the other (čl. 31 st. 1 demands alignment, it does not withdraw the cantonal rule).

**After the comparison** (added once the first module was read; the statements and proofs above and below are
unchanged). This module takes one reading of 'usklađen' as given: that it covers the rate. The first makes it an open
term, and the comparison finds that right: čl. 31 st. 1 leaves the 'visina' to the canton and asks for alignment with
čl. 9 in the same words, although čl. 33 lets the canton set its own coefficients. `conflict` therefore holds only on
that reading, and the finding stays a candidate.
-/

namespace BihLaw.Findings.Bih1410CrossCheck

open BihLaw BihLaw.Patterns

/-- The calculation of one police officer's monthly salary. -/
structure Situation where
  /-- employed in the Uprava policije of the Ministry of the Interior of Kanton Sarajevo (čl. 2 st. 1 of the law of
  2018), hence in a 'kantonalno ministarstvo unutrašnjih poslova' (federal čl. 31 st. 1) -/
  employedInPoliceOfMupKS : Bool
  /-- authorised to apply police powers (čl. 2 st. 2 of the law of 2018): a police officer -/
  authorisedPoliceOfficer : Bool
  /-- the day for which the salary is calculated, `YYYYMMDD` -/
  day : Nat
  /-- the Zakon o platama i naknadama policijskih službenika Kantona Sarajevo has been adopted (čl. 133 st. 2) -/
  cantonalPayLawAdopted : Bool
  /-- full years of service ('puna godina radnog staža') -/
  fullYears : Nat
  deriving Repr, DecidableEq

/-- Total increase at `rate` basis points a year, at most 20 %. -/
def increase (rate : Nat) (s : Situation) : Qty .basisPoint := ⟨min (rate * s.fullYears) 2000⟩

/-- čl. 86 tač. b of the law 25/06, 4/08, kept by čl. 133 st. 2 of the law of 2018. Conditions: a police officer (čl. 2
st. 2) employed in the Uprava policije (čl. 2 st. 1); the law of 2018 in force; the cantonal pay law not yet adopted.
Content: the salary is increased by 0,6 % for each full year, at most 20 %. -/
def cantonal : Norm Situation (Qty .basisPoint) :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)",
        gazette := "Službene novine Kantona Sarajevo 25/06, 4/08", article := "čl. 86 st. 1 tač. b" },
    scope := fun s => s.employedInPoliceOfMupKS = true ∧ s.authorisedPoliceOfficer = true ∧
      20180921 ≤ s.day ∧ s.cantonalPayLawAdopted = false,
    deontic := exactly (increase 60) }

/-- čl. 31 st. 1 with čl. 7 st. 3 of the federal law. Conditions: a police officer in a cantonal ministry of the
interior; the federal law in force. Content: the seniority increase set by the cantonal regulation is that of čl. 7
st. 3, 0,5 % for each full year, at most 20 %. -/
def federal : Norm Situation (Qty .basisPoint) :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 45/10", article := "čl. 31 st. 1; čl. 7 st. 3" },
    enacted := 20100730,
    scope := fun s => s.employedInPoliceOfMupKS = true ∧ s.authorisedPoliceOfficer = true ∧ 20100730 ≤ s.day,
    deontic := exactly (increase 50) }

/-- A police officer of Kanton Sarajevo with ten full years of service, salary of 1. 6. 2026. -/
def witness : Situation :=
  { employedInPoliceOfMupKS := true, authorisedPoliceOfficer := true, day := 20260601,
    cantonalPayLawAdopted := false, fullYears := 10 }

theorem collide : Collide cantonal federal witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩,
   Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
   clash_exactly (by decide)⟩

/-- An officer of the Kanton Sarajevo police with ten full years of service, while the cantonal pay law has not been
adopted: the kept cantonal article adds 6 % to the salary, the federal frame law requires a cantonal rule that adds
5 %. Different legal orders and no clause by which either gives way: genuine. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The two increases differ exactly from 1 to 39 full years: at none both are 0, from 40 both are 20 %. -/
theorem increases_differ_iff (s : Situation) :
    increase 60 s ≠ increase 50 s ↔ 1 ≤ s.fullYears ∧ s.fullYears < 40 := by
  simp only [ne_eq, Qty.ext_iff', increase]
  omega

/-- Control: the collision stays if the federal figure is read as the most a canton may give. -/
theorem clash_as_ceiling :
    Deontic.Clash (exactly (increase 60)) (atMost (increase 50)) witness := by
  rintro c ⟨h, h'⟩
  subst h
  exact absurd h' (by decide)

/-- Control: read as a minimum (which the text does not say), the federal figure would not collide. -/
theorem no_clash_as_floor (s : Situation) :
    ¬ Deontic.Clash (exactly (increase 60)) (atLeast (increase 50)) s := by
  intro h
  refine h (increase 60 s) ⟨rfl, ?_⟩
  simp only [Qty.le_def, increase]
  omega

/-- Control: once the cantonal pay law is adopted the kept article no longer applies (čl. 133 st. 2). -/
theorem no_collision_after_pay_law (s : Situation) (h : s.cantonalPayLawAdopted = true) :
    ¬ Collide cantonal federal s := by
  intro hc
  have := hc.1.1.2.2.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih1410CrossCheck
