import BihLaw.Defeasible

/-!
# BIH-3124, second formalization (MH-2389)

Written from the claim and the articles alone. Zakon o državljanstvu RS čl. 9 st. 1 and 2 and čl. 8 st. 2 and 3 give a
child of parents (or of one parent) with the citizenship of the Federation the citizenship of Republika Srpska if the
parents agree. Zakon o državljanstvu BiH čl. 28 st. 1 gives the child the citizenship of the parent's entity.
-/

namespace BihLaw.Findings.Bih3124CrossCheck

inductive Entity where
  | federation
  | republikaSrpska
  deriving Repr, DecidableEq

inductive BirthPlace where
  | inRs
  | inFederation
  | abroad
  deriving Repr, DecidableEq

/-- The second parent, when the first is a citizen of the Federation. -/
inductive SecondParent where
  | citizenOfFederation
  | citizenOfRs
  /-- No entity citizenship, approved temporary residence in RS ("ima odobren privremeni boravak"). -/
  | foreignerWithResidenceInRs
  | otherForeigner
  deriving Repr, DecidableEq

/-- A child at birth, one of whose parents is then a citizen of the Federation. -/
structure Situation where
  /-- Born after the BiH Constitution entered into force (state čl. 6; RS čl. 41). -/
  bornUnderConstitution : Bool
  birthPlace : BirthPlace
  second : SecondParent
  /-- The parent from the Federation has residence ("prebivalište") in RS. -/
  firstResidesInRs : Bool
  /-- The second parent has residence ("prebivalište") in RS. -/
  secondResidesInRs : Bool
  /-- Both parents agree that the child acquires the citizenship of RS. -/
  parentsAgree : Bool
  /-- Born abroad with one parent a citizen of BiH: otherwise stateless, or registered in time (state čl. 6 tač. c, d). -/
  statelessOrRegistered : Bool
  /-- State čl. 29: the child itself moved to the other entity and wishes to change. -/
  movedAndWishesChange : Bool
  deriving Repr, DecidableEq

/-- The entity citizenship the child acquires by birth and that is entered in the register of births (state čl. 39
st. 2; RS čl. 36 st. 2). It is one: a citizen of BiH has the citizenship "jednog od entiteta" (state čl. 25), and taking
that of the other entity is a change that ends the first (state čl. 2 st. 2, čl. 29; RS čl. 29 st. 3). -/
structure Registration where
  entity : Entity
  deriving Repr, DecidableEq

def rsSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14"
    article := "čl. 9 st. 1, 2; čl. 8 st. 2, 3" }

def stateSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := "čl. 28 st. 1" }

/-- Čl. 9 st. 1: "Dijete rođeno na teritoriji Republike Srpske, čiji roditelji u vrijeme rođenja djeteta imaju
državljanstvo Federacije Bosne i Hercegovine". No residence is asked for. -/
def Art9p1 (s : Situation) : Prop := s.birthPlace = .inRs ∧ s.second = .citizenOfFederation

/-- Čl. 9 st. 2: born in RS, "čiji jedan roditelj … ima državljanstvo Federacije Bosne i Hercegovine i prebivalište na
teritoriji Republike Srpske, a drugi roditelj nema državljanstvo Republike Srpske, odnosno Federacije …, a ima odobren
privremeni boravak na teritoriji Republike Srpske". -/
def Art9p2 (s : Situation) : Prop :=
  s.birthPlace = .inRs ∧ s.firstResidesInRs = true ∧ s.second = .foreignerWithResidenceInRs

/-- Čl. 8 st. 2: "Dijete rođeno u inostranstvu, čiji roditelji … imaju državljanstvo Federacije Bosne i Hercegovine i
prebivalište na teritoriji Republike Srpske". -/
def Art8p2 (s : Situation) : Prop :=
  s.birthPlace = .abroad ∧ s.second = .citizenOfFederation ∧ s.firstResidesInRs = true ∧ s.secondResidesInRs = true

/-- Čl. 8 st. 3: as čl. 9 st. 2, for a child born abroad. -/
def Art8p3 (s : Situation) : Prop :=
  s.birthPlace = .abroad ∧ s.firstResidesInRs = true ∧ s.second = .foreignerWithResidenceInRs

/-- RS čl. 9 st. 1 and 2, čl. 8 st. 2 and 3: the child "stiče državljanstvo Republike Srpske ukoliko su roditelji
djeteta s tim saglasni". Čl. 41 applies them from the entry into force of the BiH Constitution. -/
def byAgreement : Norm Situation Registration :=
  { source := rsSource
    enacted := 20140719
    scope := fun s => s.bornUnderConstitution = true ∧ s.parentsAgree = true ∧
      (Art9p1 s ∨ Art9p2 s ∨ Art8p2 s ∨ Art8p3 s)
    deontic := .duty fun _ c => c.entity = .republikaSrpska }

/-- State čl. 6: the child is a citizen of BiH by descent if both parents were citizens (tač. a), if one was and it was
born in BiH (tač. b), or if one was, it was born abroad and would be stateless or is registered in time (tač. c, d). -/
def ByDescent (s : Situation) : Prop :=
  s.second = .citizenOfFederation ∨ s.second = .citizenOfRs ∨ s.birthPlace ≠ .abroad ∨ s.statelessOrRegistered = true

/-- State čl. 29: "Nakon promjene mjesta prebivališta sa teritorije jednog entiteta na teritoriju drugog entiteta,
državljanstvo entiteta se također mijenja ako to lice želi." It concerns a later change, not acquisition at birth. -/
def laterChange : Exception Situation :=
  { source := { stateSource with article := "čl. 29" }
    holds := fun s => s.movedAndWishesChange = true }

/-- State čl. 28 st. 1: "Dijete koje državljanstvo BiH stiče porijeklom …, stiče državljanstvo entiteta roditelja ili
usvojitelja koji posjeduje državljanstvo BiH." Where the parents have different entities, st. 2 governs, and only there
may they agree. Entity laws must accord with this law (čl. 1 st. 2). The BiH Constitution čl. I tač. 7 leaves entity
citizenship to the entities; it holds no clause by which čl. 28 gives way to an entity law. -/
def parentsEntity : Norm Situation Registration :=
  { source := stateSource
    scope := fun s => s.bornUnderConstitution = true ∧ ByDescent s ∧ s.second ≠ .citizenOfRs
    exceptions := [laterChange]
    deontic := .duty fun _ c => c.entity = .federation }

theorem parentsEntity_applies {s : Situation} (h : parentsEntity.scope s) (hm : s.movedAndWishesChange = false) :
    parentsEntity.applies s := by
  refine ⟨h, ?_⟩
  intro e he hh
  have : e = laterChange := by simpa [parentsEntity] using he
  subst this
  have hh' : s.movedAndWishesChange = true := hh
  rw [hm] at hh'
  cases hh'

theorem genuineAt (s : Situation) (hr : byAgreement.scope s) (hb : parentsEntity.scope s)
    (hm : s.movedAndWishesChange = false) : GenuineConflictAt byAgreement parentsEntity s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hr, parentsEntity_applies hb hm, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  have h1 : c.entity = .republikaSrpska := h.1
  have h2 : c.entity = .federation := h.2
  rw [h1] at h2
  cases h2

/-- Born in Republika Srpska to two citizens of the Federation who live in the Federation and agree on RS. -/
def witness : Situation :=
  { bornUnderConstitution := true, birthPlace := .inRs, second := .citizenOfFederation, firstResidesInRs := false
    secondResidesInRs := false, parentsAgree := true, statelessOrRegistered := false, movedAndWishesChange := false }

/-- **BIH-3124.** The witness is a child born in Republika Srpska to two citizens of the Federation who agree that it be
a citizen of Republika Srpska. RS čl. 9 st. 1 gives it that citizenship at birth; state čl. 28 st. 1 gives it the
Federation's, the entity of both parents. It has one entity citizenship. Two legal orders; neither norm gives way. -/
theorem conflict : GenuineConflict byAgreement parentsEntity :=
  ⟨witness, genuineAt witness ⟨rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩ ⟨rfl, Or.inl rfl, by decide⟩ rfl⟩

/-- Čl. 9 st. 2: born in RS, one parent from the Federation living in RS, the other a foreigner with residence there. -/
theorem conflict_9_2 : GenuineConflictAt byAgreement parentsEntity
    { witness with second := .foreignerWithResidenceInRs, firstResidesInRs := true } :=
  genuineAt _ ⟨rfl, rfl, Or.inr (Or.inl ⟨rfl, rfl, rfl⟩)⟩
    ⟨rfl, Or.inr (Or.inr (Or.inl (by decide))), by decide⟩ rfl

/-- Čl. 8 st. 2: born abroad, both parents from the Federation and living in RS. -/
theorem conflict_8_2 : GenuineConflictAt byAgreement parentsEntity
    { witness with birthPlace := .abroad, firstResidesInRs := true, secondResidesInRs := true } :=
  genuineAt _ ⟨rfl, rfl, Or.inr (Or.inr (Or.inl ⟨rfl, rfl, rfl, rfl⟩))⟩ ⟨rfl, Or.inl rfl, by decide⟩ rfl

/-- Čl. 8 st. 3: born abroad, one parent from the Federation, the child registered in time. -/
theorem conflict_8_3 : GenuineConflictAt byAgreement parentsEntity
    { witness with birthPlace := .abroad, firstResidesInRs := true, second := .foreignerWithResidenceInRs
                   statelessOrRegistered := true } :=
  genuineAt _ ⟨rfl, rfl, Or.inr (Or.inr (Or.inr ⟨rfl, rfl, rfl⟩))⟩
    ⟨rfl, Or.inr (Or.inr (Or.inr rfl)), by decide⟩ rfl

/-- Control: if the parents do not agree, nothing collides. -/
theorem no_conflict_without_agreement (s : Situation) (h : s.parentsAgree = false) :
    ¬ GenuineConflictAt byAgreement parentsEntity s := by
  intro hg
  have h' : s.parentsAgree = true := hg.1.1.1.2.1
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih3124CrossCheck
