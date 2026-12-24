import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0759, cross-check (MH-1130)

Second formalization, written without reading `BihLaw.Findings.Bih0759` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-srednjobosanski/zakon-o-policijskim-sluzbenicima-kantona-sredisnja-bosna/` (čl. 101 st. 1 as amended and
st. 2 as replaced by 7/24, in force 15. 6. 2024).

**The law.** Zakon o policijskim službenicima Kantona Središnja Bosna, čl. 101:

* st. 1: "Policijski službenici imaju pravo na najmanje 18, a najviše 30 radnih dana plaćenoga godišnjeg odmora."
* st. 2: "Polazna osnova za utvrđivanje trajanja godišnjeg odmora (najmanji broj radnih dana) iz stavka (1) ovoga članka
  za policijske službenike uvećava se prema sljedećim osnovama i kriterijima: … b) na osnovi radnog staža:
  1) za ostvareni radni staž od 3 do 5 godina – 2 radna dana, 2) … od 5 do 7 godina – 4 radna dana, 3) … od 7 do 10
  godina – 5 radnih dana, 4) … od 10 do 12 godina – 6 radnih dana, 5) … od 12 do 15 godina – 7 radnih dana, 6) … od 15
  do 20 godina – 9 radnih dana, 7) … od 20 do 25 godina – 11 radnih dana, 8) … preko 25 godina – 12 radnih dana".

**Readings.**

* 'od x do y godina' includes both ends. The list itself supports it for 'do': the last class is 'preko 25 godina', so
  if 'do 25' left 25 out, an officer with exactly 25 years would get no increase at all
  (`gap_at_25_if_do_exclusive`). With 'do' exclusive the classes meet nowhere (`disjoint_if_do_exclusive`): the
  conflict rests on the inclusive reading.
* Service is measured in completed months and the days beyond them; 'do 5 godina' ends at five years to the day. Were
  only completed years counted, the whole sixth year of service would fall in both classes.
* The bases a), b) and c) add up, and st. 1 caps the total at 30 working days. The conduct is therefore the total leave
  determined for the year, and the two sub-items collide only where the cap does not absorb the difference
  (`no_collision_at_cap`). At 20 years it always does: every officer has at least a IV. degree education (čl. 46 tač. c)
  and so 3 or 4 days under a), and 18 + 3 + 9 is already 30 (`no_collision_20`). The other increases are a number of the situation (`ostalaUvecanja`).
* St. 5 ("Trajanje i raspored godišnjih odmora za slijedeču godinu utvrđuju se prije kraja tekuće godine") means that
  the duration is fixed once a year. It does not name the day on which service is counted; whichever it is, the service
  may be exactly five years on it.
* Čl. 97 applies the Zakon o radu FBiH and collective agreements "ako nije drugačije određeno ovim zakonom". The
  'najpovoljnije pravo' rule there (Zakon o radu čl. 19 st. 3) chooses between that law, a collective agreement, a work
  rulebook and a contract, not between two items of one list. So no clause orders the two sub-items.
-/

namespace BihLaw.Findings.Bih0759CrossCheck

open BihLaw

/-- A police officer whose annual leave for a year is being determined. -/
structure Situation where
  /-- a police officer of the canton (čl. 2 st. 1, 2; čl. 101 st. 1) -/
  policijskiSluzbenik : Bool
  /-- "ostvareni radni staž": completed months -/
  mjeseci : Nat
  /-- "ostvareni radni staž": days beyond the completed months -/
  dani : Nat
  /-- working days added under st. 2 items a) and c) -/
  ostalaUvecanja : Nat
  deriving Repr, DecidableEq

/-- 'od x … godina': at least x years. -/
def Od (x : Nat) (s : Situation) : Prop := 12 * x ≤ s.mjeseci

/-- '… do y godina', the end included: at most y years to the day. -/
def Do (y : Nat) (s : Situation) : Prop := s.mjeseci < 12 * y ∨ (s.mjeseci = 12 * y ∧ s.dani = 0)

/-- '… do y godina', the end left out (the reading not taken). -/
def DoIskljucivo (y : Nat) (s : Situation) : Prop := s.mjeseci < 12 * y

/-- 'preko x godina'. -/
def Preko (x : Nat) (s : Situation) : Prop := 12 * x < s.mjeseci ∨ (s.mjeseci = 12 * x ∧ 0 < s.dani)

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o policijskim službenicima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24", article }

/-- The leave in working days: the base of 18 (st. 1, 'najmanji broj radnih dana'), the other increases and the one for
service (st. 2), at most 30 (st. 1). -/
def trajanje (uvecanje : Nat) (s : Situation) : Nat := min 30 (18 + s.ostalaUvecanja + uvecanje)

/-- One sub-item of čl. 101 st. 2 tač. b: "za ostvareni radni staž od x do y godina – n radnih dana". The conduct is
the number of working days of leave determined. -/
def razred (podtacka : String) (x y n : Nat) : Norm Situation Nat :=
  { source := src ("čl. 101 st. 2 tač. b podtač. " ++ podtacka), enacted := 20240615,
    scope := fun s => s.policijskiSluzbenik = true ∧ Od x s ∧ Do y s,
    deontic := .duty fun s c => c = trajanje n s }

/-- Podtač. 1: "za ostvareni radni staž od 3 do 5 godina – 2 radna dana". -/
def od3do5 : Norm Situation Nat := razred "1" 3 5 2
/-- Podtač. 2: "za ostvareni radni staž od 5 do 7 godina – 4 radna dana". -/
def od5do7 : Norm Situation Nat := razred "2" 5 7 4
/-- Podtač. 3: "za ostvareni radni staž od 7 do 10 godina – 5 radnih dana". -/
def od7do10 : Norm Situation Nat := razred "3" 7 10 5
/-- Podtač. 4: "za ostvareni radni staž od 10 do 12 godina – 6 radnih dana". -/
def od10do12 : Norm Situation Nat := razred "4" 10 12 6
/-- Podtač. 5: "za ostvareni radni staž od 12 do 15 godina – 7 radnih dana". -/
def od12do15 : Norm Situation Nat := razred "5" 12 15 7
/-- Podtač. 6: "za ostvareni radni staž od 15 do 20 godina – 9 radnih dana". -/
def od15do20 : Norm Situation Nat := razred "6" 15 20 9
/-- Podtač. 7: "za ostvareni radni staž od 20 do 25 godina – 11 radnih dana". -/
def od20do25 : Norm Situation Nat := razred "7" 20 25 11

/-- Two neighbouring classes with a common end `y` and different increases conflict. Witness: an officer with exactly
`y` years of service in a post that requires secondary education (item a) sub-item 2: 3 working days) and no increase
under c). The smaller total stays below the cap of 30 as long as the smaller increase is at most 8. -/
theorem susjedni {p q : String} {x y z n m : Nat} (hxy : x < y) (hyz : y < z) (hnm : n < m)
    (hn : n ≤ 8) : GenuineConflict (razred p x y n) (razred q y z m) := by
  refine ⟨⟨true, 12 * y, 0, 3⟩, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, by simp only [Od]; omega, Or.inr ⟨rfl, rfl⟩⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl _, Or.inl (by simp only []; omega)⟩
  · intro c h
    have h₁ : c = trajanje n ⟨true, 12 * y, 0, 3⟩ := h.1
    have h₂ : c = trajanje m ⟨true, 12 * y, 0, 3⟩ := h.2
    simp only [trajanje] at h₁ h₂
    omega
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, 12 * x, 0, 3⟩)
        ⟨rfl, Nat.le_refl _, Or.inl (by simp only []; omega)⟩ ?_)
      (not_moreSpecific_of (t := ⟨true, 12 * z, 0, 3⟩)
        ⟨rfl, by simp only [Od]; omega, Or.inr ⟨rfl, rfl⟩⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro h
      have h' : 12 * y ≤ 12 * x := h.2.1
      omega
    · intro h
      have h' : 12 * z < 12 * y ∨ (12 * z = 12 * y ∧ 0 = 0) := h.2.2
      omega

/-- An officer with exactly five years of service in a post requiring secondary education has both 'od 3 do 5 godina'
(18 + 3 + 2 = 23 working days) and 'od 5 do 7 godina' (18 + 3 + 4 = 25). One determination cannot give both. The
classes cross (four years, six years), both stand in one list, and nothing says which prevails. -/
theorem conflict : GenuineConflict od3do5 od5do7 := susjedni (by decide) (by decide) (by decide) (by decide)

/-! ## The other shared ends -/

theorem conflict_7 : GenuineConflict od5do7 od7do10 := susjedni (by decide) (by decide) (by decide) (by decide)
theorem conflict_10 : GenuineConflict od7do10 od10do12 := susjedni (by decide) (by decide) (by decide) (by decide)
theorem conflict_12 : GenuineConflict od10do12 od12do15 := susjedni (by decide) (by decide) (by decide) (by decide)
theorem conflict_15 : GenuineConflict od12do15 od15do20 := susjedni (by decide) (by decide) (by decide) (by decide)

/-- At exactly 20 years the classes meet too (9 against 11 working days), but with the 3 or 4 working days that item a)
gives for the post, 18 + 3 + 9 is already the cap of 30: both sub-items give the same total and nothing collides. -/
theorem no_collision_20 {s : Situation} (h : 3 ≤ s.ostalaUvecanja) : ¬ Collide od15do20 od20do25 s := by
  intro hc
  refine hc.2.2 30 ⟨?_, ?_⟩
  · show 30 = trajanje 9 s
    simp only [trajanje]; omega
  · show 30 = trajanje 11 s
    simp only [trajanje]; omega

/-! ## Controls -/

/-- Where the other increases already bring the leave to 30 working days, both sub-items give the same total. -/
theorem no_collision_at_cap {s : Situation} (h : 10 ≤ s.ostalaUvecanja) : ¬ Collide od3do5 od5do7 s := by
  intro hc
  refine hc.2.2 30 ⟨?_, ?_⟩
  · show 30 = trajanje 2 s
    simp only [trajanje]; omega
  · show 30 = trajanje 4 s
    simp only [trajanje]; omega

/-- With 'do' exclusive no service falls in both classes. -/
theorem disjoint_if_do_exclusive (y : Nat) (s : Situation) : ¬ (DoIskljucivo y s ∧ Od y s) := by
  simp only [DoIskljucivo, Od]; omega

/-- With 'do' exclusive an officer with exactly 25 years is neither in 'od 20 do 25 godina' nor 'preko 25 godina'. -/
theorem gap_at_25_if_do_exclusive (o : Nat) :
    ¬ DoIskljucivo 25 ⟨true, 300, 0, o⟩ ∧ ¬ Preko 25 ⟨true, 300, 0, o⟩ := by
  simp only [DoIskljucivo, Preko]; omega

end BihLaw.Findings.Bih0759CrossCheck
