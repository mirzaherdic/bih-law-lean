import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0826, cross-check (MH-1145)

Second formalization, written without reading `BihLaw.Findings.Bih0826` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1145 and the two laws in `corpus/`.

**State framework law** (18/03):

* čl. 42: "U svim javnim i privatnim školama u Bosni i Hercegovini uspostavit će se i primjenjivati zajedničko jezgro
  nastavnih planova i programa."
* čl. 31 st. 2: "Samo međunarodne privatne škole mogu imati nastavne planove i programe koji u potpunosti ne pokrivaju
  zajedničko jezgro nastavnih planova i programa."

**Kanton Sarajevo** (27/24):

* čl. 32 st. 1: "U školi koja ispunjava uslove predviđene pozitivno pravnim propisima mogu se realizirati nastavni
  planovi i programi drugih država, asocijacija država ili međunarodni programi, isključivo uz saglasnost
  Ministarstva."
* čl. 32 st. 2: a diploma earned under such a plan is equivalent to one earned under the plan of the corresponding
  school in the canton.
* čl. 129 st. 3: parents share the cost of schooling "po programima drugih država i međunarodnim programima u javnim
  ustanovama koje realiziraju međunarodne programe": public schools are meant too.
* čl. 29 st. 1: "Nastavni planovi i programi iz člana 28. ovog zakona obavezno sadrže zajedničku jezgru …": the plans of
  čl. 28 (the canton's own), not those of čl. 32.

**Reading.** 'Uslove predviđene pozitivno pravnim propisima' qualifies the *school* ('u školi koja ispunjava'), not
the plan: premises, staff, registration, the standards of st. 5. On the other reading, where the condition brings in
the framework law's own rule on the plan, the permission reaches no plan that rule forbids and nothing collides
(`no_conflict_if_condition_includes_core`). The text speaks of the school, and čl. 29 st. 1 and čl. 31 st. 3 say
so where the law wants the core or domestic subjects taught.

**Changed after the comparison** (the blind version is commit 6784e8f13, which proved the same conflict): the agreement
of čl. 32 st. 5 is a condition, as in the first module; and `conflict_school_wide` answers the first module's other
reading of the framework law, on which a school that applies the core in its other classes may add a plan that does not
cover it. The blind version did not consider it. Čl. 32 does not require such other classes, so on that reading too the
two laws collide, in a school that teaches by the foreign plan alone.
-/

namespace BihLaw.Findings.Bih0826CrossCheck

open BihLaw

/-- A school in Kanton Sarajevo and the Ministry's consent. -/
structure Situation where
  /-- a 'javna ustanova'; otherwise private -/
  publicSchool : Bool
  /-- 'međunarodna' school -/
  international : Bool
  /-- the school meets the conditions the regulations in force set for it -/
  schoolMeetsConditions : Bool
  /-- 'isključivo uz saglasnost Ministarstva' -/
  ministryConsent : Bool
  /-- the agreement of čl. 32 st. 5 is signed -/
  agreement : Bool
  /-- the school applies the common core in classes that do not follow the foreign plan -/
  coreInOtherClasses : Bool

/-- The plan and programme the school teaches by. -/
structure Plan where
  /-- of another state, an association of states, or international -/
  foreignOrInternational : Bool
  /-- it covers the common core in full -/
  coversCore : Bool

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- čl. 31 st. 2: 'samo međunarodne privatne škole'. -/
def internationalPrivate : Exception Situation :=
  { source := okvirni "čl. 31 st. 2", holds := fun s => s.international = true ∧ s.publicSchool = false }

/-- čl. 42 with čl. 31 st. 2: the plan of every school, public or private, covers the common core in full, but for
international private schools. -/
def commonCore : Norm Situation Plan :=
  { source := okvirni "čl. 31 st. 2; čl. 42"
    enacted := 20030701
    scope := fun _ => True
    exceptions := [internationalPrivate]
    deontic := .duty fun _ p => p.coversCore = true }

/-- čl. 32 st. 1: a school that meets the conditions may, with the Ministry's consent, teach by a foreign or
international plan. The article sets no condition on what the plan covers. -/
def foreignProgrammes : Norm Situation Plan :=
  { source := ks "čl. 32 st. 1, 2; čl. 129 st. 3"
    enacted := 20240719
    scope := fun s => s.schoolMeetsConditions = true ∧ s.ministryConsent = true ∧ s.agreement = true
    deontic := .permission fun _ p => p.foreignOrInternational = true }

/-- They collide in every school with conditions and consent that is not an international private one. -/
theorem collide_of (s : Situation) (hm : s.schoolMeetsConditions = true) (hc : s.ministryConsent = true)
    (ha : s.agreement = true) (hs : ¬ (s.international = true ∧ s.publicSchool = false)) : Collide foreignProgrammes commonCore s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, hc, ha⟩, ⟨trivial, ?_⟩, ⟨true, false⟩, rfl, by simp⟩
  intro e he
  simp [commonCore] at he
  subst he
  exact hs

def witness : Situation :=
  { publicSchool := true, international := false, schoolMeetsConditions := true, ministryConsent := true
    agreement := true, coreInOtherClasses := true }

/-- **Witness**: a public school in Kanton Sarajevo that meets the conditions and has the Ministry's consent teaches
by an international programme that does not cover the common core in full. The canton allows it; the state law
allows such a plan only to international private schools. The orders differ, and no clause of either law yields. -/
theorem conflict : GenuineConflict foreignProgrammes commonCore :=
  ⟨witness, collide_of witness rfl rfl rfl (by simp [witness]),
    unsettled_of_order_ne (by simp [foreignProgrammes, commonCore, ks, okvirni]) (fun h => h) (fun h => h)⟩

/-- The other reading of čl. 31 st. 2 with čl. 42: it is enough that the school applies the core in its other
classes. -/
def commonCoreSchoolWide : Norm Situation Plan :=
  { commonCore with
    deontic := .duty fun s p => p.coversCore = true ∨ s.coreInOtherClasses = true }

/-- A public school that teaches by the foreign plan only. -/
def onlyForeign : Situation := { witness with coreInOtherClasses := false }

/-- On that reading the collision stays for a school all of whose classes follow the foreign plan. -/
theorem conflict_school_wide : GenuineConflict foreignProgrammes commonCoreSchoolWide := by
  refine ⟨onlyForeign, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨trivial, ?_⟩, ⟨true, false⟩, rfl, ?_⟩,
    unsettled_of_order_ne (by simp [foreignProgrammes, commonCoreSchoolWide, commonCore, ks, okvirni]) (fun h => h)
      (fun h => h)⟩
  · intro e he
    simp [commonCoreSchoolWide, commonCore] at he
    subst he
    simp [internationalPrivate, onlyForeign, witness]
  · simp [onlyForeign]

/-- An international private school is outside the state prohibition. -/
theorem no_conflict_international_private (s : Situation) (hi : s.international = true)
    (hp : s.publicSchool = false) : ¬ GenuineConflictAt foreignProgrammes commonCore s :=
  not_genuine_of_defeated (Or.inr ⟨internationalPrivate, by simp [commonCore], hi, hp⟩)

/-- The reading not taken: the conditions of čl. 32 st. 1 include the framework law's rule on the plan. -/
def foreignProgrammesWithCore : Norm Situation Plan :=
  { foreignProgrammes with
    deontic := .permission fun s p => p.foreignOrInternational = true ∧
      (p.coversCore = true ∨ (s.international = true ∧ s.publicSchool = false)) }

theorem no_conflict_if_condition_includes_core : ¬ GenuineConflict foreignProgrammesWithCore commonCore := by
  intro ⟨s, ⟨_, hd, p, hp, hn⟩, _⟩
  rcases hp.2 with h | h
  · exact hn h
  · exact hd.2 internationalPrivate (by simp [commonCore]) h

end BihLaw.Findings.Bih0826CrossCheck
