import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0824: Foreign pupils in public primary schools of Kanton Sarajevo: compulsory education is free and free primary education is provided to all children (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 5, 6) vs 'Učenici strani državljani, koji nemaju prebivalište na teritoriji Kantona, obavezni su sufinansirati troškove obrazovanja u školi kao javnoj ustanovi' (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 129 st. 2)

Formalized in MH-813. The cantonal act is read as published in 27/24 (no amendment, corpus `meta.json`).

Okvirni zakon čl. 16 st. 1: 'Osnovno obrazovanje obavezno je za svu djecu.' st. 5: 'Obavezno obrazovanje je besplatno.
Besplatno osnovno obrazovanje osigurava se svoj djeci.' st. 6: 'Dijete u smislu ovog zakona je svaka osoba do navršene
osamnaeste godine života.' čl. 17 st. 2: secondary education in public institutions is free 'u skladu sa zakonom'.

KS čl. 129 st. 1: 'Redovno obrazovanje učenika u školi, kao javnoj ustanovi, je besplatno …'. st. 2: 'Učenici strani
državljani, koji nemaju prebivalište na teritoriji Kantona, obavezni su sufinansirati troškove obrazovanja u školi kao
javnoj ustanovi u skladu sa odlukom Vlade Kantona.' čl. 1 st. 1 tač. a: 'škola' is the primary and the secondary school.
čl. 9 st. 5: foreigners have the right to education under the act 'i važećim propisima, u skladu sa konvencijama i
sporazumima koje je BiH zaključila sa drugim zemljama ili međunarodnim organizacijama'.

Zakon o strancima (Službeni glasnik BiH 88/15, 34/21, 63/23) čl. 100 st. 1, 2: a foreigner on a temporary permit has a
'boravište'; 'Prebivalište stranca je mjesto u kojem se stranac s odobrenim stalnim boravkom u BiH nastanio s namjerom
da u njemu stalno živi.'

Modelling choices.
* Situation: a pupil of a public school of the Canton. Conduct: the amount the pupil (the parents) pays towards the costs
  of the pupil's education, in fening (`Nat`).
* Framework: a child (st. 6) in regular primary education, the compulsory one, pays nothing. Music and ballet primary
  schools (KS čl. 22 st. 1 tač. b) and secondary schools are not claimed: `regularPrimary`.
* KS čl. 129 st. 2 is a duty ('obavezni su sufinansirati'): the pupil pays the share the Government's decision sets.
  **That decision is not in corpus.** The share is a field of the situation. For every positive share the norms collide
  (`collide_any_share`); if the decision charges a primary pupil nothing they do not (`no_collision_zero_share`). The act
  itself orders co-financing and names no exempt group, so a positive share is what it provides for.
* 'troškovi obrazovanja' are read in their general sense, including charges for schooling itself; only so do they collide
  with 'besplatno'. As in BIH-0352.
* Unlike Brčko čl. 61 (BIH-0352), čl. 129 st. 2 stands in the chapter on finance and speaks of the 'škola kao javna
  ustanova', primary and secondary alike.
* A convention or agreement that gives the pupil free schooling is an `Exception` of the cantonal norm (KS čl. 9 st. 5).
  It is written so to narrow that norm.
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0824

/-- A pupil of a public school of Kanton Sarajevo. -/
structure Pupil where
  /-- In a regular primary school (KS čl. 22 st. 1 tač. a), the compulsory education. -/
  regularPrimary : Bool
  age : Nat
  /-- 'strani državljani'. -/
  foreignNational : Bool
  /-- 'prebivalište na teritoriji Kantona'. -/
  residenceInCanton : Bool
  /-- A convention or agreement concluded by BiH gives the pupil free schooling (KS čl. 9 st. 5). -/
  treatyFree : Bool
  /-- The share of the costs the Government's decision sets for the pupil, in fening (KS čl. 129 st. 2). -/
  share : Nat
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24",
    article := article }

/-- Framework čl. 16 st. 5: 'Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava se svoj
djeci.', with st. 6 ('Dijete … je svaka osoba do navršene osamnaeste godine života').

Conditions encoded: a pupil in regular primary education under 18. Compliant: nothing is paid for the education. -/
def frameworkFree : Norm Pupil Nat :=
  ({ source := frameworkSource "čl. 16 st. 5"
     applies := fun p => p.regularPrimary = true ∧ p.age < 18
     compliant := fun _ paid => paid = 0 } : Duty Pupil Nat).toNorm

/-- KS čl. 9 st. 5: the right to education 'u skladu sa konvencijama i sporazumima koje je BiH zaključila …'. -/
def treaty : Exception Pupil :=
  { source := ksSource "čl. 9 st. 5"
    holds := fun p => p.treatyFree = true }

/-- KS čl. 129 st. 2: 'Učenici strani državljani, koji nemaju prebivalište na teritoriji Kantona, obavezni su
sufinansirati troškove obrazovanja u školi kao javnoj ustanovi u skladu sa odlukom Vlade Kantona.'

Conditions encoded: a foreign national; no 'prebivalište' in the Canton; a public school (the situation type).
Exception: a treaty. Compliant: the pupil pays the share the Government's decision sets. -/
def ksCofinance : Norm Pupil Nat :=
  { source := ksSource "čl. 129 st. 2"
    scope := fun p => p.foreignNational = true ∧ p.residenceInCanton = false
    exceptions := [treaty]
    deontic := .duty fun p paid => paid = p.share }

/-- For every pupil in regular primary education under 18 who is a foreign national without 'prebivalište' in the
Canton and whom no treaty covers, any positive share collides with the framework law. -/
theorem collide_any_share (p : Pupil) (h1 : p.regularPrimary = true) (h2 : p.age < 18)
    (h3 : p.foreignNational = true) (h4 : p.residenceInCanton = false) (h5 : p.treatyFree = false)
    (h6 : 0 < p.share) : Collide frameworkFree ksCofinance p := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h1, h2⟩, ⟨⟨h3, h4⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [ksCofinance, List.mem_singleton] at he
    subst he
    simp [treaty, h5]
  · intro paid ⟨h0, hs⟩
    have h0' : paid = 0 := h0
    have hs' : paid = p.share := hs
    omega

/-- Witness: a nine-year-old foreign national lives with the parents in Sarajevo on a temporary residence permit, so with
a 'boravište' only, and attends the fourth grade of a public primary school. No treaty covers the child. The Government's
decision sets a share of 100 KM (an assumed figure: the decision is not in corpus, and any positive share does). -/
def witness : Pupil :=
  { regularPrimary := true, age := 9, foreignNational := true, residenceInCanton := false, treatyFree := false,
    share := 10000 }

/-- Both norms govern the witness: the cantonal law obliges the child to pay the share, the framework law makes the
child's compulsory education free. No amount honours both. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkFree ksCofinance :=
  ⟨witness, collide_any_share witness rfl (by decide) rfl rfl rfl (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if the Government's decision charges the pupil nothing, paying nothing honours both. -/
theorem no_collision_zero_share (p : Pupil) (h : p.share = 0) : ¬ Collide frameworkFree ksCofinance p := by
  intro ⟨_, _, hc⟩
  exact hc 0 ⟨rfl, h.symm⟩

/-- Control: a foreign pupil with a 'prebivalište' in the Canton is not charged. -/
theorem no_collision_resident (p : Pupil) (h : p.residenceInCanton = true) :
    ¬ Collide frameworkFree ksCofinance p := by
  intro ⟨_, ⟨⟨_, h'⟩, _⟩, _⟩
  rw [h] at h'
  exact Bool.noConfusion h'

/-- Control: outside regular primary education (a secondary school) the framework norm does not apply. -/
theorem no_collision_secondary (p : Pupil) (h : p.regularPrimary = false) :
    ¬ Collide frameworkFree ksCofinance p := by
  intro ⟨⟨⟨h', _⟩, _⟩, _⟩
  rw [h] at h'
  exact Bool.noConfusion h'

/-- Control: where a treaty gives the pupil free schooling, the cantonal norm is defeated. -/
theorem no_collision_treaty (p : Pupil) (h : p.treatyFree = true) : ¬ Collide frameworkFree ksCofinance p :=
  not_collide_of_defeated_right ⟨treaty, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0824
