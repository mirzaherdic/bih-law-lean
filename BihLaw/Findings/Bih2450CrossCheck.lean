import BihLaw.Defeasible

/-!
# BIH-2450, cross-check (MH-2279)

Second formalization, written without reading `BihLaw.Findings.Bih2450` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2279 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 52 st. 1: "Policijski službenik kojem prestaje radni odnos zbog prekobrojnosti ima pravo na otpremninu i to: a) Za penzijski
  staž osiguranja do 15 godina, naknada iznosi 6 neto plaća policijskog službenika, b) Za penzijski staž osiguranja preko 15 godina i više
  naknada iznosi 12 neto plaća policijskog službenika." St. 2: the net salary is that of the last month before the surplus is declared.
  Čl. 11 st. 1: every 12 months of police work count "kao 16 mjeseci staža osiguranja".
* Law čl. 104 st. 1: "… policijski službenik kojem je prestao radni odnos ima pravo na otpremninu u iznosu od šest njegovih posljednjih
  isplaćenih mjesečnih neto plaća." St. 2: "Otpremnina … policijskom službeniku koji ima najmanje 15 godina radnog staža isplaćuje se u
  iznosu od 12 …"

**"Radni staž" is not "staž osiguranja".** The law uses both: čl. 115 st. 1 counts 12 months of police work as 16 months "staža osiguranja",
and only of that; čl. 75 st. 2 and 116 st. 1 say "staž osiguranja" where they mean it, čl. 98, 104 and 112 "radni staž". The
decree 6/22 čl. 28 st. 2 repeats "radnog staža". An inference from the act's own usage; if the increased duration counted for čl. 104
too, both would give 12 (`no_collision_if_increased_service_counts`, a control).

**Conduct.** The severance, in fening. Six is a fixed number in čl. 104, without "najmanje". Čl. 52 st. 4 of the agreement (a Government
programme may give better terms) is no part of what čl. 52 st. 1 itself gives.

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

namespace BihLaw.Findings.Bih2450CrossCheck

open BihLaw

/-- A police officer whose employment ends. -/
structure Situation where
  /-- a police officer employed in the Uprava policije of the canton (law čl. 2; agreement čl. 1) -/
  officer : Bool
  /-- the employment ends because of surplus, under čl. 75 and 136 tač. h) of the law -/
  endsAsSurplus : Bool
  /-- it ends while the agreement is applied: 1. 2. 2026 to 31. 12. 2026 (čl. 73, 71 st. 1), at most 90 days more -/
  agreementApplied : Bool
  /-- "radni staž", in months of actual work -/
  serviceMonths : Nat
  /-- "penzijski staž osiguranja", in months, increased duration included -/
  insuranceMonths : Nat
  /-- the net salary of the last month before the surplus is declared, in fening (agreement čl. 52 st. 2) -/
  lastSalary : Nat
  /-- the sum of the last six monthly net salaries paid, in fening (law čl. 104 st. 1) -/
  lastSix : Nat
  /-- the sum of the last twelve monthly net salaries paid, in fening (law čl. 104 st. 2) -/
  lastTwelve : Nat
  deriving DecidableEq, Repr

/-- Agreement čl. 52 st. 1: twelve salaries over 15 years (180 months) of insurance, else six. -/
def agreementSeverance (s : Situation) : Nat :=
  if 180 < s.insuranceMonths then 12 * s.lastSalary else 6 * s.lastSalary

/-- Law čl. 104 st. 1 and 2: twelve salaries from 15 years of service, else six. -/
def lawSeverance (s : Situation) : Nat :=
  if 180 ≤ s.serviceMonths then s.lastTwelve else s.lastSix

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

/-- Agreement čl. 52 st. 1 with čl. 11 st. 1. Exception, čl. 3 st. 2: the law gives the officer more. -/
def agreement : Norm Situation Nat where
  source := kuSource "čl. 52 st. 1, čl. 11 st. 1"
  enacted := 20260204
  scope s := s.officer = true ∧ s.endsAsSurplus = true ∧ s.agreementApplied = true
  exceptions := [⟨kuSource "čl. 3 st. 2", fun s => agreementSeverance s < lawSeverance s⟩]
  deontic := .duty fun s c => c = agreementSeverance s

/-- Law čl. 104 st. 1 and 2. -/
def law : Norm Situation Nat where
  source := lawSource "čl. 104 st. 1, čl. 104 st. 2"
  enacted := 20191113
  scope s := s.officer = true ∧ s.endsAsSurplus = true
  deontic := .duty fun s c => c = lawSeverance s

theorem conflict_at (s : Situation) (ho : s.officer = true) (hs : s.endsAsSurplus = true) (ha : s.agreementApplied = true)
    (hlt : lawSeverance s < agreementSeverance s) : GenuineConflictAt agreement law s := by
  refine ⟨⟨⟨⟨ho, hs, ha⟩, ?_⟩, ⟨⟨ho, hs⟩, ?_⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  · intro e he
    simp only [agreement, List.mem_singleton] at he
    subst he
    exact fun h => Nat.lt_asymm hlt h
  · intro e he; cases he
  · intro c h
    have h₁ : c = agreementSeverance s := h.1
    have h₂ : c = lawSeverance s := h.2
    omega

/-- Twelve years of police work (144 months) are 16 years of insurance (192 months). With a steady net salary of 1.500 KM the agreement
gives 18.000 KM and the law 9.000 KM. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨⟨true, true, true, 144, 192, 150000, 900000, 1800000⟩, conflict_at _ rfl rfl rfl (by decide)⟩

/-- Every officer with a steady salary, under 15 years of work and over 15 of insurance. -/
theorem conflict_whenever (service insurance salary : Nat) (h₁ : service < 180) (h₂ : 180 < insurance) (h₃ : 0 < salary) :
    GenuineConflictAt agreement law ⟨true, true, true, service, insurance, salary, 6 * salary, 12 * salary⟩ := by
  refine conflict_at _ rfl rfl rfl ?_
  have h₁' : ¬ 180 ≤ service := by omega
  simp only [lawSeverance, agreementSeverance, h₁', h₂, if_true, if_false]
  omega

/-- Control: if the increased duration counted as "radni staž" too, a steady salary would give the same twelve under both. -/
theorem no_collision_if_increased_service_counts (insurance salary : Nat) (h : 180 < insurance) :
    ¬ Collide agreement law ⟨true, true, true, insurance, insurance, salary, 6 * salary, 12 * salary⟩ := by
  intro hc
  refine hc.2.2 (12 * salary) ⟨?_, ?_⟩
  · simp [agreementSeverance, h]
  · simp [lawSeverance, Nat.le_of_lt h]

/-- Control: law čl. 108 read as an exception of the agreement wherever the law itself regulates the severance. -/
theorem no_collision_if_108_is_exception (s : Situation) :
    ¬ Collide { agreement with exceptions := [⟨lawSource "čl. 108", fun s => s.officer = true⟩] } law s := by
  intro h
  exact h.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

end BihLaw.Findings.Bih2450CrossCheck
