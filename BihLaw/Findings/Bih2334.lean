import BihLaw.Defeasible

/-!
# BIH-2334: a child born abroad of one FBiH and one RS parent who disagree: the parent who applied to an authority in the Federation decides (FBiH Zakon o državljanstvu čl. 5 st. 1 tač. e) vs the parent who had the child entered at the mission (Zakon o državljanstvu BiH čl. 28 st. 2 tač. b)

Formalized in MH-1759. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "CL": Zakon o
državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16).

* SL čl. 28 st. 2: 'Ako roditelji ili usvojitelji imaju državljanstva različitih entiteta, dijete će: … b) ako je rođeno u inostranstvu, dijete će: 1) steći
  državljanstvo entiteta kako je to dogovoreno među roditeljima, ili 2) ako dogovor nije postignut, dijete će steći: - u slučaju sticanja porijeklom,
  državljanstvo entiteta roditelja koji je u diplomatsko-konzularnom predstavništvu Bosne i Hercegovine upisao dijete u matičnu knjigu rođenih'.
* CL čl. 5 st. 1 tač. e: 'ako je dijete rođeno u inozemstvu, a u vrijeme rođenja djeteta jedan od roditelja je bio državljanin Federacije, a drugi roditelj
  državljanin Republike Srpske, pod uvjetom: - da su roditelji saglasni s tim da dijete ima državljanstvo Federacije ili - ako nisu saglasni, da je
  roditelj koji je podnio prijavu za upis djeteta u matičnu knjigu rođenih nadležnom organu u Federaciji u to vrijeme imao državljanstvo Federacije'.
* CL čl. 30 st. 3: those living abroad apply 'putem diplomatsko-konzularnog predstavništva … ili neposredno nadležnoj matičnoj službi općine i grada'.

**The case needs two applications**: one parent has the child entered at the mission, the other applies directly to a registry in the Federation. With only one of
them no situation falls under both rules (`no_collision_without_both`): after an entry at the mission alone the FBiH rule, as worded, does not speak, and after a direct
application alone the state rule does not. Nothing read forbids the second application: CL čl. 30 st. 3 offers both ways, and the FBiH Zakon o matičnim
knjigama čl. 54 enters a birth abroad where the parents, or one of them, last lived in the Federation, with no word on an entry elsewhere. That the first entry ought to
prevent the second is a doubt about how often the case arises.

**One entity citizenship.** SL čl. 25: those who are citizens under čl. 6 to 8 'već imaju državljanstvo **jednog** od entiteta'; čl. 29: after a move 'državljanstvo
entiteta se također **mijenja**'; čl. 28 names one entity for each case. No article says outright that a person cannot have both. If both could be held, the
two laws would add up: `no_collision_if_both_can_be_held`.

**Priority.** Different legal orders, and no clause by which a rule of CL gives way (see BIH-2330).
-/

namespace BihLaw.Findings.Bih2334

/-- The two parents, named by their entity citizenship on the day of birth and of the applications. Both are citizens of BiH, so the child is one by descent (SL čl. 6 tač. a). -/
inductive Parent where
  | ofFederation
  | ofRepublikaSrpska
  deriving DecidableEq, Repr

/-- A child of these two parents. -/
structure Child where
  bornAbroad : Bool
  /-- The entity citizenship on which the parents have agreed, named by the parent who has it; `none`: no agreement. -/
  agreement : Option Parent
  /-- The parent who had the child entered in the birth register at the mission of BiH. -/
  enteredAtMission : Option Parent
  /-- The parent who applied directly to an authority in the Federation for the entry. -/
  appliedInFederation : Option Parent
  deriving Repr

/-- Which entity citizenships the child has, as the authorities treat and enter it. Kept apart, so that the premise that a person has only one is visible. -/
structure Holding where
  federation : Bool
  republikaSrpska : Bool
  deriving DecidableEq, Repr

/-- State law on citizenship ("SL"). -/
def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

/-- FBiH law on citizenship ("CL"). -/
def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article := article }

/-- Only the citizenship of the given parent's entity. -/
def onlyThatOf : Parent → Holding
  | .ofFederation => ⟨true, false⟩
  | .ofRepublikaSrpska => ⟨false, true⟩

/-- At least the citizenship of the given parent's entity. -/
def atLeastThatOf : Parent → Holding → Prop
  | .ofFederation, c => c.federation = true
  | .ofRepublikaSrpska, c => c.republikaSrpska = true

/-- SL čl. 28 st. 2 tač. b, 2), first indent (quoted above), with `content` what it requires. Conditions: parents of different entities (the type); born abroad; no
agreement; one parent had the child entered at the mission. -/
def stateRule (content : Parent → Holding → Prop) : Norm Child Holding :=
  { source := stateSource "čl. 28 st. 2 tač. b"
    scope := fun s => s.bornAbroad = true ∧ s.agreement = none ∧ s.enteredAtMission.isSome = true
    deontic := .duty fun s c => ∀ p, s.enteredAtMission = some p → content p c }

/-- The reading taken: that parent's entity, and one only (čl. 25). -/
def stateNorm : Norm Child Holding := stateRule fun p c => c = onlyThatOf p

/-- CL čl. 5 st. 1 tač. e, second indent (quoted above). Conditions: parents of different entities (the type); born abroad; no agreement; the parent who applied to the
authority in the Federation is the citizen of the Federation. Compliant: the child has the citizenship of the Federation. -/
def fbihNorm : Norm Child Holding :=
  { source := fbihSource "čl. 5 st. 1 tač. e"
    scope := fun s => s.bornAbroad = true ∧ s.agreement = none ∧ s.appliedInFederation = some .ofFederation
    deontic := .duty fun _ c => c.federation = true }

def witness : Child :=
  { bornAbroad := true, agreement := none, enteredAtMission := some .ofRepublikaSrpska, appliedInFederation := some .ofFederation }

/-- The witness in words: a child is born in Stuttgart; its parents, the father a citizen of the Federation and the mother of Republika Srpska, do not agree. The mother has it
entered at the consulate; the father applies directly to the registry in Tuzla. By the state law the child is a citizen of Republika Srpska, by the
FBiH law of the Federation. -/
theorem conflict : GenuineConflict stateNorm fbihNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, by
      intro c ⟨h1, h2⟩
      have h := h1 .ofRepublikaSrpska rfl
      subst h
      exact Bool.noConfusion h2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control: with only one of the two applications nothing collides. -/
theorem no_collision_without_both (s : Child) (h : s.enteredAtMission = none ∨ s.appliedInFederation = none) :
    ¬ Collide stateNorm fbihNorm s := by
  intro ⟨ha, hb, _⟩
  cases h with
  | inl h => have := ha.1.2.2; rw [h] at this; exact Bool.noConfusion this
  | inr h => have := hb.1.2.2; rw [h] at this; exact Option.noConfusion this

/-- Control: nor where the same parent, the citizen of the Federation, did both. -/
theorem no_collision_if_same_parent (s : Child) (h : s.enteredAtMission = some .ofFederation) : ¬ Collide stateNorm fbihNorm s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨true, false⟩ ⟨fun p hp => ?_, rfl⟩
  cases Option.some.inj (h.symm.trans hp)
  rfl

/-- Control, the reading not taken: if a person could have both entity citizenships, nothing would collide. -/
theorem no_collision_if_both_can_be_held (s : Child) : ¬ Collide (stateRule atLeastThatOf) fbihNorm s :=
  fun h => h.2.2 ⟨true, true⟩ ⟨fun p _ => by cases p <;> rfl, rfl⟩

end BihLaw.Findings.Bih2334
