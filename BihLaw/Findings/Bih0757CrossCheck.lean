import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0757, cross-check (MH-1129)

Second formalization, written without reading `BihLaw.Findings.Bih0757` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1129 and the texts in
`corpus/canton-srednjobosanski/zakon-o-visokom-obrazovanju/` (4/13) and
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (59/07 with 59/09 applied by the project).

**The texts.**

* Cantonal law čl. 67 st. 3: "Naučni institut je naučnoistraživačka organizacijska jedinica univerziteta koja obavlja
  fundamentalna, primijenjena i razvojna istraživanja …"; st. 4: "Organizacijske jedinice ne mogu imati status
  pravnoga lica."; st. 5: "Naučni institut može imati status pravnoga lica, što se utvrđuje osnivačkim aktom."
* Framework law čl. 20 st. 1: "Statut visokoškolske ustanove predviđa organizacionu strukturu unutar ustanove koju čine
  jedinice koje mogu biti fakulteti, instituti, centri, akademije ili škole."; st. 2: "… godinu dana nakon stupanja na
  snagu ovog zakona, takve jedinice neće imati pravni subjektivitet nezavisno od ustanove. U prijelaznom periodu, …
  fakulteti koji već imaju status pravnog lica … mogu taj status zadržati …"
* Theological institutions are outside both laws (framework law čl. 65, cantonal law čl. 158); cantonal laws are to be
  aligned with the framework law (čl. 63 st. 1).

**Readings.**

* The cantonal institute is a unit **of** the university (st. 3; also čl. 51 st. 2, 66 st. 1, 74), so it is an 'institut'
  among the units of čl. 20 st. 1. An institute outside any university is under neither norm. A separate legal person the
  university founds (framework law čl. 14 st. 2, second dash) is not such a unit either.
* 'Status pravnoga lica' is legal personality of the institute's own: a legal person bears rights and duties in its own
  name, which is what "pravni subjektivitet nezavisno od ustanove" denies. Powers used in the university's name
  or under its statute (cantonal čl. 70, framework čl. 20 st. 3) are not that status and stay lawful.
* Within the cantonal law st. 5 is the special rule against st. 4; that collision is settled and is not the finding.
* The framework law was published on 7. 8. 2007 and entered into force on the eighth day (čl. 66), so the year ended by
  15. 8. 2008. The transitional sentence keeps the status of faculties only, and in that year only.
* Cantonal čl. 152 let the institutions then existing work under the earlier rules, with integration to end by
  30. 9. 2014. The permission is written from 1. 10. 2014, which leaves that period out.
* Čl. 3 st. 1 and čl. 162 of the cantonal law are no clauses by which čl. 67 st. 5 gives way (the matter is regulated
  there): `yields` stays unset.

**The witness.** In 2020 a scientific institute, a unit of a university in the canton provided for in its statute, has
the status of a legal person under its founding act.
-/

namespace BihLaw.Findings.Bih0757CrossCheck

open BihLaw

/-- The kinds of unit čl. 20 st. 1 of the framework law names. -/
inductive UnitKind where
  | faculty
  | institute
  | centre
  | academy
  | school
  deriving DecidableEq, Repr

/-- A unit on a day. -/
structure Situation where
  /-- the day, `YYYYMMDD` -/
  day : Nat
  kind : UnitKind
  /-- a unit within a university's organisation (cantonal čl. 67 st. 3; framework law čl. 20 st. 1) -/
  unitOfUniversity : Bool
  /-- it does fundamental, applied and developmental research in its scientific area (cantonal čl. 67 st. 3) -/
  scientificResearch : Bool
  /-- the founding act sets the status of a legal person (cantonal čl. 67 st. 5) -/
  foundingActSetsStatus : Bool
  /-- a theological institution (framework law čl. 65, cantonal čl. 158) -/
  theological : Bool
  deriving DecidableEq, Repr

/-- The unit's status. -/
inductive Status where
  /-- a legal person of its own -/
  | ownLegalPerson
  /-- part of the university, without personality of its own -/
  | partOfUniversity
  deriving DecidableEq, Repr

/-- Cantonal law čl. 67 st. 5 with st. 3: "Naučni institut može imati status pravnoga lica, što se utvrđuje osnivačkim
aktom." -/
def instituteMayBeLegalPerson : Norm Situation Status where
  source :=
    { jurisdiction := .canton "Srednjobosanski", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Službene novine Srednjobosanskog kantona 4/13", article := "čl. 67 st. 5" }
  scope := fun s => 20141001 ≤ s.day ∧ s.theological = false ∧ s.unitOfUniversity = true ∧
    s.kind = .institute ∧ s.scientificResearch = true ∧ s.foundingActSetsStatus = true
  deontic := .permission fun _ c => c = .ownLegalPerson

/-- Framework law čl. 20 st. 2 with st. 1: one year after its entry into force "takve jedinice neće imati pravni
subjektivitet nezavisno od ustanove". All five kinds of unit are covered. -/
def unitsHaveNoPersonality : Norm Situation Status where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
      gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 20 st. 2" }
  scope := fun s => 20080815 ≤ s.day ∧ s.theological = false ∧ s.unitOfUniversity = true
  deontic := .duty fun _ c => c ≠ .ownLegalPerson

/-- A university's scientific institute in 2020, a legal person by its founding act. -/
def witness : Situation :=
  { day := 20200101, kind := .institute, unitOfUniversity := true, scientificResearch := true
    foundingActSetsStatus := true, theological := false }

/-- The institute of the witness may be a legal person under cantonal čl. 67 st. 5; as an institute within the
university, more than a year after the framework law entered into force, it may have no legal personality independent of
it (čl. 20 st. 1–2). Two legal orders, no clause giving way. -/
theorem conflict : GenuineConflict instituteMayBeLegalPerson unitsHaveNoPersonality := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne
    (by simp [instituteMayBeLegalPerson, unitsHaveNoPersonality]) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [instituteMayBeLegalPerson, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [unitsHaveNoPersonality, witness])
  · exact ⟨.ownLegalPerson, rfl, fun h => h rfl⟩

/-- Every case of the permission is a case of the prohibition: the permission can never be used lawfully. -/
theorem permission_always_collides (s : Situation) (h : instituteMayBeLegalPerson.applies s) :
    Collide instituteMayBeLegalPerson unitsHaveNoPersonality s := by
  obtain ⟨hd, ht, hu, _⟩ := h.1
  exact ⟨h, Norm.applies_of_no_exceptions rfl ⟨by omega, ht, hu⟩, .ownLegalPerson, rfl, fun h => h rfl⟩

end BihLaw.Findings.Bih0757CrossCheck
