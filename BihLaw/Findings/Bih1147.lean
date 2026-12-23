import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1147: child with developmental difficulties in Hercegovačko-neretvanski kanton: preschool education in a regular or in a special kindergarten, with no condition (Zakon o predškolskom odgoju čl. 20 st. 1) vs in a special institution only where it cannot be organised in a preschool institution (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 12 st. 1, čl. 20)

Formalized in MH-930.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 12 (title
'Integracijski programi za djecu s posebnim potrebama') st. 1: 'Djeca s posebnim potrebama uključuju se u predškolske
ustanove prema programima koji su prilagođeni njihovim individualnim potrebama.' čl. 20: 'U slučajevima kada se za djecu
predškolskog uzrasta s posebnim potrebama ne može organizirati odgojnoobrazovni rad u predškolskoj ustanovi, taj rad može
se djelimično ili u potpunosti obavljati u posebnim predškolskim odgojno-obrazovnim ustanovama.'

Zakon o predškolskom odgoju (Narodne novine Hercegovačko-neretvanske županije 5/00), čl. 20 st. 1: 'U dječjim vrtićima
predškolski odgoj djece s teškoćama u psiho-fizičkom razvoju može se izvoditi po posebnim programima i metodama rada u
sklopu redovitoga dječjeg vrtića ili u dječjim vrtićima za djecu s posebnim potrebama predškolske dobi.' st. 2: an expert
commission establishes the kind and degree of the difficulty and the need for preschool education.

Modelling choices.
* Situation: a child of preschool age in the canton. Conduct: where the child's preschool education is carried out, wholly in
  a regular kindergarten, partly or wholly in a special one.
* The framework duty is čl. 12 st. 1, not an a contrario reading of čl. 20: children with special needs 'uključuju se u
  predškolske ustanove', and čl. 20 is written as the exception for the cases where that cannot be organised. So čl. 20 is an
  `Exception`. 'Predškolska ustanova' in both is the ordinary one: čl. 20 sets it against 'posebne' institutions, and
  čl. 12 speaks of integration. If čl. 12 were met by a special institution, the condition of čl. 20 would be idle.
* 'Ne može organizirati' is a fact about the regular kindergarten (`regularCanOrganise`), not an evaluative term: in the
  witness the adapted programme is already being carried out there, so it can be.
* HNK čl. 20 st. 1 sets the two places side by side with 'ili' and no condition; st. 2 gives the commission the kind and
  degree of the difficulty and the need for education, not the place. A child with 'teškoće u psiho-fizičkom razvoju' is a
  child 's posebnim potrebama' (HNK čl. 17 st. 1 item 2 a says so); the framework's group is wider.
* The remaining doubt: čl. 20 st. 1 may only list the forms and leave the choice to whoever applies both laws. It would
  still allow, by its words, what the framework law excludes.
* Binding force: framework čl. 3 (the cantons' education authorities and the registered institutions 'obavezni su
  primjenjivati i poštivati principe i norme utvrđene ovim zakonom'), čl. 51 (cantonal laws to be aligned within six
  months), čl. 1 st. 2. No provision in corpus ranks the framework law above cantonal law; whether the State could bind
  the cantons in preschool education is a constitutional question this module does not decide. No clause of either act
  orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1147

/-- A child of preschool age in Hercegovačko-neretvanski kanton. -/
structure Child where
  /-- Difficulties in development ('teškoće u psiho-fizičkom razvoju'), established by the commission (HNK čl. 20 st. 2). -/
  developmentalDifficulty : Bool
  /-- Another special need (for instance a gifted child). -/
  otherSpecialNeed : Bool
  /-- The educational work for the child can be organised in a regular kindergarten. -/
  regularCanOrganise : Bool
  deriving Repr

/-- Where the child's preschool education is carried out. -/
inductive Place where
  | regular
  | partlySpecial
  | special
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o predškolskom odgoju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00",
    article := article }

/-- Framework čl. 20: 'U slučajevima kada se za djecu predškolskog uzrasta s posebnim potrebama ne može organizirati
odgojnoobrazovni rad u predškolskoj ustanovi, taj rad može se djelimično ili u potpunosti obavljati u posebnim predškolskim
odgojno-obrazovnim ustanovama.' -/
def cannotBeOrganised : Exception Child :=
  { source := frameworkSource "čl. 20"
    holds := fun c => c.regularCanOrganise = false }

/-- Framework čl. 12 st. 1: 'Djeca s posebnim potrebama uključuju se u predškolske ustanove prema programima koji su
prilagođeni njihovim individualnim potrebama.'

Conditions encoded: a child with special needs, difficulties in development included. Compliant: the education is carried
out in a regular preschool institution. Exception: čl. 20. -/
def frameworkInclusion : Norm Child Place :=
  { source := frameworkSource "čl. 12 st. 1"
    scope := fun c => c.developmentalDifficulty = true ∨ c.otherSpecialNeed = true
    exceptions := [cannotBeOrganised]
    deontic := .duty fun _ p => p = .regular }

/-- HNK čl. 20 st. 1: '… predškolski odgoj djece s teškoćama u psiho-fizičkom razvoju može se izvoditi … u sklopu redovitoga
dječjeg vrtića ili u dječjim vrtićima za djecu s posebnim potrebama predškolske dobi.'

Conditions encoded: a child with difficulties in development. Allowed: a regular or a special kindergarten. -/
def cantonPlace : Norm Child Place :=
  { source := cantonSource "čl. 20 st. 1"
    scope := fun c => c.developmentalDifficulty = true
    deontic := .permission fun _ p => p = .regular ∨ p = .special }

/-- Witness: a child with a mild hearing impairment, established by the commission, for whom the regular kindergarten in
Konjic already carries out an adapted programme; the child is moved to a special kindergarten. -/
def witness : Child :=
  { developmentalDifficulty := true, otherSpecialNeed := false, regularCanOrganise := true }

theorem framework_applies : frameworkInclusion.applies witness := by
  refine ⟨Or.inl rfl, ?_⟩
  intro e he
  simp only [frameworkInclusion, List.mem_cons, List.mem_nil_iff, or_false] at he
  subst he
  simp [cannotBeOrganised, witness]

/-- Both norms govern the witness: the cantonal law allows the special kindergarten without a condition; the framework law
includes the child in a regular preschool institution, and its exception does not apply because the work can be organised
there. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkInclusion cantonPlace :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.special, Or.inr rfl, fun h => Place.noConfusion h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the work cannot be organised in the regular kindergarten, framework čl. 20 opens the special one and
nothing collides. -/
theorem no_collision_cannotBeOrganised :
    ¬ Collide frameworkInclusion cantonPlace { witness with regularCanOrganise := false } :=
  not_collide_of_defeated_left ⟨cannotBeOrganised, by simp [frameworkInclusion], rfl⟩

end BihLaw.Findings.Bih1147
