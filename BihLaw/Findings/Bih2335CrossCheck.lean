import BihLaw.Defeasible

/-!
# BIH-2335, cross-check (MH-2158)

Second formalization, written from the claim and the articles in `corpus/` only.

A foreign child fully adopted by a citizen of the Federation and a citizen of Republika Srpska. The state law gives it the
citizenship of the entity where it was born; if born abroad and the adopters do not agree, that of the entity where it
lives (čl. 28 st. 2). The law of the Federation gives it the citizenship of the Federation when the adopters agree, wherever
it was born (čl. 7 st. 2), and without agreement also when the adopter from the Federation asks (čl. 7 st. 3).

`conflict` is čl. 7 st. 2 against the entity of birth; `conflict_request` čl. 7 st. 3 against the entity of birth;
`conflict_residence` čl. 7 st. 3 against the entity of residence. `no_conflict_if_both_allowed`: the collision rests on
one entity citizenship at a time (state čl. 25).
-/

namespace BihLaw.Findings.Bih2335CrossCheck

inductive Entity where
  | federation
  | rs
  deriving DecidableEq

inductive Place where
  | entity (e : Entity)
  | brcko
  | abroad
  deriving DecidableEq

/-- Citizenship of the child before the adoption. -/
inductive Prior where
  | foreign
  | stateless
  | bih
  deriving DecidableEq

/-- A child adopted jointly by two adopters who are citizens of BiH. -/
structure Situation where
  /-- 'mlađe od 18 godina'. -/
  under18 : Bool
  prior : Prior
  /-- 'potpunim usvojenjem'. -/
  fullAdoption : Bool
  /-- 'nakon stupanja na snagu Ustava Bosne i Hercegovine'. -/
  adoptedAfterConstitution : Bool
  firstAdopter : Entity
  secondAdopter : Entity
  birthplace : Place
  /-- Prebivalište of the child in BiH, `none` if it has none. -/
  residence : Option Place
  /-- The entity whose citizenship the adopters agreed on, if they did. -/
  agreed : Option Entity
  /-- The entity of the adopter who asked for the citizenship or for the entry of the child, if one did. -/
  requestedBy : Option Entity

/-- Which entity citizenships the child is entered with. -/
structure Conduct where
  has : Entity → Bool

/-- The child acquires the citizenship of BiH by this adoption. State čl. 8: 'Dijete mlađe od 18 godina koje je u potpunosti
usvojio državljanin Bosne i Hercegovine nakon stupanja na snagu Ustava stiče državljanstvo BiH.' A child that is a citizen
already acquires nothing by it. FBiH čl. 7 st. 1 has the same conditions: 'Dijete mlađe od 18 godina koje ima strano državljanstvo
ili je bez državljanstva, a koje je državljanin Federacije usvojio potpunim usvojenjem, nakon stupanja na snagu Ustava'. -/
def acquiresByAdoption (s : Situation) : Prop :=
  s.under18 = true ∧ s.prior ≠ .bih ∧ s.fullAdoption = true ∧ s.adoptedAfterConstitution = true

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih
    rank := .law
    act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 34/16"
    article := article }

/-- FBiH čl. 7 st. 2: 'Ako je jedan od usvojilaca državljanin Republike Srpske a drugi je državljanin Federacije, dijete stiče
državljanstvo Federacije ako se o tome saglase oba usvojioca.' The child ('dijete') is that of st. 1, so its conditions are
encoded. Nothing is said of the place of birth. Čl. 1 ('u skladu sa') is no clause giving way to the state law. -/
def byAgreement : Norm Situation Conduct :=
  { source := fbihSource "čl. 7 st. 2"
    enacted := 20160505
    scope := fun s =>
      acquiresByAdoption s ∧ s.firstAdopter ≠ s.secondAdopter ∧ s.agreed = some .federation
    deontic := .duty fun _ c => c.has .federation = true }

/-- FBiH čl. 7 st. 3: 'Ako oba usvojioca nisu saglasni s tim da dijete stekne državljanstvo Federacije, u tom slučaju dijete stiče
državljanstvo Federacije ako je rođeno na teritoriji Federacije ili ako ima prebivalište na teritoriji Federacije ili ukoliko dijete
nema prebivalište na teritoriji Federacije, stiče državljanstvo Federacije ako je usvojilac koji je državljanin Federacije podnio
zahtjev za sticanje državljanstva Federacije.' The last case asks only that the child has no residence in the Federation:
one in Republika Srpska is not excluded. -/
def withoutAgreement : Norm Situation Conduct :=
  { source := fbihSource "čl. 7 st. 3"
    enacted := 20160505
    scope := fun s =>
      acquiresByAdoption s ∧ s.firstAdopter ≠ s.secondAdopter ∧ s.agreed ≠ some .federation ∧
        (s.birthplace = .entity .federation ∨ s.residence = some (.entity .federation) ∨
          (s.residence ≠ some (.entity .federation) ∧ s.requestedBy = some .federation))
    deontic := .duty fun _ c => c.has .federation = true }

def stateSource (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := article }

/-- State čl. 25: 'Za lica koja imaju državljanstvo BiH u skladu sa čl. 6., 7. i 8. smatra se da već imaju državljanstvo jednog od
entiteta', read as one and not both (so also čl. 28 st. 2, which picks one, and čl. 29, which replaces one by the other). -/
def OneOnly (c : Conduct) : Prop := ¬ (c.has .federation = true ∧ c.has .rs = true)

/-- State čl. 28 st. 2 tač. a): 'Ako roditelji ili usvojitelji imaju državljanstva različitih entiteta, dijete će: a) steći
državljanstvo entiteta u kojem je rođeno'. Agreement plays a part only for a child born abroad (tač. b). -/
def entityOfBirth (oneEntity : Prop) : Norm Situation Conduct :=
  { source := stateSource "čl. 28 st. 2 tač. a, čl. 25"
    scope := fun s =>
      acquiresByAdoption s ∧ s.firstAdopter ≠ s.secondAdopter ∧ ∃ e, s.birthplace = .entity e
    deontic := .duty fun s c =>
      (∀ e, s.birthplace = .entity e → c.has e = true) ∧ (oneEntity → OneOnly c) }

/-- State čl. 28 st. 2 tač. b) 2), second dash: 'ako je rođeno u inostranstvu … ako dogovor nije postignut, dijete će steći: … u
slučaju sticanja potpunim usvajanjem, državljanstvo entiteta u kojem ima prebivalište u Bosni i Hercegovini'. The further case,
no residence and the entity of the parent who asked for the entry, is left out: there the two laws agree when the adopter
from the Federation asked. -/
def entityOfResidence (oneEntity : Prop) : Norm Situation Conduct :=
  { source := stateSource "čl. 28 st. 2 tač. b, čl. 25"
    scope := fun s =>
      acquiresByAdoption s ∧ s.firstAdopter ≠ s.secondAdopter ∧ s.birthplace = .abroad ∧ s.agreed = none ∧
        ∃ e, s.residence = some (.entity e)
    deontic := .duty fun s c =>
      (∀ e, s.residence = some (.entity e) → c.has e = true) ∧ (oneEntity → OneOnly c) }

/-- A foreign child born in Republika Srpska; the adopters agree on the citizenship of the Federation. -/
def witness : Situation :=
  { under18 := true
    prior := .foreign
    fullAdoption := true
    adoptedAfterConstitution := true
    firstAdopter := .federation
    secondAdopter := .rs
    birthplace := .entity .rs
    residence := some (.entity .rs)
    agreed := some .federation
    requestedBy := none }

/-- The same child, no agreement; the adopter from the Federation asks. -/
def witnessRequest : Situation := { witness with agreed := none, requestedBy := some .federation }

/-- The same without agreement, the child born abroad and living in Republika Srpska. -/
def witnessResidence : Situation := { witnessRequest with birthplace := .abroad }

/-- A foreign child born in Republika Srpska, fully adopted by a citizen of the Federation and one of Republika Srpska who
agree on the citizenship of the Federation: čl. 7 st. 2 gives it that citizenship. For a child born in BiH the state law asks
only where: it is a citizen of Republika Srpska, and of one entity only. Two legal orders, neither yields. -/
theorem conflict : GenuineConflict byAgreement (entityOfBirth True) := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, ?_⟩
  · simp [byAgreement, acquiresByAdoption, witness]
  · intro e he; cases he
  · simp [entityOfBirth, acquiresByAdoption, witness]
  · intro e he; cases he
  · intro c h
    exact h.2.2 trivial ⟨h.1, h.2.1 .rs rfl⟩
  · exact unsettled_of_order_ne (by simp [byAgreement, entityOfBirth, fbihSource, stateSource]) (fun h => h) (fun h => h)

/-- The same child without an agreement, on the request of the adopter from the Federation (čl. 7 st. 3). -/
theorem conflict_request : GenuineConflict withoutAgreement (entityOfBirth True) := by
  refine ⟨witnessRequest, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, ?_⟩
  · simp [withoutAgreement, acquiresByAdoption, witness, witnessRequest]
  · intro e he; cases he
  · simp [entityOfBirth, acquiresByAdoption, witness, witnessRequest]
  · intro e he; cases he
  · intro c h
    exact h.2.2 trivial ⟨h.1, h.2.1 .rs rfl⟩
  · exact unsettled_of_order_ne (by simp [withoutAgreement, entityOfBirth, fbihSource, stateSource]) (fun h => h) (fun h => h)

/-- A foreign child born abroad and living in Republika Srpska, no agreement, on the request of the adopter from the
Federation: čl. 7 st. 3 against the entity of residence. -/
theorem conflict_residence : GenuineConflict withoutAgreement (entityOfResidence True) := by
  refine ⟨witnessResidence, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, ?_⟩
  · simp [withoutAgreement, acquiresByAdoption, witness, witnessRequest, witnessResidence]
  · intro e he; cases he
  · simp [entityOfResidence, acquiresByAdoption, witness, witnessRequest, witnessResidence]
  · intro e he; cases he
  · intro c h
    exact h.2.2 trivial ⟨h.1, h.2.1 .rs rfl⟩
  · exact unsettled_of_order_ne (by simp [withoutAgreement, entityOfResidence, fbihSource, stateSource]) (fun h => h) (fun h => h)

/-- Control: if a child could hold the citizenship of both entities, entering both would honour both laws. -/
theorem no_conflict_if_both_allowed : ¬ GenuineConflict byAgreement (entityOfBirth False) := by
  rintro ⟨s, hg⟩
  exact hg.1.2.2 ⟨fun _ => true⟩ ⟨rfl, fun _ _ => rfl, fun h => h.elim⟩

end BihLaw.Findings.Bih2335CrossCheck
