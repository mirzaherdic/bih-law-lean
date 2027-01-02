import BihLaw.Defeasible

/-!
# BIH-3290, cross-check (MH-3934)

Second formalization, written without reading `BihLaw.Findings.Bih3290` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim, `corpus/fbih/zakon-o-zdravstvenoj-zastiti/` čl. 160 to 178,
`corpus/fbih/zakon-o-stomatoloskoj-djelatnosti/` čl. 1 to 5, 28 to 37 and 65, and
`corpus/fbih/pravilnik-o-uvjetima-za-obavljanje-privatne-prakse-grupne-privatne-prakse/` čl. 1 to 19, 54 to 69.

* Rulebook čl. 13 st. 4: "Izuzetno, doktor stomatologije može imati samo jednu stomatološku ordinaciju sa mogućnošću organiziranja
  najviše dvije funkcionalne stomatološke jedinice u kojim u toku jednog radnog vremena može zaposliti još jednog doktora stomatologije za
  obavljanje poslova u drugoj funkcionalnoj stomatološkoj jedinici, a saglasno članu 30. st. 1. i 3. Zakona o stomatološkoj djelatnosti …,
  te zaposliti još jednog doktora stomatologije za rad u drugoj smjeni."
* Health care law čl. 168 st. 3: a health worker of čl. 163 (a doctor of dentistry among them) or 164 "može primiti u radni odnos jednog
  zdravstvenog radnika iste struke u skladu sa djelatnosti za koju je registrovana privatna praksa".
* Dentistry law čl. 30 st. 3: "U slučajevima iz stava 1. ovog člana doktor stomatologije u toku jednog radnog vremena može zaposliti još
  jednog doktora stomatologije za obavljanje poslova u drugoj funkcionalnoj stomatološkoj jedinici." Čl. 34 applies the health care law's
  rules on the rights and duties of private practitioners "shodno".

**The reading proved**: 'jednog' in čl. 168 st. 3 is a limit, the dentist of čl. 30 st. 3 is that one, and čl. 168 st. 4 is about
something else. Each of the three is an inference, and with any of them read the other way nothing collides (the controls):

1. čl. 168 st. 1 writes 'samo jednu', st. 3 only 'jednog';
2. čl. 30 st. 3 is the later and special law and says 'još jednog': it may add a dentist for the second unit to the one of čl. 168
   st. 3, and it counts 'u toku jednog radnog vremena', so within one shift;
3. čl. 168 st. 4 lets 'dva tima zdravstvenih radnika iste struke' practise in one surgery 'u smjenskom radu', and does not say
   whether the second team may be employed by the holder.
-/

namespace BihLaw.Findings.Bih3290CrossCheck

open BihLaw

inductive Profession where
  | dentist | physician | pharmacist | biochemist | other
  deriving DecidableEq

/-- An approved private practice. -/
structure Practice where
  approved : Bool
  /-- the holder's profession (čl. 163, 164 of the health care law) -/
  holder : Profession
  /-- functional dental units in the one surgery -/
  units : Nat
  /-- the surgery works in two shifts -/
  twoShifts : Bool

/-- The health workers of the holder's own profession the holder employs. -/
structure Staff where
  /-- for work in the second dental unit, in the holder's shift -/
  secondUnit : Nat
  /-- for work in the second shift -/
  secondShift : Nat

/-- čl. 13 st. 4: one dentist for the second unit, if there is one, and one more for the second shift, if there is one. -/
def rulebook : Norm Practice Staff :=
  { source := { jurisdiction := .fbih, rank := .bylaw,
                act := "Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom",
                gazette := "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26", article := "čl. 13 st. 4" },
    enacted := 20140107,
    scope := fun p => p.approved = true ∧ p.holder = .dentist ∧ 1 ≤ p.units ∧ p.units ≤ 2,
    deontic := .permission fun p c =>
      c.secondUnit ≤ p.units - 1 ∧ c.secondShift ≤ (if p.twoShifts = true then 1 else 0) }

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 168 st. 3" }

/-- čl. 168 st. 3, read as a limit: one employed health worker of the holder's profession in all. -/
def oneEmployee : Norm Practice Staff :=
  { source := lawSource, enacted := 20100810,
    scope := fun p => p.approved = true,
    deontic := .duty fun _ c => c.secondUnit + c.secondShift ≤ 1 }

/-- A dentist with two units and two shifts. -/
def witness : Practice := ⟨true, .dentist, 2, true⟩

theorem collide : Collide rulebook oneEmployee witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨1, 1⟩, ⟨by decide, by decide⟩, fun h => absurd h (by decide)⟩

/-- A dentist with two dental units works in two shifts and employs one dentist for the second unit and one for the second shift. The
rulebook allows both; the law, read as a limit, allows one. -/
theorem conflict : GenuineConflict rulebook oneEmployee :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls: the other readings -/

/-- 1. čl. 168 st. 3 as a mere permission. -/
def oneEmployeeAllowed : Norm Practice Staff :=
  { oneEmployee with deontic := .permission fun _ c => c.secondUnit + c.secondShift ≤ 1 }

theorem no_conflict_if_no_limit : ¬ GenuineConflict rulebook oneEmployeeAllowed :=
  fun ⟨_, hc, _⟩ => hc.2.2

/-- 2 and 3. The dentist of the second unit (čl. 30 st. 3 of the dentistry law) is allowed beside the one employee of čl. 168 st. 3; the
same limit follows if the second shift has its own count or its own team (čl. 168 st. 4). -/
def oneBesideSecondUnit : Norm Practice Staff :=
  { oneEmployee with deontic := .duty fun _ c => c.secondUnit ≤ 1 ∧ c.secondShift ≤ 1 }

theorem no_conflict_if_added : ¬ GenuineConflict rulebook oneBesideSecondUnit := by
  intro ⟨p, ⟨hp, _, c, ha, hn⟩, _⟩
  have hu : p.units ≤ 2 := hp.1.2.2.2
  have h1 : c.secondUnit ≤ p.units - 1 := ha.1
  have h2 : c.secondShift ≤ (if p.twoShifts = true then 1 else 0) := ha.2
  refine hn ⟨by omega, ?_⟩
  split at h2 <;> omega

/-- With one unit or one shift nothing collides on any reading. -/
theorem no_collision_unless_both (p : Practice) (h : p.units ≤ 1 ∨ p.twoShifts = false) : ¬ Collide rulebook oneEmployee p := by
  intro ⟨hp, _, c, ha, hn⟩
  have hu : p.units ≤ 2 := hp.1.2.2.2
  have h1 : c.secondUnit ≤ p.units - 1 := ha.1
  have h2 : c.secondShift ≤ (if p.twoShifts = true then 1 else 0) := ha.2
  apply hn
  show c.secondUnit + c.secondShift ≤ 1
  rcases h with h | h
  · split at h2 <;> omega
  · rw [h] at h2; simp at h2; omega

end BihLaw.Findings.Bih3290CrossCheck
