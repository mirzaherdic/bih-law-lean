import BihLaw.Defeasible

/-!
# BIH-3123, second formalization (MH-2389)

Written from the claim and the articles alone. Zakon o državljanstvu BiH čl. 11 st. 1 gives a child with residence in
BiH a right to citizenship when one parent acquired it, in whatever way. Zakon o državljanstvu RS čl. 15 st. 1 tač. b
gives it only when the parent acquired the citizenship by naturalisation.
-/

namespace BihLaw.Findings.Bih3123CrossCheck

/-- How the parent acquired the citizenship of RS (RS čl. 5). -/
inductive ParentGround where
  | descent
  | birthInRs
  /-- "prijemom državljanina Federacije Bosne i Hercegovine u državljanstvo Republike Srpske" (čl. 29 st. 1). -/
  | admissionFromFederation
  | adoption
  | naturalisation
  | treaty
  deriving Repr, DecidableEq

/-- A child for whom citizenship is sought before the ministry of RS (RS čl. 31 st. 1; state čl. 31 st. 2). Exactly one
parent is a citizen of BiH, through the citizenship of RS (state čl. 2 st. 1). -/
structure Situation where
  age : Nat
  parentGround : ParentGround
  /-- Approved temporary or permanent residence in Republika Srpska, so in BiH. -/
  approvedResidenceInRs : Bool
  /-- The child's consent (RS čl. 15 st. 2; state čl. 11 st. 2). -/
  childConsents : Bool
  /-- The child meets another ground of the RS law (čl. 6 to 14, 16, 17, 28 to 30, a treaty). -/
  otherRsGround : Bool
  /-- The authority found danger to security or public order, or another conflict with the interests of BiH (state čl. 9
  st. 2). -/
  refusalGroundFound : Bool
  deriving Repr, DecidableEq

/-- What comes of the request: whether the child obtains the citizenship of RS, and with it that of BiH. -/
structure Outcome where
  acquires : Bool
  deriving Repr, DecidableEq

def stateSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := "čl. 11 st. 1" }

def rsSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14"
    article := "čl. 15 st. 1 tač. b" }

/-- State čl. 9 st. 2: "Naturalizacija neće biti odobrena, čak ako podnosilac zahtjeva ispunjava opće uslove za
naturalizaciju, ako postoje osnovani razlozi za sumnju da bi … bila ugrožena sigurnost …" -/
def securityRefusal : Exception Situation :=
  { source := { stateSource with article := "čl. 9 st. 2" }
    holds := fun s => s.refusalGroundFound = true }

/-- State čl. 11 st. 1: "Dijete mlađe od 18 godina čiji je jedan roditelj stekao državljanstvo BiH ima pravo da dobije
državljanstvo BiH naturalizacijom ako ono ima odobren privremeni ili stalni boravak na teritoriji Bosne i Hercegovine."
"Naturalizacijom" says how the child becomes a citizen, not how the parent did: "stekao" covers every way of čl. 5. The
decision is made by the authorities of the entities (čl. 31 st. 2). Consent over 14: st. 2. -/
def right : Norm Situation Outcome :=
  { source := stateSource
    scope := fun s => s.age < 18 ∧ s.approvedResidenceInRs = true ∧ (14 ≤ s.age → s.childConsents = true)
    exceptions := [securityRefusal]
    deontic := .permission fun _ c => c.acquires = true }

/-- RS čl. 15 st. 1 tač. b: "Dijete mlađe od 18 godina stiče državljanstvo Republike Srpske: … ako dijete ima odobren
privremeni ili stalni boravak na teritoriji Republike Srpske, a jedan je roditelj stekao državljanstvo Republike Srpske
prirođenjem". Tač. a and v also need a parent naturalised in RS. The conditions are exclusive: the citizenship is
acquired on the grounds of čl. 5, and čl. 26 tač. v lets it be taken away if the conditions of čl. 15 were not met. So a
child whose parent acquired it otherwise, and who has no other ground, must not get it. -/
def onlyIfNaturalised : Norm Situation Outcome :=
  { source := rsSource
    enacted := 20140719
    scope := fun s => s.age < 18 ∧ s.parentGround ≠ .naturalisation ∧ s.otherRsGround = false
    deontic := .duty fun _ c => c.acquires = false }

theorem genuineAt (s : Situation) (hr : right.applies s) (hd : onlyIfNaturalised.scope s) :
    GenuineConflictAt right onlyIfNaturalised s :=
  ⟨⟨hr, Norm.applies_of_no_exceptions rfl hd, ⟨true⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A child of ten, a foreigner with approved residence in Republika Srpska. After its birth a parent was naturalised in
the Federation, moved to Republika Srpska and took its citizenship on request (RS čl. 29 st. 1). The other parent is a
foreigner. The child has no citizenship by descent, as the parent was no citizen when it was born. -/
def witness : Situation :=
  { age := 10, parentGround := .admissionFromFederation, approvedResidenceInRs := true, childConsents := false
    otherRsGround := false, refusalGroundFound := false }

theorem right_applies_witness : right.applies witness := by
  refine ⟨⟨by decide, rfl, by decide⟩, ?_⟩
  intro e he
  have : e = securityRefusal := by simpa [right] using he
  subst this
  exact fun h => Bool.noConfusion h

/-- **BIH-3123.** The witness is a foreign child of ten with approved residence in Republika Srpska, whose parent
became a citizen of BiH after its birth and of Republika Srpska by moving there from the Federation. State čl. 11 st. 1
gives the child a right to citizenship; under RS čl. 15 st. 1 the ministry may not grant it, because the parent did not
acquire the citizenship of RS by naturalisation. Two legal orders; no clause orders the norms. -/
theorem conflict : GenuineConflict right onlyIfNaturalised :=
  ⟨witness, genuineAt witness right_applies_witness ⟨by decide, by decide, rfl⟩⟩

/-- The same for a parent who acquired the citizenship under a treaty (RS čl. 5 tač. đ; state čl. 5 tač. e). -/
theorem conflict_treaty :
    GenuineConflictAt right onlyIfNaturalised { witness with parentGround := .treaty } := by
  refine genuineAt _ ⟨⟨by decide, rfl, by decide⟩, ?_⟩ ⟨by decide, by decide, rfl⟩
  intro e he
  have : e = securityRefusal := by simpa [right] using he
  subst this
  exact fun h => Bool.noConfusion h

/-- Control: for a parent naturalised in Republika Srpska nothing collides. -/
theorem no_conflict_if_naturalised (s : Situation) (h : s.parentGround = .naturalisation) :
    ¬ GenuineConflictAt right onlyIfNaturalised s :=
  fun hg => hg.1.2.1.1.2.1 h

end BihLaw.Findings.Bih3123CrossCheck
