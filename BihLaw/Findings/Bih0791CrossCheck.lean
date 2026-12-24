import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0791, cross-check (MH-1137)

Second formalization, written without reading `BihLaw.Findings.Bih0791` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1137 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` and
`corpus/canton-zapadnohercegovacki/zakon-o-visokom-obrazovanju/`.

**The texts.**

* Framework law čl. 20 st. 1: "… organizacionu strukturu unutar ustanove koju čine jedinice koje mogu biti fakulteti,
  instituti, centri, akademije ili škole."; st. 2: "… godinu dana nakon stupanja na snagu ovog zakona, takve jedinice
  neće imati pravni subjektivitet nezavisno od ustanove. U prijelaznom periodu, …, fakulteti koji već imaju status
  pravnog lica … mogu taj status zadržati, …"
* Cantonal law čl. 61 (paragraphs printed (1), (3) to (6)): (4) "Znanstveni institut je znanstvenoistraživačka
  ustrojbena jedinica sveučilišta …"; (5) "Ustrojbene jedinice ne mogu imati status pravne osobe."; (6) "Znanstveni
  institut može imati status pravne osobe što se utvrđuje osnivačkim aktom."

**Readings.**

* The institute of (6) is the one (4) defines: a unit of the university, so one of the 'instituti' of čl. 20 st. 1. It
  is not a separate legal person the university founds beside itself (framework law čl. 14 st. 2).
* (6) is an exception to (5) within the cantonal law and carves nothing out of the state law.
* 'Status pravne osobe' of a unit is a legal personality of its own, what čl. 20 st. 2 calls 'pravni subjektivitet
  nezavisno od ustanove'. Limited powers to act in the university's name (čl. 64) are something else.
* Čl. 66 of the framework law: in force on the eighth day after publication (59/07 of 7 August 2007), 15 August 2007;
  the year ends on 15 August 2008. The transitional sentence covers only faculties before that day. The cantonal law
  is later (10/09 of 6 July 2009, eighth day 14 July 2009), so the permission never had a lawful period.
* Theological institutions are outside both laws (čl. 65; čl. 160). Cantonal čl. 15 st. 5 (co-founders of a public
  institution may agree which laws apply) is an exception of the cantonal norm.
-/

namespace BihLaw.Findings.Bih0791CrossCheck

open BihLaw

/-- The kinds of unit čl. 20 st. 1 of the framework law lists. -/
inductive UnitKind where
  | fakultet
  | institut
  | centar
  | akademija
  | skola
  deriving DecidableEq, Repr

/-- A unit within a higher education institution. -/
structure OrgUnit where
  kind : UnitKind
  /-- the unit belongs to a university (else to a college) -/
  ofUniversity : Bool
  /-- "obavlja fundamentalna, primijenjena i razvojna istraživanja" -/
  doesResearch : Bool
  theological : Bool
  /-- the institution falls under the cantonal law (čl. 1, čl. 2 st. 1) -/
  underCantonalLaw : Bool
  /-- a public institution whose co-founders agreed on another law (cantonal čl. 15 st. 5) -/
  foundersChoseOtherLaw : Bool
  /-- the day on which the status is looked at, `YYYYMMDD` -/
  day : Nat
  deriving DecidableEq, Repr

/-- The status the founding act gives the unit. -/
inductive Status where
  | ownLegalPersonality
  | partOfInstitutionOnly
  deriving DecidableEq, Repr

/-- Cantonal law čl. 15 st. 5. -/
def otherLawAgreed : Exception OrgUnit where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article := "čl. 15 st. 5" }
  holds := fun u => u.foundersChoseOtherLaw = true

/-- Cantonal law čl. 61 (6) with the definition in (4): a scientific institute, a research unit of the university,
may have the status of a legal person. In force from 14 July 2009. -/
def institutePersonality : Norm OrgUnit Status where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article := "čl. 61 st. 6" }
  enacted := 20090714
  scope := fun u => u.kind = .institut ∧ u.ofUniversity = true ∧ u.doesResearch = true ∧ u.theological = false ∧
    u.underCantonalLaw = true ∧ 20090714 ≤ u.day
  exceptions := [otherLawAgreed]
  deontic := .permission fun _ c => c = .ownLegalPersonality

/-- Framework law čl. 20 st. 2 with st. 1: from one year after entry into force, no unit of any listed kind has legal
personality independent of the institution. -/
def noUnitPersonality : Norm OrgUnit Status where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
      gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 20 st. 2" }
  enacted := 20070815
  scope := fun u => u.theological = false ∧ 20080815 ≤ u.day
  deontic := .duty fun _ c => c = .partOfInstitutionOnly

/-- A research institute of a university under the cantonal law, in 2010. -/
def witness : OrgUnit :=
  { kind := .institut, ofUniversity := true, doesResearch := true, theological := false, underCantonalLaw := true
    foundersChoseOtherLaw := false, day := 20100101 }

/-- In January 2010 the founding act of a research institute within a university gives it the status of a legal person.
Cantonal čl. 61 (6) allows it; čl. 20 st. 2 of the framework law, whose year ran out in August 2008, denies every
such unit a personality of its own. Two legal orders, no clause giving way: nothing reconciles them. -/
theorem conflict : GenuineConflict institutePersonality noUnitPersonality := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [institutePersonality, noUnitPersonality])
    (fun h => h) (fun h => h)⟩
  · exact ⟨by simp [institutePersonality, witness], by simp [institutePersonality, otherLawAgreed, witness]⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [noUnitPersonality, witness])
  · exact ⟨.ownLegalPersonality, rfl, fun h => by cases h⟩

/-- Wherever the cantonal permission governs, it collides: it has no case the framework law leaves open. -/
theorem always_collides (u : OrgUnit) (h : institutePersonality.applies u) :
    Collide institutePersonality noUnitPersonality u := by
  obtain ⟨⟨h1, h2, h3, h4, h5, h6⟩, h7⟩ := h
  refine ⟨⟨⟨h1, h2, h3, h4, h5, h6⟩, h7⟩, Norm.applies_of_no_exceptions rfl ⟨h4, ?_⟩,
    .ownLegalPersonality, rfl, fun h => by cases h⟩
  omega

end BihLaw.Findings.Bih0791CrossCheck
