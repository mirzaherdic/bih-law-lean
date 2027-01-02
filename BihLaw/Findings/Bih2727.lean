import BihLaw.Defeasible

/-!
# BIH-2727: no duty to attend the additional training after IN Service PRIDE (FBiH training programme for 2026, point 27.2), against training at least once a year (Zakon o hraniteljstvu čl. 36 st. 7, 50 st. 5): rejected

Formalized in MH-3080.

* Programme, point 27.2 (`čl. 27 st. 2`): 'Polaznici koji su edukaciju u oblasti hraniteljstva uspješno završili po IN Service PRIDE modelu edukacije nemaju obvezu pohađanja Dodatnih edukacija po
  ovom Programu edukacija.'
* Programme, point 12.3: who wants to care for children and adults 'dužan je … pohađati … kao i jednu od dodatnih edukacija'. Point 5: the programme is for those who
  'podnesu prijavu za bavljenje hraniteljstvom'.
* Law, čl. 50 st. 5: 'Hranitelj mora najmanje jedanput godišnje učestvovati u propisanim edukacijama, a u skladu sa procjenom stručnog tima nadležnog centra.' Čl. 36 st. 7:
  'Hranitelj kao i njegov bračni, odnosno vanbračni partner najmanje jedanput godišnje … učestvuje u edukacijama.' A 'hranitelj' has a contract (čl. 2 a).

**Reading.** Point 27.2 takes away a duty 'po ovom Programu', which the programme has: the additional training of point 12.3. It is written as an exception of that
duty. It gives no right to stay away from what the law asks. A carer who takes part once a year breaks nothing in the programme. An inference from the words 'po ovom
Programu edukacija', not a clause: read as a free permission to attend nothing more, the point collides with the law (`genuine_if_free_permission`).
-/

namespace BihLaw.Findings.Bih2727

/-- A person in the system of foster care, in one year. -/
structure Person where
  /-- has a contract on foster care (law čl. 2 a) -/
  carer : Bool
  /-- applies to care for children and for adults (point 12.3) -/
  appliesForBoth : Bool
  /-- completed IN Service PRIDE -/
  inServicePride : Bool
  deriving Repr

/-- Prescribed trainings the person takes part in during the year. -/
structure Year where
  additional : Nat
  basic : Nat
  deriving Repr

def programmeSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Program osnovnih i dodatnih edukacija hranitelja u Federaciji Bosne i Hercegovine za 2026. godinu",
    gazette := "not in the gazette: website of the Federal Ministry of Labour and Social Policy, broj 05-31/11-671/26 of 20. 2. 2026",
    article := article }

/-- Point 12.3, its part on the additional training, with point 27.2 as its exception (quoted above). -/
def additionalTraining : Norm Person Year :=
  { source := programmeSource "čl. 12 st. 3"
    enacted := 20260225
    scope := fun p => p.appliesForBoth = true
    exceptions := [{ source := programmeSource "čl. 27 st. 2", holds := fun p => p.inServicePride = true }]
    deontic := .duty fun _ y => 1 ≤ y.additional }

/-- Čl. 50 st. 5 with čl. 36 st. 7 (quoted above). Condition: a carer with a contract. Compliant: at least one prescribed training in the year, of either kind; which
one is for the centre's team to assess. -/
def everyYear : Norm Person Year :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 19/17", article := "čl. 36 st. 7, čl. 50 st. 5" }
    enacted := 20170323
    scope := fun p => p.carer = true
    deontic := .duty fun _ y => 1 ≤ y.additional + y.basic }

/-- Whoever takes part in one additional training honours both, whatever training came before. -/
theorem not_genuine : ¬ GenuineConflict additionalTraining everyYear :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨1, 0⟩ ⟨Nat.le_refl _, Nat.le_refl _⟩

/-- After IN Service PRIDE the programme asks nothing; only the law's duty is left. -/
theorem programme_silent (p : Person) (h : p.inServicePride = true) : ¬ additionalTraining.applies p :=
  Norm.not_applies_of_defeated ⟨_, List.mem_cons_self .., h⟩

/-- The other reading of point 27.2: a free permission to attend no additional training. -/
def freePermission : Norm Person Year :=
  { source := programmeSource "čl. 27 st. 2"
    enacted := 20260225
    scope := fun p => p.inServicePride = true
    deontic := .permission fun _ y => y.additional = 0 }

/-- Control: read so, a carer who attends nothing in the year does what the programme allows and breaks the law. -/
theorem genuine_if_free_permission : GenuineConflict freePermission everyYear :=
  ⟨⟨true, false, true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨0, 0⟩, rfl, fun h => absurd h (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2727
