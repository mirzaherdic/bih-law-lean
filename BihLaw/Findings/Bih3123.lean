import BihLaw.Defeasible

/-!
# BIH-3123: the child of a parent who acquired citizenship of Republika Srpska otherwise than by naturalisation: no facilitated acquisition (Zakon o državljanstvu RS čl. 15 st. 1 tač. b) vs a right to it (Zakon o državljanstvu BiH čl. 11 st. 1)

Formalized in MH-2164. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14).

* SL čl. 11 st. 1: 'Dijete mlađe od 18 godina čiji je jedan roditelj stekao državljanstvo BiH ima pravo da dobije državljanstvo BiH naturalizacijom ako ono ima odobren
  privremeni ili stalni boravak na teritoriji Bosne i Hercegovine.' St. 2: a parent who is a citizen may apply; a child over 14 consents. SL čl. 31 st. 2: the entities decide.
* RL čl. 15 st. 1: a child under 18 acquires the citizenship 'a) ako su oba roditelja stekla državljanstvo Republike Srpske prirođenjem ili b) ako dijete ima odobren privremeni
  ili stalni boravak na teritoriji Republike Srpske, a jedan je roditelj stekao državljanstvo Republike Srpske prirođenjem ili v) ako je samo jedan roditelj stekao državljanstvo
  Republike Srpske prirođenjem, dok je drugi bez državljanstva ili nepoznatog državljanstva, a dijete je stalno nastanjeno u inostranstvu'.
* RL čl. 5 lists the grounds: 'v) prijemom državljanina Federacije Bosne i Hercegovine u državljanstvo Republike Srpske, … d) prirođenjem i đ) na osnovu međunarodnog
  sporazuma.' Čl. 29 st. 1: a citizen of the Federation living in Republika Srpska acquires its citizenship on application.

**The witness meets both readings of 'stekao' in SL.** The parent was naturalised in the Federation, moved to Banja Luka and was admitted to the citizenship of Republika Srpska (RL čl. 29).
So SL is met also if 'stekao' meant only naturalised parents (`conflict_if_only_naturalised_parents`). RL is not: she acquired the citizenship **of Republika Srpska** by
admission, another ground than 'prirođenje'. The Federation offers nothing either: its law asks that the child reside there when applying (34/16 čl. 10 st. 1 tač. b).

**The reading not taken**: 'prirođenjem' as naturalisation in either entity. Then only parents who acquired citizenship on another ground remain: `conflict_if_either_entity_counts`.

RL also has the child's residence in Republika Srpska where SL has BiH; the witness has it there, so the clash does not rest on this. Twin: BIH-2331 (FBiH law).

**Priority.** Different legal orders, and no clause by which a rule of RL gives way. SL čl. 1 st. 2 ('Zakoni o državljanstvu koje donose entiteti moraju biti u
skladu sa Ustavom Bosne i Hercegovine i ovim zakonom') says what the entity law must be; it does not settle the clash.
-/

namespace BihLaw.Findings.Bih3123

/-- How the parent acquired the citizenship of BiH (SL čl. 5). -/
inductive StateGround where
  | naturalisation
  | treaty
  | other
  deriving DecidableEq, Repr

/-- How the parent acquired the citizenship of Republika Srpska (RL čl. 5). -/
inductive EntityGround where
  | naturalisation
  | treaty
  /-- Čl. 5 tač. v, čl. 29 st. 1: a citizen of the Federation admitted to the citizenship of Republika Srpska. -/
  | admission
  | other
  deriving DecidableEq, Repr

inductive OtherParent where
  /-- Naturalised in Republika Srpska. -/
  | naturalised
  /-- Without citizenship or of unknown citizenship. -/
  | stateless
  | otherForeigner
  deriving DecidableEq, Repr

/-- A foreign child whose parent has become a citizen of BiH and of Republika Srpska. The parent applies; a child of 14 consents. -/
structure Child where
  age : Nat
  parentState : StateGround
  parentEntity : EntityGround
  otherParent : OtherParent
  /-- The child has approved temporary or permanent residence in BiH. -/
  residesInBiH : Bool
  /-- That residence is in Republika Srpska. -/
  residesInRS : Bool
  /-- The child is permanently settled abroad. -/
  settledAbroad : Bool
  deriving Repr

inductive Outcome where
  | granted
  | refused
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

/-- SL čl. 11 st. 1, with `parentCounts` the reading of 'stekao'. Conditions: under 18; a parent who acquired citizenship of BiH; residence in BiH.
Allowed, as a right: the citizenship is granted. -/
def stateRule (parentCounts : StateGround → Prop) : Norm Child Outcome :=
  { source := stateSource "čl. 11 st. 1"
    scope := fun s => s.age < 18 ∧ parentCounts s.parentState ∧ s.residesInBiH = true
    deontic := .permission fun _ c => c = .granted }

/-- RL čl. 15 st. 1 tač. a, b, v, with `parentCounts` the reading of 'stekao … prirođenjem'. Condition: a child under 18. Compliant: granted only in one of the three cases. -/
def rsRule (parentCounts : Child → Prop) : Norm Child Outcome :=
  { source := rsSource "čl. 15 st. 1"
    scope := fun s => s.age < 18
    deontic := .duty fun s c => c = .granted →
      (parentCounts s ∧ s.otherParent = .naturalised) ∨
      (s.residesInRS = true ∧ (parentCounts s ∨ s.otherParent = .naturalised)) ∨
      (s.settledAbroad = true ∧ parentCounts s ∧ s.otherParent = .stateless) }

/-- The words as written: every parent who acquired citizenship. SL čl. 5 uses 'stiče se' for all grounds. -/
def stateNorm : Norm Child Outcome := stateRule fun _ => True

/-- The words as written: the citizenship of Republika Srpska, by naturalisation. -/
def rsNorm : Norm Child Outcome := rsRule fun s => s.parentEntity = .naturalisation

def witness : Child :=
  { age := 12, parentState := .naturalisation, parentEntity := .admission, otherParent := .otherForeigner,
    residesInBiH := true, residesInRS := true, settledAbroad := false }

/-- The witness in words: a mother was naturalised in the Federation, moved to Banja Luka and was admitted to the citizenship of Republika Srpska. Her twelve-year-old son,
a foreigner like his father, has temporary residence in Banja Luka. SL gives him a right to citizenship; RL refuses it, because she did not acquire the citizenship of
Republika Srpska by naturalisation. -/
theorem conflict : GenuineConflict stateNorm rsNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, trivial, rfl⟩, Norm.applies_of_no_exceptions rfl (show 12 < 18 by decide),
      .granted, rfl, fun h => by have h := h rfl; simp [witness] at h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The conflict stands if 'stekao' in SL means only parents who were naturalised. -/
theorem conflict_if_only_naturalised_parents : GenuineConflict (stateRule fun g => g = .naturalisation) rsNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (show 12 < 18 by decide),
      .granted, rfl, fun h => by have h := h rfl; simp [witness] at h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The conflict stands if naturalisation in either entity counts for RL: the parent who acquired citizenship under a treaty (as čl. 1 st. 2 of the treaty with the SR
Yugoslavia, Međunarodni ugovori 4/03, allows; its čl. 4 opens a way of its own for the child, which does not take away the right of SL čl. 11). -/
theorem conflict_if_either_entity_counts : GenuineConflict stateNorm (rsRule fun s => s.parentState = .naturalisation) :=
  ⟨{ witness with parentState := .treaty, parentEntity := .treaty },
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, trivial, rfl⟩, Norm.applies_of_no_exceptions rfl (show 12 < 18 by decide),
      .granted, rfl, fun h => by have h := h rfl; simp [witness] at h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control: only if both narrow readings are taken together does the parent's ground separate nothing; for a child living in Republika Srpska the two laws then agree. -/
theorem no_collision_if_both (s : Child) (h : s.residesInRS = true) :
    ¬ Collide (stateRule fun g => g = .naturalisation) (rsRule fun s => s.parentState = .naturalisation) s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inr (Or.inl ⟨h, Or.inl ha.1.2.1⟩)

end BihLaw.Findings.Bih3123
