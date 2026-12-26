import BihLaw.Defeasible

/-!
# BIH-3126: a child born abroad of one RS and one FBiH parent who disagree: the parent who applied to an authority of Republika Srpska decides (Zakon o državljanstvu RS čl. 8 st. 1 tač. b) vs the parent who had the child entered at the mission (Zakon o državljanstvu BiH čl. 28 st. 2 tač. b)

Formalized in MH-2164. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14).

* SL čl. 28 st. 2: 'Ako roditelji ili usvojitelji imaju državljanstva različitih entiteta, dijete će: … b) ako je rođeno u inostranstvu, dijete će: 1) steći državljanstvo entiteta
  kako je to dogovoreno među roditeljima, ili 2) ako dogovor nije postignut, dijete će steći: - u slučaju sticanja porijeklom, državljanstvo entiteta roditelja koji je u
  diplomatsko-konzularnom predstavništvu Bosne i Hercegovine upisao dijete u matičnu knjigu rođenih'.
* RL čl. 8 st. 1: 'Ako jedan od roditelja djeteta iz člana 6. ovog zakona ima državljanstvo Republike Srpske, a drugi ima državljanstvo Federacije Bosne i Hercegovine, dijete stiče
  državljanstvo Republike Srpske: … b) ako je rođeno u inostranstvu: 1) ukoliko su roditelji saglasni ili 2) ukoliko roditelji nisu saglasni, ako roditelj koji je podnio prijavu
  nadležnom organu Republike Srpske, odnosno diplomatsko-konzularnom predstavništvu Bosne i Hercegovine u inostranstvu radi upisa djeteta u matičnu knjigu ima državljanstvo
  Republike Srpske.'

**The case needs two applications**, by different parents: one has the child entered at the mission, the other applies directly in Republika Srpska. With an entry at the
mission alone the two laws agree, with a direct application alone SL names nobody (`no_collision_without_both`).

**Whose application counts in RL when both parents filed one?** RL names the parent who applied in Republika Srpska 'odnosno' at the mission, and does not foresee two. Three readings:
any application by the RS parent suffices (`rsNorm`); the first one filed counts (`conflict_if_first_counts`); or the rule speaks only where a single parent applied, and then nothing collides
(`no_collision_if_sole_applicant`). In the witness the mother applied first, so the clash stands on the first two.

**'Djeteta iz člana 6.'** To the letter, a child born abroad of one RS parent is a child of čl. 6 only if otherwise without citizenship (tač. v), which a child of two citizens of BiH
never is (BIH-3114). Read so, tač. b never applies and nothing collides (`no_collision_to_the_letter`). The reading taken is that the article means a child who acquires citizenship by descent:
the letter would leave tač. b with nothing to say.

**One entity citizenship.** SL čl. 25: those who are citizens under čl. 6 to 8 'već imaju državljanstvo **jednog** od entiteta'; čl. 29: after a move 'državljanstvo
entiteta se također **mijenja**'; RL čl. 29 st. 3: who acquires the citizenship of the Federation loses that of Republika Srpska. No article says outright that a person
cannot have both. If both could be held, the two laws would add up: `no_collision_if_both_can_be_held`. Twin: BIH-2334 (FBiH law).

**Priority.** Different legal orders, and no clause by which a rule of RL gives way. SL čl. 1 st. 2 ('Zakoni o državljanstvu koje donose entiteti moraju biti u
skladu sa Ustavom Bosne i Hercegovine i ovim zakonom') says what the entity law must be; it does not settle the clash.
-/

namespace BihLaw.Findings.Bih3126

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
  /-- The parent who applied directly to an authority of Republika Srpska for the entry. -/
  appliedInRS : Option Parent
  /-- Where there are both, the direct application was filed first. -/
  directFirst : Bool
  /-- Without the citizenship of BiH the child would have none. -/
  otherwiseStateless : Bool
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

/-- RS law on citizenship ("RL"). -/
def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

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

/-- RL čl. 8 st. 1 tač. b, 2) (quoted above), with `decides` which application counts. Conditions: parents of different entities (the type); born abroad; no agreement; the
parent whose application counts is the citizen of Republika Srpska. Compliant: the child has the citizenship of Republika Srpska. -/
def rsRule (decides : Child → Prop) : Norm Child Holding :=
  { source := rsSource "čl. 8 st. 1 tač. b"
    scope := fun s => s.bornAbroad = true ∧ s.agreement = none ∧ decides s
    deontic := .duty fun _ c => c.republikaSrpska = true }

/-- The reading taken: the RS parent applied, in Republika Srpska or at the mission. -/
def rsNorm : Norm Child Holding :=
  rsRule fun s => s.appliedInRS = some .ofRepublikaSrpska ∨ s.enteredAtMission = some .ofRepublikaSrpska

/-- The parent whose application was filed first. -/
def firstApplicant (s : Child) : Option Parent :=
  match s.appliedInRS, s.enteredAtMission with
  | some p, none => some p
  | none, q => q
  | some p, some q => if s.directFirst then some p else some q

def witness : Child :=
  { bornAbroad := true, agreement := none, enteredAtMission := some .ofFederation, appliedInRS := some .ofRepublikaSrpska,
    directFirst := true, otherwiseStateless := false }

theorem clash {s : Child} (h : s.enteredAtMission = some .ofFederation) (c : Holding) :
    ¬ ((∀ p, s.enteredAtMission = some p → c = onlyThatOf p) ∧ c.republikaSrpska = true) := by
  intro ⟨h1, h2⟩
  have h' := h1 _ h
  subst h'
  exact Bool.noConfusion h2

/-- The witness in words: a child is born in Stuttgart; its parents, the father a citizen of the Federation and the mother of Republika Srpska, do not agree. The mother applies
directly to the registry in Banja Luka; the father then has the child entered at the consulate. By SL the child is a citizen of the Federation, by RL of Republika Srpska. -/
theorem conflict : GenuineConflict stateNorm rsNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, clash rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The conflict stands if only the application filed first counts in RL. -/
theorem conflict_if_first_counts : GenuineConflict stateNorm (rsRule fun s => firstApplicant s = some .ofRepublikaSrpska) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, clash rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

theorem no_collision_of_mission {s : Child} {decides : Child → Prop} (h : s.enteredAtMission = some .ofRepublikaSrpska) :
    ¬ Collide stateNorm (rsRule decides) s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨false, true⟩ ⟨fun p hp => ?_, rfl⟩
  cases Option.some.inj (h.symm.trans hp)
  rfl

/-- Control: with only one of the two applications nothing collides. -/
theorem no_collision_without_both (s : Child) (h : s.enteredAtMission = none ∨ s.appliedInRS = none) : ¬ Collide stateNorm rsNorm s := by
  intro hc
  cases h with
  | inl h => have := hc.1.1.2.2; rw [h] at this; exact Bool.noConfusion this
  | inr h =>
    cases hc.2.1.1.2.2 with
    | inl h' => rw [h] at h'; exact Option.noConfusion h'
    | inr h' => exact no_collision_of_mission h' hc

/-- Control: nor where the RS parent had the child entered at the mission. -/
theorem no_collision_if_same_parent (s : Child) (h : s.enteredAtMission = some .ofRepublikaSrpska) : ¬ Collide stateNorm rsNorm s :=
  no_collision_of_mission h

/-- Control, a reading not taken: if RL speaks only where no other parent applied, nothing collides. -/
theorem no_collision_if_sole_applicant (s : Child) :
    ¬ Collide stateNorm (rsRule fun s => (s.appliedInRS = some .ofRepublikaSrpska ∨ s.enteredAtMission = some .ofRepublikaSrpska) ∧
      s.appliedInRS ≠ some .ofFederation ∧ s.enteredAtMission ≠ some .ofFederation) s := by
  intro hc
  have h1 := hc.1.1.2.2
  have h2 := hc.2.1.1.2.2.2.2
  match hm : s.enteredAtMission with
  | none => rw [hm] at h1; exact Bool.noConfusion h1
  | some .ofFederation => exact h2 hm
  | some .ofRepublikaSrpska => exact no_collision_of_mission hm hc

/-- Control, a reading not taken: if 'dijete iz člana 6.' is read to the letter (tač. v: otherwise without citizenship), the rule reaches no child of these parents. -/
theorem no_collision_to_the_letter (s : Child) (h : s.otherwiseStateless = false) :
    ¬ Collide stateNorm (rsRule fun s => s.otherwiseStateless = true ∧
      (s.appliedInRS = some .ofRepublikaSrpska ∨ s.enteredAtMission = some .ofRepublikaSrpska)) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2.1)

/-- Control, the reading not taken: if a person could have both entity citizenships, nothing would collide. -/
theorem no_collision_if_both_can_be_held (s : Child) : ¬ Collide (stateRule atLeastThatOf) rsNorm s :=
  fun h => h.2.2 ⟨true, true⟩ ⟨fun p _ => by cases p <;> rfl, rfl⟩

end BihLaw.Findings.Bih3126
