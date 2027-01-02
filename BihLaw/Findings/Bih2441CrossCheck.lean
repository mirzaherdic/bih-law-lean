import BihLaw.Defeasible

/-!
# BIH-2441, cross-check (MH-2279)

Second formalization, written without reading `BihLaw.Findings.Bih2441` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2279 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 36: "Plaća policijskog službenika uvećava se za 0,6% (minuli rad) za svaku započetu godinu staža osiguranja, s tim da
  ukupno povećanje ne može biti veće od 20%."
* Law čl. 98 st. 3: "Plaća policijskog službenika iz stava (2) ovog člana uvećava se za 0,5% za svaku navršenu godinu radnog staža, s tim
  da ukupno povećanje ne može biti veće od 20%."

**Two differences.** The rate (0,6% or 0,5%) and the years: started years of "staž osiguranja", where 12 months of police work count as
16 (agreement čl. 11 st. 1, law čl. 115 st. 1), or completed years of "radni staž". The rate alone is enough (`conflict_same_years`).

**Conduct.** By how many tenths of one percent the salary is increased for seniority. Both articles fix a figure; the law has no "najmanje".

**Priority.**
* Law čl. 108: "Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori kojima se uređuju prava i obaveze iz radnih
  odnosa primjenjuju se na policijskog službenika ukoliko nije drugačije određeno ovim Zakonom." The law does not give way to the
  agreement. Read as an exception of the agreement it leaves no collision: `no_collision_if_108_is_exception`, a control. Not the
  reading taken: the agreement is made for the very persons the law governs, and the clause only says which norm to apply.
* Agreement čl. 3 st. 2: "Ako je neko pravo iz radnog odnosa različito uređeno drugim propisima i drugim aktima koji regulišu
  radno-pravne odnose za uposlenike se primjenjuje najpovoljnije pravo." It makes the agreement give way where a regulation gives
  more (an exception below). Where the agreement gives more, a clause of the lower act cannot set the law aside.
* Zakon o radu FBiH čl. 19 lets an agreement give more than "ovim zakonom", that law, and names no other.
-/

namespace BihLaw.Findings.Bih2441CrossCheck

open BihLaw

/-- An officer whose salary for a month is determined. -/
structure Situation where
  /-- a police officer employed in the Uprava policije of the canton (law čl. 2; agreement čl. 1) -/
  officer : Bool
  /-- the pay is for a time in which the agreement is applied: 1. 2. 2026 to 31. 12. 2026 (čl. 73, 71 st. 1), at most 90 days more -/
  agreementApplied : Bool
  /-- "započeta godina staža osiguranja": years of insurance, a started one counted whole -/
  startedInsuranceYears : Nat
  /-- "navršena" / "puna godina radnog staža": completed years of service -/
  fullServiceYears : Nat
  deriving DecidableEq, Repr

/-- 0,6% for each started year of insurance, at most 20%, in tenths of one percent. -/
def agreementIncrease (s : Situation) : Nat := min (6 * s.startedInsuranceYears) 200

/-- 0,5% for each completed year of service, at most 20%, in tenths of one percent. -/
def lawIncrease (s : Situation) : Nat := min (5 * s.fullServiceYears) 200

/-- The collective agreement of the interior ministry and police of Bosansko-podrinjski kanton Goražde. Rank `bylaw`: the schema has no
rank for an agreement, and Zakon o radu FBiH čl. 141 st. 1 has it regulate rights "u skladu sa zakonom i drugim propisima", so it stands
below a law. -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26"
    article := article }

/-- The canton's law on police officers, with its corrections and the amendment 11/21 (čl. 98, 104 and 108 are as in 13/19). -/
def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
    article := article }

/-- Agreement čl. 36. Exception, čl. 3 st. 2: the law gives the officer more. -/
def agreement : Norm Situation Nat where
  source := kuSource "čl. 36"
  enacted := 20260204
  scope s := s.officer = true ∧ s.agreementApplied = true
  exceptions := [⟨kuSource "čl. 3 st. 2", fun s => s.officer = true ∧ agreementIncrease s < lawIncrease s⟩]
  deontic := .duty fun s c => c = agreementIncrease s

/-- Law čl. 98 st. 3. -/
def law : Norm Situation Nat where
  source := lawSource "čl. 98 st. 3"
  enacted := 20191113
  scope s := s.officer = true
  deontic := .duty fun s c => c = lawIncrease s

theorem conflict_at (s : Situation) (ho : s.officer = true) (ha : s.agreementApplied = true)
    (hlt : lawIncrease s < agreementIncrease s) : GenuineConflictAt agreement law s := by
  refine ⟨⟨⟨⟨ho, ha⟩, ?_⟩, ⟨ho, ?_⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  · intro e he
    simp only [agreement, List.mem_singleton] at he
    subst he
    intro h
    exact Nat.lt_asymm hlt h.2
  · intro e he; cases he
  · intro c h
    have h₁ : c = agreementIncrease s := h.1
    have h₂ : c = lawIncrease s := h.2
    omega

/-- An officer with ten completed years of service, all of it police work, so 13 years and four months of insurance, the 14th begun: 8,4%
under the agreement, 5% under the law. The salary is increased by one percentage, and a law and an act below it are not reconciled by
speciality or date. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨⟨true, true, 14, 10⟩, conflict_at _ rfl rfl (by decide)⟩

/-- The rates collide even if both articles counted the same ten years. -/
theorem conflict_same_years : GenuineConflictAt agreement law ⟨true, true, 10, 10⟩ :=
  conflict_at _ rfl rfl (by decide)

/-- Control: where both reach the ceiling of 20%, nothing collides. -/
theorem no_collision_at_ceiling : ¬ Collide agreement law ⟨true, true, 40, 40⟩ := by
  intro h
  exact h.2.2 200 ⟨by decide, by decide⟩

/-- Control: law čl. 108 read as an exception of the agreement wherever the law itself regulates the increase. -/
theorem no_collision_if_108_is_exception (s : Situation) :
    ¬ Collide { agreement with exceptions := [⟨lawSource "čl. 108", fun s => s.officer = true⟩] } law s := by
  intro h
  exact h.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

end BihLaw.Findings.Bih2441CrossCheck
