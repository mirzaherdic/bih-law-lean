import BihLaw.Defeasible

/-!
# BIH-1543, cross-check (MH-1419)

Second formalization, written without reading `BihLaw.Findings.Bih1543` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1419 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 27 st. 3: "Plata iz stava (2) ovog člana se povećava za 0,6% (minuli rad) za svaku započetu godinu staža osiguranja, s
  tim da ukupno povećanje ne može biti veće od 24%."
* Law of 2006, čl. 86 tač. b (as amended by 4/08): "radni staž: plaća se uvećava za 0,6% za svaku punu godinu radnog staža, s tim da
  ukupno povećanje ne može biti veće od 20%."

**Why the old law still applies.** Law of 2018, čl. 133 st. 2: "odredbe Poglavlja VI - PRIMANJA POLICIJSKIH SLUŽBENIKA, od člana 84.
do člana 96. … će se nastaviti primjenjivati do donošenja Zakona o platama i naknadama policijskih službenika Kantona Sarajevo".
The corpus records no such pay law; its absence is a condition of the law's norm.

**Conduct.** A number: by how many tenths of one percent the salary is increased for seniority.

**Priority.**
* Čl. 93 of the law of 2018: collective agreements "primjenjuju se na policijske službenike, ukoliko nije drugačije određeno ovim
  zakonom". The law does not give way to the agreement. Čl. 133 st. 2 is a provision of that law, so what it keeps is determined by it.
* Agreement čl. 3 st. 3: "Ako je neko pravo iz radnog odnosa različito uređeno odredbama važećeg Zakona o radu ili drugim propisima
  koji definišu radnopravne odnose, ovim ili drugim kolektivnim ugovorom, … za uposlenike se primjenjuje najpovoljnije pravo." It makes
  the agreement give way where a regulation gives more. Where the agreement gives more, a clause of the lower act cannot
  set the law aside.
* Zakon o radu FBiH čl. 19 st. 3 (the most favourable right) speaks of a right regulated by 'ovim zakonom, kolektivnim ugovorom,
  pravilnikom o radu ili ugovorom o radu': it names no other law. Čl. 141 st. 1 wants the agreement 'u skladu sa zakonom i drugim
  propisima'.

-/

namespace BihLaw.Findings.Bih1543CrossCheck

open BihLaw

/-- An officer whose salary for a month is determined. -/
structure Situation where
  /-- a police officer employed in the Uprava policije of Kanton Sarajevo (law of 2018 čl. 2 st. 1 and 2; agreement čl. 1 and 2) -/
  officer : Bool
  /-- the pay is for a time in which the agreement is applied: 1. 1. 2026 to 31. 12. 2027 (čl. 81; at most three months longer, čl. 74 st. 2) -/
  agreementApplied : Bool
  /-- the Zakon o platama i naknadama policijskih službenika Kantona Sarajevo has been adopted (law of 2018 čl. 133 st. 2) -/
  payLawAdopted : Bool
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

/-- The pay chapter (čl. 84–96) of the law of 2006, kept in application by čl. 133 st. 2 of the law of 2018 (38/18). -/
def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)"
    gazette := "Službene novine Kantona Sarajevo 25/06, 4/08"
    article := article }

/-- 0,6% for each full year of service, at most 20%, in tenths of one percent. -/
def lawIncrease (s : Situation) : Nat := min (6 * s.fullServiceYears) 200

/-- Agreement čl. 27 st. 3. Exception, čl. 3 st. 3: the law, while it applies, gives the officer more. -/
def agreement : Norm Situation Nat where
  source := kuSource "čl. 27 st. 3"
  scope s := s.officer = true ∧ s.agreementApplied = true
  exceptions := [⟨kuSource "čl. 3 st. 3", fun s => s.payLawAdopted = false ∧ agreementIncrease s < lawIncrease s⟩]
  deontic := .duty fun s c => c = agreementIncrease s

/-- Law of 2006 čl. 86 tač. b, kept by čl. 133 st. 2 of the law of 2018. -/
def law : Norm Situation Nat where
  source := lawSource "čl. 86 st. 1 tač. b"
  scope s := s.officer = true ∧ s.payLawAdopted = false
  deontic := .duty fun s c => c = lawIncrease s

theorem conflict_at (s : Situation) (ho : s.officer = true) (ha : s.agreementApplied = true) (hp : s.payLawAdopted = false)
    (hlt : lawIncrease s < agreementIncrease s) : GenuineConflictAt agreement law s := by
  refine ⟨⟨⟨⟨ho, ha⟩, ?_⟩, ⟨⟨ho, hp⟩, ?_⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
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

/-- An officer with ten full years of service who has begun the eleventh, insured for the same time: 6,6% under the agreement, 6% under
the law. The salary is increased by one percentage, and a law and an act below it are not reconciled by speciality or date. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨⟨true, true, false, 11, 10⟩, conflict_at _ rfl rfl rfl (by decide)⟩

/-- The ceilings collide too: 40 years of each give 24% under the agreement and 20% under the law. -/
theorem conflict_ceiling : GenuineConflictAt agreement law ⟨true, true, false, 40, 40⟩ :=
  conflict_at _ rfl rfl rfl (by decide)

end BihLaw.Findings.Bih1543CrossCheck
