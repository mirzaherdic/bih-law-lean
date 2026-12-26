import BihLaw.Defeasible

/-!
# BIH-2332, cross-check (MH-2158)

Second formalization, written from the claim and the articles in `corpus/` only.

A child whose parents with the citizenship of Bosnia and Herzegovina are all citizens of Republika Srpska. The state law
gives it the citizenship of the parents' entity (čl. 28 st. 1), and one entity's only (čl. 25). The law of the Federation
gives it the citizenship of the Federation when the parents agree (čl. 6 st. 2, čl. 26 st. 1) or the parent asks (čl. 6
st. 3). `conflict` is čl. 6 st. 2; `conflict_request` and `conflict_abroad` are the other two.

The collision rests on čl. 25 of the state law, read as 'one entity at a time': `no_conflict_if_both_allowed` shows that
nothing collides if a child could hold both citizenships.
-/

namespace BihLaw.Findings.Bih2332CrossCheck

inductive Entity where
  | federation
  | rs
  deriving DecidableEq

/-- Citizenship of a parent when the child is born. -/
inductive ParentCitizenship where
  | bih (e : Entity)
  /-- 'nema državljanstvo Bosne i Hercegovine'. -/
  | notBih
  deriving DecidableEq

/-- A place of birth or of residence. -/
inductive Place where
  | federation
  | rs
  | brcko
  | abroad
  deriving DecidableEq

/-- A child by birth of two known parents. Adoption (state čl. 28 st. 1, second case) is outside the type. -/
structure Situation where
  /-- 'nakon stupanja na snagu Ustava Bosne i Hercegovine'. -/
  bornAfterConstitution : Bool
  birthplace : Place
  first : ParentCitizenship
  second : ParentCitizenship
  /-- Prebivalište of each parent when the child is born. -/
  firstResidence : Place
  secondResidence : Place
  /-- The parents agree that the child has the citizenship of the Federation. -/
  parentsAgree : Bool
  /-- The parent who is a citizen of Republika Srpska asks for the citizenship of the Federation. -/
  rsParentAsks : Bool
  /-- 'ako bi ono inače bilo bez državljanstva' (state čl. 6 tač. c). -/
  otherwiseStateless : Bool
  /-- Application to the competent authority before the age of 23 (state čl. 6 tač. d). -/
  reportedBefore23 : Bool

/-- What the registrar enters for the child: which entity citizenships it has. -/
structure Conduct where
  has : Entity → Bool

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih
    rank := .law
    act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 34/16"
    article := article }

/-- State čl. 6, children by descent: a) both parents citizens of BiH, wherever born; b) one, and born in BiH; c) one, born
abroad, otherwise stateless; d) one, born abroad, reported before the age of 23. -/
def bihByDescent (s : Situation) : Prop :=
  s.bornAfterConstitution = true ∧
    ((s.first ≠ .notBih ∧ s.second ≠ .notBih) ∨
      ((s.first ≠ .notBih ∨ s.second ≠ .notBih) ∧
        (s.birthplace ≠ .abroad ∨ s.otherwiseStateless = true ∨ s.reportedBefore23 = true)))

/-- 'Ako roditelji … imaju državljanstva različitih entiteta' (state čl. 28 st. 2): the case st. 1 leaves to st. 2. -/
def differentEntities (s : Situation) : Prop :=
  ∃ e f, s.first = .bih e ∧ s.second = .bih f ∧ e ≠ f

/-- FBiH čl. 6 st. 2: 'Državljanstvo Federacije stiče dijete rođeno na teritoriji Federacije nakon stupanja na snagu Ustava
Bosne i Hercegovine čiji roditelji u vrijeme rođenja djeteta imaju državljanstvo Bosne i Hercegovine i Republike Srpske i
prebivalište na teritoriji Federacije ili na teritoriji Republike Srpske, ukoliko su saglasni da dijete ima državljanstvo
Federacije.' By čl. 29 st. 1 it is acquired on the day of birth, so it is no later change of citizenship (čl. 27).
Čl. 1 says the law regulates citizenship 'u skladu sa' the state law; that is no clause giving way to it, so `yields` is left
at its default. -/
def byAgreement : Norm Situation Conduct :=
  { source := fbihSource "čl. 6 st. 2"
    enacted := 20160505
    scope := fun s =>
      s.birthplace = .federation ∧ s.bornAfterConstitution = true ∧
        s.first = .bih .rs ∧ s.second = .bih .rs ∧
        (s.firstResidence = .federation ∨ s.firstResidence = .rs) ∧
        (s.secondResidence = .federation ∨ s.secondResidence = .rs) ∧
        s.parentsAgree = true
    deontic := .duty fun _ c => c.has .federation = true }

/-- FBiH čl. 6 st. 3: 'Dijete rođeno na teritoriji Federacije čiji jedan roditelj u vrijeme rođenja djeteta ima državljanstvo
Republike Srpske, a drugi roditelj nema državljanstvo Bosne i Hercegovine, stiče državljanstvo Federacije na zahtjev roditelja
koji ima državljanstvo Republike Srpske i prebivalište u Federaciji.' -/
def byRequest : Norm Situation Conduct :=
  { source := fbihSource "čl. 6 st. 3"
    enacted := 20160505
    scope := fun s =>
      s.birthplace = .federation ∧ s.rsParentAsks = true ∧
        ((s.first = .bih .rs ∧ s.second = .notBih ∧ s.firstResidence = .federation) ∨
          (s.second = .bih .rs ∧ s.first = .notBih ∧ s.secondResidence = .federation))
    deontic := .duty fun _ c => c.has .federation = true }

/-- FBiH čl. 26 st. 1: 'Dijete rođeno u inozemstvu, čiji roditelji u trenutku rođenja djeteta imaju državljanstvo Republike
Srpske i prebivalište na teritoriji Federacije, stiče državljanstvo Federacije ukoliko su roditelji djeteta sa tim saglasni.'
It stands in the chapter on change and choice of entity citizenship, and čl. 29 gives no day of acquisition for it. State
čl. 29 lets the entity citizenship change only 'nakon promjene mjesta prebivališta', which čl. 26 does not ask for. -/
def abroadByAgreement : Norm Situation Conduct :=
  { source := fbihSource "čl. 26 st. 1"
    enacted := 20160505
    scope := fun s =>
      s.birthplace = .abroad ∧ s.first = .bih .rs ∧ s.second = .bih .rs ∧
        s.firstResidence = .federation ∧ s.secondResidence = .federation ∧
        s.parentsAgree = true
    deontic := .duty fun _ c => c.has .federation = true }

/-- State čl. 28 st. 1: 'Dijete koje državljanstvo BiH stiče porijeklom ili potpunim usvojenjem, u skladu sa članom 8., stiče
državljanstvo entiteta roditelja ili usvojitelja koji posjeduje državljanstvo BiH.' St. 2 takes the parents of different
entities out. With `oneEntity`, čl. 25: 'Za lica koja imaju državljanstvo BiH u skladu sa čl. 6., 7. i 8. smatra se da već imaju
državljanstvo jednog od entiteta', read as one and not both; so also čl. 28 st. 2, which picks one entity, and čl. 29, by which the
citizenship of one entity is replaced by the other's. Čl. 1 st. 2 binds the entities: their laws on citizenship 'moraju
biti u skladu sa Ustavom Bosne i Hercegovine i ovim zakonom'. -/
def parentsEntity (oneEntity : Prop) : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state
        rank := .law
        act := "Zakon o državljanstvu Bosne i Hercegovine"
        gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
        article := "čl. 28 st. 1, čl. 25" }
    scope := fun s => bihByDescent s ∧ ¬ differentEntities s
    deontic := .duty fun s c =>
      (∀ e, s.first = .bih e ∨ s.second = .bih e → c.has e = true) ∧
        (oneEntity → ¬ (c.has .federation = true ∧ c.has .rs = true)) }

/-- Born in the Federation, both parents citizens of Republika Srpska living in the Federation, who agree. -/
def witness : Situation :=
  { bornAfterConstitution := true
    birthplace := .federation
    first := .bih .rs
    second := .bih .rs
    firstResidence := .federation
    secondResidence := .federation
    parentsAgree := true
    rsParentAsks := false
    otherwiseStateless := false
    reportedBefore23 := false }

/-- The same with one parent who is no citizen of BiH, on the other's request. -/
def witnessRequest : Situation :=
  { witness with second := .notBih, parentsAgree := false, rsParentAsks := true }

/-- The same as `witness`, born abroad. -/
def witnessAbroad : Situation := { witness with birthplace := .abroad }

/-- A child born in the Federation of two citizens of Republika Srpska who live there and agree on the citizenship of the
Federation. Čl. 6 st. 2 gives it that citizenship from birth. Both parents are citizens of BiH, so the child is one by descent
(state čl. 6 tač. a), and čl. 28 st. 1 gives it the citizenship of Republika Srpska, and one entity's only. The parents' wish
has no place in st. 1. Two legal orders, neither yields: nothing settles the pair. -/
theorem conflict : GenuineConflict byAgreement (parentsEntity True) := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨⟨?_, ?_⟩, ?_⟩, ?_⟩, ?_⟩
  · simp [byAgreement, witness]
  · intro e he; cases he
  · simp [bihByDescent, witness]
  · rintro ⟨e, f, he, hf, hne⟩
    simp [witness] at he hf
    exact hne (he.symm.trans hf)
  · intro e he; cases he
  · intro c h
    exact h.2.2 trivial ⟨h.1, h.2.1 .rs (Or.inl rfl)⟩
  · exact unsettled_of_order_ne (by simp [byAgreement, parentsEntity, fbihSource]) (fun h => h) (fun h => h)

/-- Čl. 6 st. 3: one parent a citizen of Republika Srpska living in the Federation, the other no citizen of BiH. The child, born
in BiH, is a citizen by descent (state čl. 6 tač. b), of the entity of the one parent who is a citizen of BiH. -/
theorem conflict_request : GenuineConflict byRequest (parentsEntity True) := by
  refine ⟨witnessRequest, ⟨⟨?_, ?_⟩, ⟨⟨?_, ?_⟩, ?_⟩, ?_⟩, ?_⟩
  · simp [byRequest, witness, witnessRequest]
  · intro e he; cases he
  · simp [bihByDescent, witness, witnessRequest]
  · rintro ⟨e, f, _, hf, _⟩
    simp [witnessRequest] at hf
  · intro e he; cases he
  · intro c h
    exact h.2.2 trivial ⟨h.1, h.2.1 .rs (Or.inl rfl)⟩
  · exact unsettled_of_order_ne (by simp [byRequest, parentsEntity, fbihSource]) (fun h => h) (fun h => h)

/-- Čl. 26 st. 1: the child of `witness`, born abroad. -/
theorem conflict_abroad : GenuineConflict abroadByAgreement (parentsEntity True) := by
  refine ⟨witnessAbroad, ⟨⟨?_, ?_⟩, ⟨⟨?_, ?_⟩, ?_⟩, ?_⟩, ?_⟩
  · simp [abroadByAgreement, witness, witnessAbroad]
  · intro e he; cases he
  · simp [bihByDescent, witness, witnessAbroad]
  · rintro ⟨e, f, he, hf, hne⟩
    simp [witness, witnessAbroad] at he hf
    exact hne (he.symm.trans hf)
  · intro e he; cases he
  · intro c h
    exact h.2.2 trivial ⟨h.1, h.2.1 .rs (Or.inl rfl)⟩
  · exact unsettled_of_order_ne (by simp [abroadByAgreement, parentsEntity, fbihSource]) (fun h => h) (fun h => h)

/-- Control: if a child could hold the citizenship of both entities, entering both would honour both laws. -/
theorem no_conflict_if_both_allowed : ¬ GenuineConflict byAgreement (parentsEntity False) := by
  rintro ⟨s, hg⟩
  exact hg.1.2.2 ⟨fun _ => true⟩ ⟨rfl, fun _ _ => rfl, fun h => h.elim⟩

end BihLaw.Findings.Bih2332CrossCheck
