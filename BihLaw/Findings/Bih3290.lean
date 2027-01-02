import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3290: a second employed dentist in a private dental surgery: allowed for the second shift (FBiH private practice rulebook 104/13 čl. 13 st. 4) vs one employed health worker of the same profession (FBiH Zakon o zdravstvenoj zaštiti čl. 168 st. 3)

Formalized in MH-3121.

Rulebook (Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26) čl. 13 st. 4: 'Izuzetno, doktor stomatologije može imati samo
jednu stomatološku ordinaciju sa mogućnošću organiziranja najviše dvije funkcionalne stomatološke jedinice u kojim u toku jednog
radnog vremena može zaposliti još jednog doktora stomatologije za obavljanje poslova u drugoj funkcionalnoj stomatološkoj jedinici, a
saglasno članu 30. st. 1. i 3. Zakona o stomatološkoj djelatnosti …, te zaposliti još jednog doktora stomatologije za rad u drugoj
smjeni.'

Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13) čl. 168:
* st. 3: 'Zdravstveni radnik iz stava 1. ovog člana može primiti u radni odnos jednog zdravstvenog radnika iste struke u skladu sa
  djelatnosti za koju je registrovana privatna praksa.' St. 1 names the workers of čl. 163, the dentist among them.
* st. 4: 'U istoj ordinaciji … mogu obavljati privatnu praksu dva tima zdravstvenih radnika iste struke u smjenskom radu.'

Zakon o stomatološkoj djelatnosti (Službene novine Federacije BiH 37/12):
* čl. 30 st. 3: 'U slučajevima iz stava 1. ovog člana doktor stomatologije u toku jednog radnog vremena može zaposliti još jednog
  doktora stomatologije za obavljanje poslova u drugoj funkcionalnoj stomatološkoj jedinici.'
* čl. 29 st. 1, 34 and 66: private practice follows the health care law, 'ako ovim zakonom nije drugačije određeno' (čl. 66).

**The limit is read from 'jednog'** (`Limit`). St. 3 opens an exception of st. 2 (the work is done 'lično'), and čl. 176 st. 2 tač. 3
makes using the work of others 'suprotno odobrenju i zakonu' a ground for ending the approval; an allowance of one that did not
stop a second would say nothing. If it only names one case, nothing collides (`no_collision_if_no_limit`).

**Two readings would let the laws themselves allow the second dentist (`Way`).**
* `perWorkingTime`: čl. 30 st. 3 counts one more dentist for each working time. The law on dentistry is later and special, and the
  health care law applies beside it only where it does not say otherwise. Not taken: st. 3 names the second unit and no second shift,
  and the rulebook cites it for the unit only, adding the shift after it with 'te'.
* `teams`: the two teams of čl. 168 st. 4 may be the holder's own employees. Not taken: the teams 'obavljaju privatnu praksu', which
  needs an approval, and the rulebook repeats them in a paragraph of their own (čl. 13 st. 5).
No clause decides either; both are proved to remove the collision (`no_collision_if_laws_allow`).

Priority: a law and a rulebook issued under it (čl. 165 st. 2), one legal order. 'Izuzetno' departs from the rulebook's own st. 3, and no
bylaw can except from a law: nothing settles the pair.
-/

namespace BihLaw.Findings.Bih3290

open BihLaw

inductive Profession where
  /-- 'doktor stomatologije' -/
  | dentist
  /-- Another health worker of čl. 163 or 164. -/
  | other
  deriving DecidableEq, Repr

/-- A private practice with its one surgery. -/
structure Practice where
  holder : Profession
  /-- The second 'funkcionalna stomatološka jedinica' is set up. -/
  secondUnit : Bool
  /-- The surgery works in two shifts. -/
  secondShift : Bool
  deriving DecidableEq, Repr

/-- Employed health workers of the holder's own profession. -/
structure Staff where
  /-- For the second unit, in the holder's working time. -/
  inUnit : Nat
  /-- For the second shift. -/
  inShift : Nat
  deriving DecidableEq, Repr

inductive Limit where
  | atMostOne
  | noLimit
  deriving DecidableEq, Repr

/-- Whether another provision of the two laws allows the dentist of the second shift. -/
inductive Way where
  | none
  | perWorkingTime
  | teams
  deriving DecidableEq, Repr

/-- Rulebook čl. 13 st. 4 (quoted above).

Conditions encoded: the holder is a dentist. Allows: one dentist for the second unit where it is set up, and one more for the second
shift where there is one. -/
def rulebook : Norm Practice Staff :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom",
        gazette := "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26", article := "čl. 13 st. 4" }
    enacted := 20140107
    scope := fun p => p.holder = .dentist
    deontic := .permission fun p c =>
      c.inUnit ≤ (if p.secondUnit then 1 else 0) ∧ c.inShift ≤ (if p.secondShift then 1 else 0) }

/-- Law čl. 168 st. 3 (quoted above).

Conditions encoded: every holder of a private practice of čl. 163 or 164. Compliant: at most one employed worker of the same
profession in all, whatever the unit or shift; on a reading of `Way`, a dentist's (or any holder's, for the teams) worker of the
second shift is not counted. -/
def law (l : Limit) (w : Way) : Norm Practice Staff :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 168 st. 3" }
    enacted := 20100810
    scope := fun _ => True
    deontic := .duty fun p c =>
      l = .noLimit ∨ c.inUnit + c.inShift ≤ 1 ∨
      ((w = .teams ∨ (w = .perWorkingTime ∧ p.holder = .dentist)) ∧
        p.secondShift = true ∧ c.inUnit ≤ 1 ∧ c.inShift ≤ 1) }

/-- Witness: a dentist with two dental units and two shifts. -/
def witness : Practice := { holder := .dentist, secondUnit := true, secondShift := true }

/-- A dentist runs one surgery with two dental units in two shifts and employs one dentist for the second unit and another for the
second shift. The rulebook allows both; the law allows one employed health worker of the same profession. A bylaw against its law,
with no clause between them: genuine. -/
theorem conflict : GenuineConflict rulebook (law .atMostOne .none) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    ⟨1, 1⟩, ⟨by decide, by decide⟩, ?_⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  rintro (h | h | ⟨h | ⟨h, _⟩, _⟩)
  · cases h
  · exact absurd h (by decide)
  · cases h
  · cases h

/-- Control: one employed dentist, in the unit or in the shift, collides with nothing. -/
theorem one_dentist_compliant (w : Way) (p : Practice) (c : Staff) (h : c.inUnit + c.inShift ≤ 1)
    (l : Limit) : l = .noLimit ∨ c.inUnit + c.inShift ≤ 1 ∨
      ((w = .teams ∨ (w = .perWorkingTime ∧ p.holder = .dentist)) ∧
        p.secondShift = true ∧ c.inUnit ≤ 1 ∧ c.inShift ≤ 1) :=
  Or.inr (Or.inl h)

/-- Control: a surgery without a second unit or without a second shift never collides. -/
theorem no_collision_without_both (l : Limit) (w : Way) (p : Practice)
    (h : p.secondUnit = false ∨ p.secondShift = false) : ¬ Collide rulebook (law l w) p := by
  rintro ⟨_, _, c, ⟨hu, hs⟩, hn⟩
  refine hn (Or.inr (Or.inl ?_))
  rcases h with h | h
  · rw [h] at hu
    have hs' : c.inShift ≤ 1 := by
      revert hs; cases p.secondShift <;> simp <;> omega
    simp at hu; omega
  · rw [h] at hs
    have hu' : c.inUnit ≤ 1 := by
      revert hu; cases p.secondUnit <;> simp <;> omega
    simp at hs; omega

/-- Control: if čl. 168 st. 3 sets no limit, nothing collides. -/
theorem no_collision_if_no_limit (w : Way) (p : Practice) : ¬ Collide rulebook (law .noLimit w) p :=
  fun ⟨_, _, _, _, hn⟩ => hn (Or.inl rfl)

/-- Control: if the law on dentistry counts per working time, or the two teams may be employees, nothing collides. -/
theorem no_collision_if_laws_allow (l : Limit) (w : Way) (hw : w ≠ .none) (p : Practice) :
    ¬ Collide rulebook (law l w) p := by
  intro hc
  cases hs : p.secondShift with
  | false => exact no_collision_without_both l w p (Or.inr hs) hc
  | true =>
    cases hu : p.secondUnit with
    | false => exact no_collision_without_both l w p (Or.inl hu) hc
    | true =>
      obtain ⟨hr, _, c, ⟨h1, h2⟩, hn⟩ := hc
      rw [hu] at h1
      rw [hs] at h2
      refine hn (Or.inr (Or.inr ⟨?_, hs, h1, h2⟩))
      cases w with
      | none => exact absurd rfl hw
      | perWorkingTime => exact Or.inr ⟨rfl, hr.1⟩
      | teams => exact Or.inl rfl

end BihLaw.Findings.Bih3290
