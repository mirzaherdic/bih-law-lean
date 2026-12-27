import BihLaw.Defeasible

/-!
# BIH-3807: a child born abroad to parents from Brčko with different entity citizenships who disagree: the parent who first entered the child or first applied (Brčko law čl. 6 st. 3) vs the parent who had it entered at the mission (Zakon o državljanstvu BiH čl. 28 st. 2 tač. b)

Formalized in MH-2481. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "BL": Zakon Brčko distrikta
Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva (Službeni glasnik Brčko distrikta BiH 32/09).

* SL čl. 28 st. 2: 'Ako roditelji ili usvojitelji imaju državljanstva različitih entiteta, dijete će: … b) ako je rođeno u inostranstvu, dijete će: … 2) ako dogovor nije postignut,
  dijete će steći: - u slučaju sticanja porijeklom, državljanstvo entiteta roditelja koji je u diplomatsko-konzularnom predstavništvu Bosne i Hercegovine upisao dijete u matičnu knjigu
  rođenih'.
* BL čl. 6 st. 3: 'Ako roditelji ili usvojitelji ne mogu da postignu dogovor, dijete stiče entitetsko državljanstvo roditelja ili usvojitelja koji je prvi upisao dijete ili je prvi
  podnio zahtjev za upis.'

**'Prvi upisao … ili prvi podnio zahtjev'.** BL does not say what holds where one parent applied first and the other had the child entered first. `conflict` takes a witness in which one parent did
both first, so it stands on every way to choose between the two (`conflict_of_first`), but the child is then entered twice. `conflict_application_pending` needs one entry only, and
stands only if the first application decides; if the first entry decides, nothing collides there (`no_collision_pending_if_first_entry_decides`).

**Adoption is left out.** For a full adoption SL goes by 'državljanstvo entiteta u kojem ima prebivalište u Bosni i Hercegovini' and, without such a place, by the parent who applied. A
child for whom BL is made resides in the Distrikt, not in an entity, and with one application the two then agree.

**One entity citizenship.** SL čl. 25: citizens under čl. 6 to 8 'već imaju državljanstvo **jednog** od entiteta'; čl. 29: after a move 'državljanstvo
entiteta se također **mijenja**'; BL čl. 4 st. 1 speaks of one too. No article says outright that a person cannot have both. If both could be held, the
two rules would add up: `no_collision_if_both_can_be_held`.

**Priority.** Different legal orders. BL čl. 1 st. 3 ('Ovaj zakon mora biti u skladu sa Zakonom o državljanstvu Bosne i Hercegovine i zakonima o
državljanstvu entiteta') says what the Brčko law must be, in the words SL čl. 1 st. 2 uses for the entity laws. It does not say that a rule of BL is not
applied where SL has another one, so no `yields` is set. If it were read so, SL would prevail: `settled_if_brcko_yields`.
-/

namespace BihLaw.Findings.Bih3807

open BihLaw

inductive Entity where
  | federation
  | republikaSrpska
  deriving DecidableEq, Repr

/-- A child, a citizen of BiH by descent (SL čl. 6 tač. a), of a parent who is a citizen of the Federation and one of Republika Srpska. A parent is named by that citizenship. -/
structure Child where
  residesInBrcko : Bool
  bornAbroad : Bool
  agreement : Option Entity
  /-- The parent who had the child entered in the birth register at the mission of BiH. -/
  enteredAtMission : Option Entity
  /-- The parent who was the first to have the child entered, in any register. -/
  firstEntered : Option Entity
  /-- The parent who was the first to apply for the entry, anywhere. -/
  firstApplied : Option Entity
  deriving Repr

/-- Which entity citizenships the child has, as the authorities treat and enter it. Kept apart, so that the premise that a person has only one is visible. -/
structure Holding where
  federation : Bool
  republikaSrpska : Bool
  deriving DecidableEq, Repr

/-- At least the citizenship of the given entity. -/
def atLeast : Entity → Holding → Prop
  | .federation, c => c.federation = true
  | .republikaSrpska, c => c.republikaSrpska = true

/-- Only the citizenship of the given entity. -/
def only : Entity → Holding
  | .federation => ⟨true, false⟩
  | .republikaSrpska => ⟨false, true⟩

theorem atLeast_only (e : Entity) : atLeast e (only e) := by cases e <;> rfl

/-- State law on citizenship ("SL"). -/
def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

/-- Brčko law on choice and change of entity citizenship ("BL"). -/
def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon Brčko distrikta Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva",
    gazette := "Službeni glasnik Brčko distrikta BiH 32/09", article := article }

/-- SL čl. 28 st. 2 tač. b, 2), first indent (quoted above), with `content` what it requires. Conditions: different entities and descent (the type); born abroad; no agreement; one parent had
the child entered at the mission. -/
def stateRule (content : Entity → Holding → Prop) : Norm Child Holding :=
  { source := stateSource "čl. 28 st. 2 tač. b"
    scope := fun s => s.bornAbroad = true ∧ s.agreement = none ∧ s.enteredAtMission.isSome = true
    deontic := .duty fun s c => ∀ e, s.enteredAtMission = some e → content e c }

/-- The reading taken: that parent's entity, and one only (čl. 25). -/
def stateNorm : Norm Child Holding := stateRule fun e c => c = only e

/-- BL čl. 6 st. 3 (quoted above), with `first` the parent who counts as the first. Conditions: different entities (the type); residence in the Distrikt (čl. 1 st. 1); no agreement; a parent
who was first. Compliant: the child has that parent's citizenship. -/
def brckoRule (first : Child → Option Entity) : Norm Child Holding :=
  { source := brckoSource "čl. 6 st. 3"
    scope := fun s => s.residesInBrcko = true ∧ s.agreement = none ∧ (first s).isSome = true
    deontic := .duty fun s c => ∀ e, first s = some e → atLeast e c }

/-- The first application decides; without one, the first entry. -/
def firstAct (s : Child) : Option Entity := s.firstApplied <|> s.firstEntered

def brckoNorm : Norm Child Holding := brckoRule firstAct

theorem genuine_at {first : Child → Option Entity} {s : Child} (hr : s.residesInBrcko = true) (hb : s.bornAbroad = true) (ha : s.agreement = none)
    (hm : s.enteredAtMission = some .federation) (hf : first s = some .republikaSrpska) : GenuineConflict stateNorm (brckoRule first) := by
  refine ⟨s, ⟨Norm.applies_of_no_exceptions rfl ⟨hb, ha, by rw [hm]; rfl⟩, Norm.applies_of_no_exceptions rfl ⟨hr, ha, by rw [hf]; rfl⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩
  intro c ⟨h1, h2⟩
  have h1' := h1 .federation hm
  subst h1'
  exact Bool.noConfusion (h2 .republikaSrpska hf)

/-- The mother (Republika Srpska) applied and had the child entered first, in Brčko; the father (the Federation) then had it entered at the mission. -/
def witness : Child := ⟨true, true, none, some .federation, some .republikaSrpska, some .republikaSrpska⟩

/-- The mother applied first, in Brčko; before anything was entered there, the father had the child entered at the mission. -/
def pending : Child := ⟨true, true, none, some .federation, some .federation, some .republikaSrpska⟩

/-- The conflict on every reading by which the parent who both applied and entered first is the first. -/
theorem conflict_of_first (first : Child → Option Entity) (h : first witness = some .republikaSrpska) : GenuineConflict stateNorm (brckoRule first) :=
  genuine_at rfl rfl rfl rfl h

/-- The witness in words: a child of a family registered in Brčko is born in Vienna; the father is a citizen of the Federation, the mother of Republika Srpska, and they do not agree. The mother applies
first and has the child entered in Brčko; the father then has it entered at the embassy. By SL the child is a citizen of the Federation, by BL of Republika Srpska. -/
theorem conflict : GenuineConflict stateNorm brckoNorm := conflict_of_first firstAct rfl

theorem conflict_if_first_entry_decides : GenuineConflict stateNorm (brckoRule (·.firstEntered)) := conflict_of_first _ rfl

/-- With a single entry, at the mission, while the mother's earlier application is pending: a conflict if the first application decides. -/
theorem conflict_application_pending : GenuineConflictAt stateNorm (brckoRule (·.firstApplied)) pending := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩
  intro c ⟨h1, h2⟩
  have h1' := h1 .federation rfl
  subst h1'
  exact Bool.noConfusion (h2 .republikaSrpska rfl)

/-- Control: where the parent who had the child entered at the mission is also the first, the two rules agree. -/
theorem no_collision_if_same_parent {first : Child → Option Entity} (s : Child) (h : first s = s.enteredAtMission) :
    ¬ Collide stateNorm (brckoRule first) s := by
  intro ⟨ha, _, hc⟩
  have h1 := ha.1.2.2
  match hm : s.enteredAtMission with
  | none => rw [hm] at h1; exact Bool.noConfusion h1
  | some e =>
    refine hc (only e) ⟨fun e' he => ?_, fun e' he => ?_⟩
    · cases Option.some.inj (hm.symm.trans he); rfl
    · cases Option.some.inj ((h.trans hm).symm.trans he); exact atLeast_only e

/-- Control: in the case of one entry nothing collides if the first entry decides. -/
theorem no_collision_pending_if_first_entry_decides : ¬ Collide stateNorm (brckoRule (·.firstEntered)) pending :=
  no_collision_if_same_parent pending rfl

/-- Control, a reading not taken: if a person could have both entity citizenships, nothing would collide. -/
theorem no_collision_if_both_can_be_held (s : Child) : ¬ Collide (stateRule atLeast) brckoNorm s :=
  fun h => h.2.2 ⟨true, true⟩ ⟨fun e _ => by cases e <;> rfl, fun e _ => by cases e <;> rfl⟩

/-- Control, a reading not taken: if BL čl. 1 st. 3 made each rule of BL give way to SL, the pair would be settled for SL. -/
theorem settled_if_brcko_yields : Settled stateNorm { brckoNorm with yields := fun src => src.jurisdiction = .state } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih3807
