import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2006 (rejected): creditworthiness of an enterprise with a Z-score from 2,4 to under 2,7: the row 'Granična' (+10 %) lies inside the row 'Loša' (+20 %) (FBiH Pravilnik o postupku izdavanja garancija, Prilog 2, Član 3)

Formalized in MH-1440.

Pravilnik o postupku izdavanja garancija (Službene novine Federacije BiH 98/25), Prilog 2, Član 3, the table 'Kreditna sposobnost se klasifikuje
prema Z-score vrijednosti':
* 'Z ≥ 3 | Visoka | … | Bazna stopa - 20%', '2,7 ≤ Z < 3 | Prihvatljiva | … | Bazna stopa';
* '2,4 ≤ Z < 2,7 | Granična | Fiskalno oslabljena pozicija; potrebna dodatna analiza | Bazna stopa +10%';
* '1,8 ≤ Z < 2,7 | Loša | Povećan rizik nelikvidnosti i smanjena sposobnost servisiranja obaveza | Bazna stopa +20%';
* 'Z < 1,8 | Vrlo loša | … | Bazna stopa +30%'.

Every score of 'Granična' is a score of 'Loša' and not the reverse, so within one act *lex specialis* settles the overlap for 'Granična'
(`settled`). The result is also the one the table points to: 'Loša' is left with 1,8 to under 2,4 (`losa_left_with`), the classes then meet as the
other rows do, and otherwise 'Granična' would never be used. That the classes of one table should exclude each other is met by this result, not
an argument against it. The upper end '2,7' of 'Loša' stays a drafting slip. That the matrix after the table has no row for 'Granična' is
BIH-2007.
-/

namespace BihLaw.Findings.Bih2006

/-- An enterprise and its Z-score. -/
structure Enterprise where
  /-- The score in hundredths (2,40 is 240); it may be negative. -/
  z : Int
  deriving Repr

/-- The premium against the base rate, in per cent of it. -/
abbrev Surcharge := Nat

def src : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku izdavanja garancija",
    gazette := "Službene novine Federacije BiH 98/25", article := "Prilog 2" }

/-- '2,4 ≤ Z < 2,7 | Granična | … | Bazna stopa +10%'. -/
def granicna : Norm Enterprise Surcharge :=
  { source := src
    enacted := 20251225
    scope := fun e => 240 ≤ e.z ∧ e.z < 270
    deontic := .duty fun _ p => p = 10 }

/-- '1,8 ≤ Z < 2,7 | Loša | … | Bazna stopa +20%'. -/
def losa : Norm Enterprise Surcharge :=
  { source := src
    enacted := 20251225
    scope := fun e => 180 ≤ e.z ∧ e.z < 270
    deontic := .duty fun _ p => p = 20 }

/-- The rows do overlap: at Z = 2,5 they give +10 % and +20 %. -/
theorem collide : Collide granicna losa ⟨250⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl (show (240 : Int) ≤ 250 ∧ (250 : Int) < 270 by decide),
    Norm.applies_of_no_exceptions rfl (show (180 : Int) ≤ 250 ∧ (250 : Int) < 270 by decide),
    fun p ⟨(h1 : p = 10), (h2 : p = 20)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- 'Granična' is strictly narrower (Z = 2,0 is only 'Loša'); one act, no clause on priority. -/
theorem settled : Settled granicna losa :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun e (h : 240 ≤ e.z ∧ e.z < 270) => show 180 ≤ e.z ∧ e.z < 270 by omega,
      ⟨⟨200⟩, show (180 : Int) ≤ 200 ∧ (200 : Int) < 270 by decide, show ¬ ((240 : Int) ≤ 200 ∧ (200 : Int) < 270) by decide⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict granicna losa :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled) h

/-- What is left to 'Loša': 1,8 to under 2,4, which meets 'Granična' without overlap. -/
theorem losa_left_with (e : Enterprise) : (losa.scope e ∧ ¬ granicna.scope e) ↔ (180 ≤ e.z ∧ e.z < 240) := by
  simp only [losa, granicna]
  omega

end BihLaw.Findings.Bih2006
