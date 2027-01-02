import BihLaw.Defeasible

/-!
# BIH-2444, cross-check (MH-2279)

Second formalization, written without reading `BihLaw.Findings.Bih2444` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2279 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 32 st. 1: "Osnovna plaća utvrđuje se množenjem osnovice za plaću iz člana 31. ovog Kolektivnog ugovora i boda za obračun
  plaće sa utvrđenim koeficijentom platnog razreda." Čl. 31 st. 2: "Pored osnovice za obračun plaće koristit će se i bod za obračun plaće
  koji se utvrđuje Zakonom o izvršavanju budžeta za svaku budžetsku godinu ili Odlukom o privremenom finansiranju …"
* Law čl. 98 st. 1: "Osnovnu plaću policijskog službenika određuje osnovica iz člana 97. Stav (1) ovog Zakona pomnožena sa vrijednošću
  koeficijenta platnog razreda iz člana 97. stav (3) ovog Zakona." Čl. 97 st. 1: "… prema zajedničkoj osnovici plaća, koja je ista za sve
  policijske službenike i koju određuje Vlada Kantona."
* Agreement čl. 32 st. 2, 3: a floor of 50% of the average net salary in the Federation, where the product is less. Kept as a condition:
  the product reaches the floor.

**The point of 2026.** Zakon o izvršenju Budžeta za 2026. godinu (13/25, 1/26) čl. 35 st. 2 to 5: a base of 450 KM, a point of 1,0 "za
uposlenike čiji je koeficijent veći od 2,90" and of 1,03 "za uposlenike čiji je koeficijent od 2,60 do 2,90", for 2026. The coefficients of
a policajac and a stariji policajac are 2,70 and 2,90 (agreement čl. 34; decree 6/22 čl. 8). St. 2 names the officials and civil servants
of st. 1, and st. 6 sends police pay to the acts that regulate it. That law does not itself give the police a point; the agreement does, by
taking the point set there. So it is no later law that displaces čl. 98. If no point reached the police, the collision would stand
for any year in which one other than 1 is set.

**Can the point be part of the base?** If one point held for all, the Government could be said to determine the product of base and point as
the "osnovica" of čl. 97 (`no_collision_if_uniform_point_in_base`, a control). With two points in one year it cannot: the base must be the
same for all officers, and no one base gives both salaries (`conflict_any_base`).

**Conduct.** The basic salary of a month, in 1/10000 fening (base in fening, point and coefficient in hundredths).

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

namespace BihLaw.Findings.Bih2444CrossCheck

open BihLaw

/-- An officer whose basic salary for a month is determined. -/
structure Situation where
  /-- a police officer employed in the Uprava policije of the canton (law čl. 2; agreement čl. 1) -/
  officer : Bool
  /-- the pay is for a time in which the agreement is applied: 1. 2. 2026 to 31. 12. 2026 (čl. 73, 71 st. 1), at most 90 days more -/
  agreementApplied : Bool
  /-- "osnovica", in fening -/
  base : Nat
  /-- "bod za obračun plaće", in hundredths: 103 is 1,03 -/
  point : Nat
  /-- "koeficijent platnog razreda", in hundredths: 270 is 2,70 -/
  coefficient : Nat
  /-- 50% of the average net salary in the Federation (agreement čl. 32 st. 2), in fening -/
  floor : Nat
  deriving DecidableEq, Repr

/-- Base times point times coefficient, in 1/10000 fening. -/
def agreementSalary (s : Situation) : Nat := s.base * s.point * s.coefficient

/-- Base times coefficient, in 1/10000 fening. -/
def lawSalary (s : Situation) : Nat := s.base * 100 * s.coefficient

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

/-- Agreement čl. 32 st. 1 with čl. 31 st. 2. Exceptions: čl. 32 st. 3 (the floor is paid instead) and čl. 3 st. 2 (the law gives more). -/
def agreement : Norm Situation Nat where
  source := kuSource "čl. 32 st. 1, čl. 31 st. 2"
  enacted := 20260204
  scope s := s.officer = true ∧ s.agreementApplied = true
  exceptions := [⟨kuSource "čl. 32 st. 3", fun s => s.base * s.coefficient * 100 < s.floor * 10000⟩,
    ⟨kuSource "čl. 3 st. 2", fun s => agreementSalary s < lawSalary s⟩]
  deontic := .duty fun s c => c = agreementSalary s

/-- Law čl. 98 st. 1 with čl. 97 st. 1 and 3. -/
def law : Norm Situation Nat where
  source := lawSource "čl. 98 st. 1"
  enacted := 20191113
  scope s := s.officer = true
  deontic := .duty fun s c => c = lawSalary s

/-- A policajac with the base of 450 KM, the point 1,03 and the coefficient 2,70: 1.251,45 KM under the agreement, 1.215,00 KM under the law.
The floor is taken as 900 KM, half of an average net salary of 1.800 KM (an assumed figure; any floor up to 1.215 KM gives the same). -/
def witness : Situation := ⟨true, true, 45000, 103, 270, 90000⟩

theorem conflict_at (s : Situation) (ho : s.officer = true) (ha : s.agreementApplied = true)
    (hf : s.floor * 10000 ≤ s.base * s.coefficient * 100) (hlt : lawSalary s < agreementSalary s) :
    GenuineConflictAt agreement law s := by
  refine ⟨⟨⟨⟨ho, ha⟩, ?_⟩, ⟨ho, ?_⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  · intro e he
    simp only [agreement, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact Nat.not_lt.2 hf
    · exact fun h => Nat.lt_asymm hlt h
  · intro e he; cases he
  · intro c h
    have h₁ : c = agreementSalary s := h.1
    have h₂ : c = lawSalary s := h.2
    omega

theorem conflict : GenuineConflict agreement law :=
  ⟨witness, conflict_at _ rfl rfl (by decide) (by decide)⟩

/-- Control: with a point of 1,00 the two formulas give one salary. -/
theorem no_collision_at_point_one (s : Situation) (h : s.point = 100) : ¬ Collide agreement law s := by
  intro hc
  exact hc.2.2 (agreementSalary s) ⟨rfl, by simp [lawSalary, agreementSalary, h]⟩

/-- Control: law čl. 108 read as an exception of the agreement wherever the law itself regulates the basic salary. -/
theorem no_collision_if_108_is_exception (s : Situation) :
    ¬ Collide { agreement with exceptions := [⟨lawSource "čl. 108", fun s => s.officer = true⟩] } law s := by
  intro h
  exact h.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

/-- Control: one point for everybody, and the product of base and point taken for the law's base. The two agree. -/
theorem no_collision_if_uniform_point_in_base (base point c₁ c₂ : Nat) :
    ∃ b, b * c₁ = base * point * c₁ ∧ b * c₂ = base * point * c₂ :=
  ⟨base * point, rfl, rfl⟩

/-- Whatever common base the Government determines under čl. 97 st. 1 (`b`, in 1/100 fening), it does not give the agreement's salaries of
2026 to a policajac (coefficient 2,70, point 1,03) and to an inspektor (4,00, point 1,00) together. -/
theorem conflict_any_base :
    ¬ ∃ b, b * 270 = 45000 * 103 * 270 ∧ b * 400 = 45000 * 100 * 400 := by
  intro ⟨b, h₁, h₂⟩
  omega

end BihLaw.Findings.Bih2444CrossCheck
