import BihLaw.Defeasible

/-!
# BIH-2329, cross-check (MH-2385)

Second formalization, written without reading `BihLaw.Findings.Bih2329` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2385 and the text of the three acts in `corpus/`.

* State Zakon o državljanstvu BiH (22/16, consolidated) čl. 22 st. 1: a child under 18 who has acquired or is guaranteed
  another citizenship and still lives in BiH "prestaje državljanstvo BiH otpustom na zahtjev: … c) jednog roditelja, koji
  izvršava roditeljske dužnosti i čije državljanstvo BiH je izgubljeno otpustom a drugi roditelj, koji je državljanin
  Bosne i Hercegovine, se slaže"; st. 2: over 14, the child's consent. 'Prestaje', not 'može': the release is granted.
  The entity's authority decides (čl. 31 st. 2). Čl. 17: not if the child is left stateless.
* FBiH Zakon o državljanstvu (34/16) čl. 21 st. 1: the same four cases, but the child lives in the Federation, the
  parent's citizenship of the *Federation* ended by release, and in tač. c the consenting parent is one "koji je
  državljanin Federacije".
* FBiH Pravilnik čl. 68 st. 2 and 69 st. 1 and 2: a child's application is decided on čl. 21, and is granted or refused
  according to "ispunjenja uvjeta utvrđenih u … članu 21."; čl. 36 st. 2 tač. c asks for the consent of the other parent
  'koji je državljanin Federacije'.

**One ruling, two citizenships**: release ends the citizenship of BiH and of the entity together (state čl. 27; FBiH čl. 2
st. 2 and 3; Pravilnik čl. 80 st. 2 tač. a), so the conduct is the one ruling on the child's application.

**The other cases of čl. 21 do not take the child in.** All four are encoded in the duty (`Cl21Case`). A parent who is a citizen
of Republika Srpska is a citizen of BiH (state čl. 2 st. 1), so neither a foreigner nor stateless (tač. b), and has not
been released (tač. a). No clause of the FBiH law yields to the state law: čl. 1 'u skladu sa' and Pravilnik čl. 3 st. 2 'istovremeno
primjenjuju' order nothing; state čl. 1 st. 2 makes the entity norm unlawful where it collides and reconciles nothing.
-/

namespace BihLaw.Findings.Bih2329CrossCheck

inductive Entity where
  | federacija
  | republikaSrpska
  deriving Repr, DecidableEq

inductive Place where
  | federacija
  | republikaSrpska
  | brckoDistrikt
  | inozemstvo
  deriving Repr, DecidableEq

/-- A person's citizenship: of BiH through an entity, of BiH without a declared entity citizenship (state čl. 30 st. 2),
foreign only, or none. -/
inductive Citizenship where
  | entity (e : Entity)
  | undeclared
  | foreign
  | stateless
  deriving Repr, DecidableEq

/-- Who applies for the child. -/
inductive Applicant where
  | bothParents
  | oneParent
  | adopter
  deriving Repr, DecidableEq

structure Situation where
  /-- The entity whose citizen the child is. -/
  childOf : Entity
  /-- The entity whose authority decides. -/
  decidedBy : Entity
  childAge : Nat
  childConsents : Bool
  livesIn : Place
  /-- Has acquired, or is guaranteed, the citizenship of another state. -/
  foreignCitizenship : Bool
  leftStateless : Bool
  applicant : Applicant
  /-- The entity (and with it BiH) from whose citizenship the applicant (the first parent, the adopter) was released. -/
  releasedFrom : Option Entity
  /-- The applicant exercises the parental duties. -/
  parentalDuties : Bool
  fullAdoption : Bool
  /-- The same for the other parent. -/
  otherReleasedFrom : Option Entity
  otherAlive : Bool
  otherDeprived : Bool
  otherCitizenship : Citizenship
  otherAgrees : Bool
  /-- Filed before the FBiH law entered into force (5. 5. 2016) and then undecided. -/
  filedBeforeFbihLaw : Bool
  deriving Repr, DecidableEq

inductive Ruling where
  | granted
  | refused
  deriving Repr, DecidableEq

/-- 'državljanin Bosne i Hercegovine'. -/
def Citizenship.OfBiH (c : Citizenship) : Prop := c ≠ .foreign ∧ c ≠ .stateless

/-- FBiH čl. 21 st. 1 tač. a to d, with st. 2 for a to c. -/
def Cl21Case (s : Situation) : Prop :=
  ((14 < s.childAge → s.childConsents = true) ∧
    ((s.applicant = .bothParents ∧ s.releasedFrom = some .federacija ∧ s.otherReleasedFrom = some .federacija) ∨
     (s.applicant = .oneParent ∧ s.releasedFrom = some .federacija ∧
        (s.otherAlive = false ∨ s.otherDeprived = true ∨ s.otherCitizenship = .foreign ∨ s.otherCitizenship = .stateless)) ∨
     (s.applicant = .oneParent ∧ s.parentalDuties = true ∧ s.releasedFrom = some .federacija ∧
        s.otherCitizenship = .entity .federacija ∧ s.otherAgrees = true))) ∨
  (s.applicant = .adopter ∧ s.releasedFrom = some .federacija ∧ s.fullAdoption = true)

/-- FBiH čl. 21: the lead-in of st. 1 and one of its cases. -/
def MeetsCl21 (s : Situation) : Prop :=
  s.childOf = .federacija ∧ s.childAge < 18 ∧ s.foreignCitizenship = true ∧ s.livesIn = .federacija ∧ Cl21Case s

/-- FBiH čl. 49: undecided earlier applications are finished under the law more favourable to the party. -/
def earlierApplication : Exception Situation where
  source := ⟨.fbih, .law, "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    "Službene novine Federacije BiH 34/16", "čl. 49"⟩
  holds s := s.filedBeforeFbihLaw = true

/-- FBiH čl. 21 with Pravilnik čl. 68 st. 2 and 69 st. 1 and 2. Conditions: release is sought for a child under 18 who is a
citizen of the Federation, before the Federation's authority. It is granted only if čl. 21 is met. -/
def onlyUnderCl21 : Norm Situation Ruling where
  source := ⟨.fbih, .law, "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    "Službene novine Federacije BiH 34/16", "čl. 21 st. 1 tač. c"⟩
  scope s := s.childOf = .federacija ∧ s.decidedBy = .federacija ∧ s.childAge < 18
  exceptions := [earlierApplication]
  deontic := .duty fun s r => r = .granted → MeetsCl21 s

/-- State čl. 17: no loss of citizenship that leaves the person stateless. -/
def stateless : Exception Situation where
  source := ⟨.state, .law, "Zakon o državljanstvu Bosne i Hercegovine",
    "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    "čl. 17"⟩
  holds s := s.leftStateless = true

/-- State čl. 22 st. 1 tač. c with st. 2 and čl. 31 st. 2. Conditions: a child under 18, with another citizenship acquired
or guaranteed, living in BiH; one parent applies, who exercises the parental duties and lost the citizenship of BiH by
release (from either entity); the other parent is a citizen of BiH and agrees; over 14 the child consents; the authority of
the child's entity decides. The citizenship ends by release: the application is granted. -/
def releaseCaseC : Norm Situation Ruling where
  source := ⟨.state, .law, "Zakon o državljanstvu Bosne i Hercegovine",
    "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    "čl. 22 st. 1 tač. c"⟩
  scope s := s.decidedBy = s.childOf ∧ s.childAge < 18 ∧ s.foreignCitizenship = true ∧ s.livesIn ≠ .inozemstvo ∧
    s.applicant = .oneParent ∧ s.parentalDuties = true ∧ s.releasedFrom ≠ none ∧
    s.otherCitizenship.OfBiH ∧ s.otherAgrees = true ∧ (14 < s.childAge → s.childConsents = true)
  exceptions := [stateless]
  deontic := .duty fun _ r => r = .granted

/-- A child of 10, citizen of the Federation, living there and guaranteed a foreign citizenship. The parent who cares for it
was released from the citizenship of the Federation and applies; the other parent, alive and with parental rights, has the
citizenship `c` and agrees. -/
def child (c : Citizenship) : Situation :=
  { childOf := .federacija, decidedBy := .federacija, childAge := 10, childConsents := false, livesIn := .federacija,
    foreignCitizenship := true, leftStateless := false, applicant := .oneParent, releasedFrom := some .federacija,
    parentalDuties := true, fullAdoption := false, otherReleasedFrom := none, otherAlive := true,
    otherDeprived := false, otherCitizenship := c, otherAgrees := true, filedBeforeFbihLaw := false }

theorem fbih_applies (c : Citizenship) : onlyUnderCl21.applies (child c) := by
  refine ⟨⟨rfl, rfl, by simp [child]⟩, ?_⟩
  intro e he
  simp only [onlyUnderCl21, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [earlierApplication, child]

theorem state_applies {c : Citizenship} (hc : c.OfBiH) : releaseCaseC.applies (child c) := by
  refine ⟨⟨rfl, by simp [child], rfl, by simp [child], rfl, rfl, by simp [child], hc, rfl, by simp [child]⟩, ?_⟩
  intro e he
  simp only [releaseCaseC, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [stateless, child]

/-- For this child, čl. 21 is met exactly where the other parent is a citizen of the Federation, a foreigner or stateless. -/
theorem meets_iff (c : Citizenship) :
    MeetsCl21 (child c) ↔ c = .entity .federacija ∨ c = .foreign ∨ c = .stateless := by
  simp only [MeetsCl21, Cl21Case, child]
  cases c with
  | entity e => cases e <;> simp
  | undeclared => simp
  | foreign => simp
  | stateless => simp

theorem unsettled : ¬ Settled releaseCaseC onlyUnderCl21 ∧ ¬ Settled onlyUnderCl21 releaseCaseC :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Whenever the other parent is a citizen of BiH but not of the Federation, no ruling honours both norms. -/
theorem conflict_at {c : Citizenship} (hc : c.OfBiH) (hf : c ≠ .entity .federacija) :
    GenuineConflictAt releaseCaseC onlyUnderCl21 (child c) := by
  refine ⟨⟨state_applies hc, fbih_applies c, ?_⟩, unsettled⟩
  intro r ⟨h1, h2⟩
  rcases (meets_iff c).1 (h2 h1) with h | h | h
  · exact hf h
  · exact hc.1 h
  · exact hc.2 h

/-- Witness: the child above, whose other parent is a citizen of Republika Srpska and agrees. State čl. 22 st. 1 tač. c ends
its citizenship by release; FBiH čl. 21 has no case for it, so the application must be refused. -/
theorem conflict : GenuineConflict releaseCaseC onlyUnderCl21 :=
  ⟨child (.entity .republikaSrpska), conflict_at (by simp [Citizenship.OfBiH]) (by simp)⟩

/-- Control: where the other parent is a citizen of the Federation, granting the release honours both. -/
theorem no_collision_if_other_parent_of_federation :
    ¬ Collide releaseCaseC onlyUnderCl21 (child (.entity .federacija)) :=
  fun h => h.2.2 .granted ⟨rfl, fun _ => (meets_iff _).2 (Or.inl rfl)⟩

/-- The reading not taken: čl. 21 lists cases of release and leaves the others open, so it does not order a refusal.
Pravilnik čl. 69 st. 2 speaks against it. -/
theorem no_conflict_if_list_is_open :
    ¬ GenuineConflict releaseCaseC
      { onlyUnderCl21 with deontic := .duty fun s r => MeetsCl21 s → r = .granted } :=
  fun ⟨_, h, _⟩ => h.2.2 .granted ⟨rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih2329CrossCheck
