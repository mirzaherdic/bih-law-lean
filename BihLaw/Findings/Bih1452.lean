import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1452: administrative organisations in small municipalities: not below 50.000 inhabitants (FBiH 35/05 čl. 34 st. 2) vs allowed, 'prvenstveno' in the larger ones (ZOTU čl. 33 st. 2)

Formalized in MH-1043; the real need made an open term in the cross-check (MH-1353).

Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 35/05; "35/05"):
* čl. 34 st. 2: 'Upravne organizacije, po pravilu, osnivaju se na nivou Federacije i kantona, a, izuzetno, mogu se osnivati i u općini i
  gradu - općinama sa najmanje 50.000 stanovnika, ako za njihovim osnivanjem ima stvarne potrebe i ako postoje poslovi koji spadaju u
  nadležnost upravnih organizacija.'
* čl. 34 st. 3: 'Upravne organizacije u općini i gradu mogu se osnovati samo pod uvjetom ako se poslovi iz stava 1. ovog člana ne mogu
  obavljati u okviru općinskog, odnosno gradskog organa uprave …'
* čl. 49 st. 3: 'U općini se mogu, samo izuzetno, osnivati općinski zavodi, općinske direkcije i općinske agencije … ako ima potrebe …, što
  se vrši u skladu sa odredbama člana 35. ovog Zakona.'
* čl. 1 and 154: it governs administration 'na svim nivoima vlasti u Federaciji', and the cantons must align their regulations with it.

Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 9/06, 6/20; "ZOTU"):
* čl. 33 st. 2: 'Upravne organizacije, osnivaju se na razini Županije, a iznimno mogu se osnivati i u gradu i općini, i to prvenstveno u većim
  općinama, ako za njihovim osnivanjem ima stvarne potrebe i ako postoje poslovi koji spadaju u nadležnost upravnih organizacija.'
* čl. 33 st. 3: the same condition as 35/05 čl. 34 st. 3. Čl. 46 st. 3: the same as 35/05 čl. 49 st. 3.

**The federal exception is exhaustive.** The rule is the federal and cantonal level; municipalities come in 'izuzetno', named with their
least size. A municipality below it stays under the rule: no administrative organisation is founded there. Čl. 49 st. 3 names the kinds
of municipal organisations and repeats the exception ('samo izuzetno'); it neither repeats nor lifts the threshold.

**Whom the threshold binds.** The dash ties 'sa najmanje 50.000 stanovnika' to 'općinama': municipalities are bound on every reading.
Whether cities are too is left open; the federal norm here is limited to municipalities, the narrower reading, and the conflict needs no more.

**The cantonal rule has no threshold.** 'Prvenstveno' (first of all) gives the larger municipalities precedence; it does not shut the
smaller ones out.

Modelling choices. The conduct is whether the municipality founds an administrative organisation of its own (a joint one with a city or
another municipality is not modelled). 'Stvarna potreba' is an open term: the conflict holds where the need has been determined.
-/

namespace BihLaw.Findings.Bih1452

open BihLaw

inductive Unit where
  | city
  | municipality
  deriving Repr, DecidableEq

/-- A city or municipality of the canton and the tasks an administrative organisation would take. -/
structure Situation where
  unit : Unit
  inhabitants : Nat
  /-- 'postoje poslovi koji spadaju u nadležnost upravnih organizacija' -/
  suitableTasks : Bool
  /-- the tasks cannot be done within a body of the administration (st. 3 of both articles) -/
  notWithinBody : Bool
  deriving Repr

/-- The need for the organisation, in both laws. -/
def realNeed : OpenTerm Situation :=
  { term := "ako za njihovim osnivanjem ima stvarne potrebe"
    source := { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
                act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj",
                gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article := "čl. 33 st. 2" }
    decidedBy := "the organ that founds the organisation (ZOTU čl. 45 st. 3, 46 st. 4: the mayor)"
    why := "neither law says when a need is real" }

/-- Whether the unit founds an administrative organisation. -/
structure Conduct where
  founds : Bool
  deriving Repr

/-- 35/05 čl. 34 st. 2 (quoted above): below the threshold none is founded. Conditions: a municipality with fewer than 50.000 inhabitants. -/
def noneBelowThreshold : Norm Situation Conduct :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 35/05", article := "čl. 34 st. 2" }
    enacted := 20050628
    scope := fun s => s.unit = .municipality ∧ s.inhabitants < 50000
    deontic := .duty fun _ c => c.founds = false }

/-- ZOTU čl. 33 st. 2 with st. 3 (quoted above): the organisation may be founded. Conditions: a city or municipality (the situation type), a
real need, suitable tasks, and tasks that cannot be done within a body of the administration. -/
def allowedAnywhere : Norm Situation Conduct :=
  { source := { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
                act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj",
                gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article := "čl. 33 st. 2" }
    enacted := 20061007
    scope := fun s => realNeed.Holds s ∧ s.suitableTasks = true ∧ s.notWithinBody = true
    deontic := .permission fun _ c => c.founds = true }

/-- They collide in every municipality below the threshold that meets the canton's conditions. -/
theorem collide_below (s : Situation) (hu : s.unit = .municipality) (hi : s.inhabitants < 50000) (hn : realNeed.Holds s)
    (ht : s.suitableTasks = true) (hb : s.notWithinBody = true) : Collide allowedAnywhere noneBelowThreshold s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hn, ht, hb⟩, Norm.applies_of_no_exceptions rfl ⟨hu, hi⟩, ⟨true⟩, rfl,
    fun h => by cases h⟩

/-- A municipality of 20.000 inhabitants with tasks for an agency that its services cannot do. -/
def witness : Situation := ⟨.municipality, 20000, true, true⟩

/-- In the witness the need for the agency has been found real (an open term, hence the hypothesis). The cantonal law
lets it found the agency; under the federal law municipalities may do so only from 50.000 inhabitants. Two legal orders, and neither law
yields to the other. -/
theorem conflict (h : Determined [realNeed] witness) : GenuineConflict allowedAnywhere noneBelowThreshold :=
  ⟨witness, collide_below _ rfl (by decide) (h _ (List.Mem.head _)) rfl rfl,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- Control: from 50.000 inhabitants on the two do not collide. -/
theorem none_from_threshold (s : Situation) (h : 50000 ≤ s.inhabitants) : ¬ Collide allowedAnywhere noneBelowThreshold s :=
  fun hc => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hc.2.1.1.2 h)

end BihLaw.Findings.Bih1452
