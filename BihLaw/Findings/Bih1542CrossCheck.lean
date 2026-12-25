import BihLaw.Defeasible

/-!
# BIH-1542, cross-check (MH-1419)

Second formalization, written without reading `BihLaw.Findings.Bih1542` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1419 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 27 st. 3: "Plata iz stava (2) ovog člana se povećava za 0,6% (minuli rad) za svaku započetu godinu staža osiguranja, s
  tim da ukupno povećanje ne može biti veće od 24%."
* Federal law čl. 7 st. 3: "Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno
  povećanje ne može biti veće od 20 %."
* Federal law čl. 31 st. 1: "Visina i način ostvarivanja plaća … policijskih službenika u kantonalnim ministarstvima unutrašnjih
  poslova …, utvrdit će se kantonalnim propisom koji će sadržavati načela iz člana 4. ovog zakona i biti usklađen sa članom 3. stav 2.
  i čl. 6., 7. i 9. ovog zakona."
Both st. 2 name the same salary: basic pay, the supplement and the compensations.

**Reading.** Čl. 2 tač. 1 confines the law's 'policijski službenik' to federal officers; čl. 7 reaches the cantonal officer through čl. 31
st. 1. The duty is addressed to the canton's rule. The agreement is the canton's rule on the matter in fact, signed by its
Government; if it is no 'kantonalni propis', the pay it orders is still not one fixed by an aligned regulation. 'Usklađen' may be read
as 'the same' (`federal`) or, more loosely, as leaving the canton its own rate but not beyond the ceiling 'ne može biti veće od'
(`federalCeiling`). The conflict is proved on both.

**Conduct.** A number: by how many tenths of one percent the salary is increased for seniority.

**Priority.** Two legal orders; neither text yields to the other's. Agreement čl. 3 st. 3 ('primjenjuje se najpovoljnije pravo') makes the
agreement give way where a regulation gives more: written as an exception. It cannot free the canton from a federal law. Čl. 34
leaves to the cantonal government the amount of 'dodaci' and 'naknade'; the increase for seniority is neither, but part of čl. 7.

**After the comparison** (added once the blind module, commit 8f781878a, was compared with the first; no definition, theorem or proof
changed). The first module makes 'kantonalni propis' and 'usklađen' open terms, and the comparison finds that right. If the agreement is a
contract and no 'kantonalni propis', čl. 31 st. 1 does not bind it, so the sentence above that this makes no difference is wrong. And
the looser reading above still takes a figure, the ceiling, as binding; 'usklađen' may ask for the elements alone. Both theorems here
hold only on the readings they encode, so BIH-1542 stays a candidate, as BIH-1410 and BIH-1310 do.
-/

namespace BihLaw.Findings.Bih1542CrossCheck

open BihLaw

/-- An officer whose salary for a month is determined. -/
structure Situation where
  /-- a police officer employed in the Uprava policije of Kanton Sarajevo (law of 2018 čl. 2 st. 1 and 2; agreement čl. 1 and 2) -/
  officer : Bool
  /-- the pay is for a time in which the agreement is applied: 1. 1. 2026 to 31. 12. 2027 (čl. 81; at most three months longer, čl. 74 st. 2) -/
  agreementApplied : Bool
  /-- 'započeta godina staža osiguranja': years of insurance, a started one counted whole -/
  startedInsuranceYears : Nat
  /-- 'puna godina radnog staža': full years of service -/
  fullServiceYears : Nat
  deriving DecidableEq, Repr

/-- 0,6% for each started year of insurance, at most 24%, in tenths of one percent. -/
def agreementIncrease (s : Situation) : Nat := min (6 * s.startedInsuranceYears) 240

/-- The collective agreement of the police of Kanton Sarajevo. The corpus gives it the rank `bylaw`: the schema has none for an
agreement, and Zakon o radu čl. 141 st. 1 wants it 'u skladu sa zakonom i drugim propisima', so it stands below a law. -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 13/26"
    article := article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10"
    article := article }

/-- 0,5% for each full year of service, at most 20%, in tenths of one percent. -/
def federalIncrease (s : Situation) : Nat := min (5 * s.fullServiceYears) 200

/-- Agreement čl. 27 st. 3. Exception, čl. 3 st. 3: another regulation gives the officer more. -/
def agreement : Norm Situation Nat where
  source := kuSource "čl. 27 st. 3"
  scope s := s.officer = true ∧ s.agreementApplied = true
  exceptions := [⟨kuSource "čl. 3 st. 3", fun s => agreementIncrease s < federalIncrease s⟩]
  deontic := .duty fun s c => c = agreementIncrease s

/-- Federal law čl. 31 st. 1 with čl. 7 st. 3, 'usklađen' read as the same increase. -/
def federal : Norm Situation Nat where
  source := federalSource "čl. 31 st. 1, čl. 7 st. 3"
  scope s := s.officer = true
  deontic := .duty fun s c => c = federalIncrease s

/-- The looser reading: the canton keeps only the ceiling, 'ukupno povećanje ne može biti veće od 20 %'. -/
def federalCeiling : Norm Situation Nat where
  source := federalSource "čl. 31 st. 1, čl. 7 st. 3"
  scope s := s.officer = true
  deontic := .duty fun _ c => c ≤ 200

/-- An officer with 30 full years of service and 40 years of insurance, twelve months of police work counting as sixteen (law of 2018
čl. 100 st. 1), paid in 2026. -/
def witness : Situation := ⟨true, true, 40, 30⟩

/-- For the witness the agreement orders 24%, the federal law 15%. No increase is both, and no rule reconciles two legal orders. -/
theorem conflict : GenuineConflict agreement federal := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  · intro e he
    simp only [agreement, List.mem_singleton] at he
    subst he
    show ¬ (agreementIncrease witness < federalIncrease witness)
    decide
  · intro e he; cases he
  · intro c h
    have h₁ : c = 240 := h.1
    have h₂ : c = 150 := h.2
    omega

/-- The same officer on the looser reading: 24% is above the ceiling of 20%. -/
theorem conflict_ceiling : GenuineConflict agreement federalCeiling := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  · intro e he
    simp only [agreement, List.mem_singleton] at he
    subst he
    show ¬ (agreementIncrease witness < federalIncrease witness)
    decide
  · intro e he; cases he
  · intro c h
    have h₁ : c = 240 := h.1
    have h₂ : c ≤ 200 := h.2
    omega

end BihLaw.Findings.Bih1542CrossCheck
