import BihLaw.Defeasible

/-!
# BIH-2423, cross-check (MH-2269): base x point x coefficient, or base x coefficient

Decree of Bosansko-podrinjski kanton Goražde on police pay, čl. 7 st. 1 with 6 st. 3, against čl. 98 st. 1 with 97 st. 1 of
the canton's police officials law.

**The point.** The law knows a base and a coefficient, no point. The decree sets the point beside the base ('Pored osnovice'),
so it is not the base. It was 1,0 in 2024 and 2025. For 2026 the law on the execution of the budget (čl. 35 st. 3, 4) has 1,0
for a coefficient over 2,90 and 1,03 for one from 2,60 to 2,90, for the staff of its st. 1; police officers are left to their
own rules (st. 6), and the decree sends to the point of that law. Whether 1,03 is in fact used for police officers is not
known, so the theorem is about a year whose point is not 1.
Written from the claim and the corpus text, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2423CrossCheck

open BihLaw

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23"
    article }

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
    article }

/-- The basic salary of one officer for a month of full-time work, in the officer's own rank (the special rules of čl. 7
st. 5 and 6 are left out of the situation type). -/
structure Month where
  month : Nat
  officer : Bool
  /-- the common base, in KM: fixed with the Government's assent both ways (law čl. 97 st. 1, decree čl. 6 st. 2, 4) -/
  base : Nat
  /-- the point of the year, in hundredths -/
  point : Nat
  /-- the coefficient of the officer's pay grade, in hundredths (the same table for both) -/
  coefficient : Nat
  /-- the average net pay in the Federation last published, in KM -/
  average : Nat

/-- The basic salary in ten-thousandths of a KM. -/
abbrev Amount := Nat

/-- Decree čl. 7 st. 2, 3: where the multiplication (st. 3 names base and coefficient) gives less than 50 % of the average
net pay, that half is paid. Taken out on either product, so that it cannot hide in the result. -/
def floor : Exception Month :=
  { source := decreeSource "čl. 7 st. 3"
    holds := fun s => s.base * s.point * s.coefficient < s.average * 5000 ∨
      s.base * 100 * s.coefficient < s.average * 5000 }

/-- Čl. 7 st. 1: 'Osnovna plaća policijskog službenika … utvrđuje se množenjem osnovice za obračun plaće i boda za obračun
plaće iz člana 6. ove Uredbe sa vrijednosti koeficijenta platnog razreda u koji je razvrstan čin policijskog službenika.' Čl. 6
st. 3: 'Pored osnovice za obračun plaće koristi se i bod za obračun plaće koji se utvrđuje zakonom o izvršavanju budžeta'. -/
def decree : Norm Month Amount :=
  { source := decreeSource "čl. 7 st. 1, čl. 6 st. 3", enacted := 20220716
    scope := fun s => s.officer = true ∧ 202206 ≤ s.month
    exceptions := [floor]
    deontic := .duty fun s c => c = s.base * s.point * s.coefficient }

/-- Čl. 98 st. 1: 'Osnovnu plaću policijskog službenika određuje osnovica iz člana 97. Stav (1) ovog Zakona pomnožena sa
vrijednošću koeficijenta platnog razreda iz člana 97. stav (3) ovog Zakona.' -/
def law : Norm Month Amount :=
  { source := lawSource "čl. 98 st. 1, čl. 97 st. 1", enacted := 20191113
    scope := fun s => s.officer = true ∧ 201912 ≤ s.month
    deontic := .duty fun s c => c = s.base * 100 * s.coefficient }

theorem unsettled : ¬ Settled decree law ∧ ¬ Settled law decree :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The cantonal law is the norm to apply (*lex superior*). -/
theorem law_prevails : PrevailsBy .superior law decree :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- 2026: base 450 KM, point 1,03, a policajac (coefficient 2,70); an average of 1.700 KM is assumed, and the floor of half of
it stays below both products. -/
def witness : Month := ⟨202609, true, 450, 103, 270, 1700⟩

/-- **Conflict.** The decree gives 450 x 1,03 x 2,70 = 1.251,45 KM, the law 450 x 2,70 = 1.215,00 KM. -/
theorem conflict : GenuineConflict decree law := by
  refine ⟨witness, ⟨⟨⟨rfl, by decide⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ?_⟩, unsettled⟩
  · intro e he hh
    have he : e = floor := by simpa [decree] using he
    subst he
    exact absurd hh (by simp [floor, witness])
  · intro (c : Nat) ⟨ha, hb⟩
    have ha : c = 450 * 103 * 270 := ha
    have hb : c = 450 * 100 * 270 := hb
    omega

/-- Any point but 1 gives another product. -/
theorem products_differ {s : Month} (hp : s.point ≠ 100) (hb : 0 < s.base) (hc : 0 < s.coefficient) :
    s.base * s.point * s.coefficient ≠ s.base * 100 * s.coefficient := by
  intro h
  exact hp (Nat.eq_of_mul_eq_mul_left hb (Nat.eq_of_mul_eq_mul_right hc h))

/-- Control: with the point 1,0 (2024, 2025) both give the same. -/
theorem no_collision_at_one {s : Month} (h : s.point = 100) : ¬ Collide decree law s := by
  intro hc
  refine hc.2.2 (s.base * 100 * s.coefficient) ⟨?_, rfl⟩
  show _ = s.base * s.point * s.coefficient
  rw [h]

/-- Control: if the law's base were the decree's base already multiplied with the point, nothing would collide. The decree
keeps the two apart, and a point that differs by coefficient would not leave a base 'ista za sve policijske službenike'. -/
theorem no_collision_if_point_in_base (s : Month) :
    ¬ Collide decree { law with deontic := .duty fun s c => c = (s.base * s.point) * s.coefficient } s :=
  fun hc => hc.2.2 (s.base * s.point * s.coefficient) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2423CrossCheck
