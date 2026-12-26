import BihLaw.Defeasible

/-!
# BIH-2331: the child of a parent who acquired citizenship of the Federation otherwise than by naturalisation: no facilitated naturalisation (FBiH Zakon o državljanstvu čl. 10 st. 1 tač. a) vs a right to it (Zakon o državljanstvu BiH čl. 11 st. 1)

Formalized in MH-1759. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "CL": Zakon o
državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16). "RL": Zakon o državljanstvu Republike Srpske (59/14).

* SL čl. 11 st. 1: 'Dijete mlađe od 18 godina čiji je jedan roditelj stekao državljanstvo BiH ima pravo da dobije državljanstvo BiH naturalizacijom
  ako ono ima odobren privremeni ili stalni boravak na teritoriji Bosne i Hercegovine.' St. 2: a parent who is a citizen may apply; a child over 14
  must consent. SL čl. 31 st. 2: the authorities of the entities decide.
* CL čl. 10 st. 1: 'Dijete mlađe od 18 godina ima pravo steći državljanstvo Federacije naturalizacijom pod uvjetom: a) da je jedan roditelj stekao
  državljanstvo Federacije naturalizacijom i b) da dijete ima odobren privremeni ili stalni boravak na teritoriji Bosne i Hercegovine, s tim da u
  momentu podnošenja zahtjeva ima privremeni boravak ili stalni boravak na teritoriji Federacije.'
* CL čl. 4 lists the grounds of acquisition: 'd) naturalizacijom; e) međunarodnim sporazumom; f) promjenom državljanstva Republike Srpske u
  državljanstvo Federacije ili izborom državljanstva Federacije.' Čl. 27 st. 1: a citizen of Republika Srpska living in the Federation acquires its
  citizenship 'promjenom entitetskog državljanstva, predviđenog članom 4. tačka f)'.

**The witness meets both readings of 'stekao' in SL.** The parent was naturalised in Republika Srpska, so acquired the citizenship of BiH by
naturalisation, moved to Sarajevo and changed to the citizenship of the Federation (CL čl. 27). SL is met also if 'stekao' meant only naturalised
parents (`conflict_if_only_naturalised_parents`). CL is not: the parent acquired the citizenship **of the Federation** by change, another ground
than naturalisation. The rulebook 85/16 čl. 26 st. 1 tač. c asks for proof that the parent 'je stekao državljanstvo Federacije putem naturalizacije'.
Republika Srpska offers nothing either: RL čl. 15 st. 1 tač. b asks for the child's residence there, tač. a for two naturalised parents.

**The reading not taken**: 'naturalizacijom' in CL tač. a as naturalisation in either entity. Then the witness's child qualifies, and only parents who
acquired citizenship on another ground remain: `conflict_if_either_entity_counts`.

**Priority.** Different legal orders, and no clause by which a rule of CL gives way (see BIH-2330).
-/

namespace BihLaw.Findings.Bih2331

/-- How the parent acquired the citizenship of BiH (SL čl. 5). -/
inductive StateGround where
  | naturalisation
  | treaty
  | other
  deriving DecidableEq, Repr

/-- How the parent acquired the citizenship of the Federation (CL čl. 4). -/
inductive EntityGround where
  | naturalisation
  | treaty
  /-- Čl. 4 tač. f, čl. 27 st. 1. -/
  | changeOfEntity
  | other
  deriving DecidableEq, Repr

/-- A foreign child whose parent has become a citizen of BiH and of the Federation. The parent applies; a child over 14 consents. -/
structure Child where
  age : Nat
  parentState : StateGround
  parentEntity : EntityGround
  /-- The child has approved temporary or permanent residence in BiH. -/
  residesInBiH : Bool
  /-- That residence is in the Federation when the application is filed. -/
  residesInFederation : Bool
  /-- No ground of SL čl. 9 st. 2 (security, public order, the interests of BiH) on which 'Naturalizacija neće biti odobrena'; CL čl. 8 st. 2 has the
  same. (Added in the cross-check, MH-2157.) -/
  noRefusalGround : Bool
  /-- The application rests on another ground than the parent's citizenship: the child of a stateless person or refugee (SL čl. 12 st. 2, CL čl. 11
  st. 2), a descendant of an emigrant (SL čl. 13, CL čl. 12), a treaty (CL čl. 15). (Added in the cross-check, MH-2157.) -/
  otherGround : Bool
  deriving Repr

inductive Outcome where
  | granted
  | refused
  deriving DecidableEq, Repr

/-- SL čl. 11 st. 1, with `parentCounts` the reading of 'stekao'. Conditions: under 18; a parent who acquired citizenship of BiH; residence in BiH;
no ground of čl. 9 st. 2 against it. Allowed, as a right: the citizenship is granted. -/
def stateRule (parentCounts : StateGround → Prop) : Norm Child Outcome :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
        article := "čl. 11 st. 1" }
    scope := fun s => s.age < 18 ∧ parentCounts s.parentState ∧ s.residesInBiH = true ∧ s.noRefusalGround = true
    deontic := .permission fun _ c => c = .granted }

/-- CL čl. 10 st. 1, with `parentCounts` the reading of tač. a. Condition: a child under 18 who applies on no other
ground (čl. 8 is for persons of 18, čl. 9 for spouses). Compliant: granted only if a parent acquired citizenship of the Federation
by naturalisation and the child resides in BiH and, when applying, in the Federation. -/
def fbihRule (parentCounts : Child → Prop) : Norm Child Outcome :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 34/16", article := "čl. 10 st. 1 tač. a" }
    scope := fun s => s.age < 18 ∧ s.otherGround = false
    deontic := .duty fun s c => c = .granted → parentCounts s ∧ s.residesInBiH = true ∧ s.residesInFederation = true }

/-- The words as written: every parent who acquired citizenship. SL čl. 5 uses 'stiče se' for all grounds. -/
def stateNorm : Norm Child Outcome := stateRule fun _ => True

/-- The words as written: the citizenship of the Federation, by naturalisation. -/
def fbihNorm : Norm Child Outcome := fbihRule fun s => s.parentEntity = .naturalisation

def witness : Child :=
  { age := 12, parentState := .naturalisation, parentEntity := .changeOfEntity, residesInBiH := true, residesInFederation := true,
    noRefusalGround := true, otherGround := false }

/-- The witness in words: a mother was naturalised in Republika Srpska, moved to Sarajevo and changed to the citizenship of the Federation. Her
twelve-year-old son, a foreigner, has temporary residence in Sarajevo. The state law gives him a right to citizenship; the FBiH law refuses it, because
she did not acquire the citizenship of the Federation by naturalisation. -/
theorem conflict : GenuineConflict stateNorm fbihNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, trivial, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨show 12 < 18 by decide, rfl⟩,
      .granted, rfl, fun h => EntityGround.noConfusion (h rfl).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The conflict stands if 'stekao' in the state law means only parents who were naturalised. -/
theorem conflict_if_only_naturalised_parents : GenuineConflict (stateRule fun g => g = .naturalisation) fbihNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨show 12 < 18 by decide, rfl⟩,
      .granted, rfl, fun h => EntityGround.noConfusion (h rfl).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The conflict stands if naturalisation in either entity counts for the FBiH law: the parent who acquired citizenship under
a treaty (as čl. 1 st. 2 of the treaty with the SR Yugoslavia, Međunarodni ugovori 4/03, allows; its čl. 4 opens a way of its own for the child, which does not take
away the right of SL čl. 11). -/
theorem conflict_if_either_entity_counts : GenuineConflict stateNorm (fbihRule fun s => s.parentState = .naturalisation) :=
  ⟨{ witness with parentState := .treaty, parentEntity := .treaty },
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, trivial, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨show 12 < 18 by decide, rfl⟩,
      .granted, rfl, fun h => StateGround.noConfusion (h rfl).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control: only if both narrow readings are taken together does the parent's ground separate nothing; for a child living in the Federation the two
laws then agree. -/
theorem no_collision_if_both (s : Child) (h : s.residesInFederation = true) :
    ¬ Collide (stateRule fun g => g = .naturalisation) (fbihRule fun s => s.parentState = .naturalisation) s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2.1, ha.1.2.2.1, h⟩

end BihLaw.Findings.Bih2331
