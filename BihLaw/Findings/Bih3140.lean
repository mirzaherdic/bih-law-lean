import BihLaw.Defeasible

/-!
# BIH-3140: renunciation, withdrawal and international agreements: decided by the RS Ministry of Administration and Local Self-Government (Zakon o državljanstvu RS čl. 31 st. 1) vs by the Ministry of Civil Affairs (Zakon o državljanstvu BiH čl. 31 st. 1)

Formalized in MH-2166 after its FBiH relative BIH-2325. "RL": Službeni glasnik Republike Srpske 59/14. "SL": official consolidated text, Službeni glasnik BiH 22/16.

* RL čl. 31 st. 1: 'Rješenje o sticanju i prestanku državljanstva Republike Srpske donosi Ministarstvo uprave i lokalne samouprave, s tim što se o sticanju državljanstva porijeklom i
  rođenjem na teritoriji Republike Srpske ne donosi posebno rješenje.' Čl. 19: that citizenship ends by release, renunciation, withdrawal and international agreement; čl. 5 tač. đ: it
  is acquired by agreement too. Čl. 31 st. 6: a renunciation is filed with the RS ministry.
* SL čl. 31 st. 1: 'Odluke o sticanju ili prestanku državljanstva BiH donosi Ministarstvo civilnih poslova …, osim odluka iz čl. 6., 7., 8., 9., 10., 11., 12., 13., 14., 15., 21., 22. i 42.'
  Renunciation (čl. 19), withdrawal (čl. 23), acquisition and loss by agreement (čl. 5 tač. e, čl. 18 tač. d) are not among them.

**Two decisions?** If the RS ruling were on the citizenship of Republika Srpska alone, each ministry could decide its own (`no_collision_if_two_decisions`). Not taken: whoever acquires that
citizenship is 'samim tim' a citizen of BiH (RL čl. 2 st. 1, SL čl. 2 st. 1), and whoever loses it loses that of BiH 'istovremeno' unless the Federation's is acquired (RL čl. 2 st. 2, SL
čl. 27). The RS ministry's own rulebook on records (86/14, čl. 3) lists, 'по рјешењу Министарства', those whose citizenship ended 'отпустом, одрицањем или на основу међународног споразума',
and those 'којима је држављанство БиХ престало одузимањем'.

**Does the RS ministry only follow a decision of the Ministry of Civil Affairs?** RL says nothing of one; it has the RS ministry find the conditions met (čl. 23 st. 2, 'nakon što nadležni
organ utvrdi') and send its decision to the Ministry of Civil Affairs afterwards (čl. 33 st. 1, which leaves out only čl. 6 to 10, 29, 30 and 37 to 39).

**No reservation.** The FBiH law gives its ministry the cases of agreements only 'ako propisom Bosne i Hercegovine nije drugačije određeno', and leaves renunciation and withdrawal to the
Ministry of Civil Affairs (čl. 33 tač. a, d). RL has no such words in čl. 31, so what kept BIH-2325 open does not arise here.

**Priority.** Two legal orders; SL čl. 1 st. 2 names the law to follow and is no clause by which the rule yields.
-/

namespace BihLaw.Findings.Bih3140

open BihLaw

inductive Ground where
  /-- SL čl. 19, RL čl. 23, 24 -/
  | renunciation
  /-- SL čl. 23, RL čl. 26 -/
  | withdrawal
  /-- SL čl. 18 tač. d, RL čl. 19 tač. g -/
  | lossByAgreement
  /-- SL čl. 5 tač. e, RL čl. 5 tač. đ -/
  | acquisitionByAgreement
  /-- the other grounds decided on by a ruling: naturalisation, regaining, release, … (SL čl. 31 st. 2) -/
  | leftToEntities
  /-- special benefit: SL čl. 15 and 31 st. 3 (Council of Ministers), RL čl. 17 -/
  | specialBenefit
  deriving DecidableEq, Repr

/-- A case on the citizenship of Republika Srpska that needs a ruling. -/
structure Case where
  ground : Ground
  /-- the person has or acquires the citizenship of the Federation -/
  federation : Bool
  deriving Repr

inductive Body where
  | rsMinistry
  | civilAffairs
  | councilOfMinisters
  deriving DecidableEq, Repr

/-- Whose decision the change of each citizenship rests on. -/
structure Decided where
  rs : Body
  bih : Body
  deriving Repr

/-- The change of the citizenship of Republika Srpska changes that of BiH too: always on acquisition (čl. 2 st. 1 of both laws), on loss unless the person has that of the
Federation (RL čl. 2 st. 2, SL čl. 27). -/
def Case.changesBih (c : Case) : Prop := c.ground = .acquisitionByAgreement ∨ c.federation = false

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- RL čl. 31 st. 1 (quoted above). Condition: a ruling on acquiring or losing the citizenship of Republika Srpska (every `Case`). Exception: special interest, for which čl. 17 refers to
the state law's rule on who decides. Compliant: the RS ministry's ruling decides, for the citizenship of BiH too where that changes with it. -/
def rsDecides : Norm Case Decided :=
  { source := rsLaw "čl. 31 st. 1"
    scope := fun _ => True
    exceptions := [{ source := rsLaw "čl. 17", holds := fun c => c.ground = .specialBenefit }]
    deontic := .duty fun c d => d.rs = .rsMinistry ∧ (c.changesBih → d.bih = .rsMinistry) }

/-- SL čl. 31 st. 1 (quoted above). Condition: a decision on acquiring or losing the citizenship of BiH. Exception: those under the listed articles. Compliant: the Ministry of Civil
Affairs decides. -/
def stateDecides : Norm Case Decided :=
  { source := stateLaw "čl. 31 st. 1"
    scope := fun c => c.changesBih
    exceptions := [{ source := stateLaw "čl. 31 st. 1 do 3", holds := fun c => c.ground = .leftToEntities ∨ c.ground = .specialBenefit }]
    deontic := .duty fun _ d => d.bih = .civilAffairs }

theorem genuine (c : Case) (hb : c.changesBih) (h₁ : c.ground ≠ .leftToEntities) (h₂ : c.ground ≠ .specialBenefit) : GenuineConflict rsDecides stateDecides := by
  refine ⟨c, ⟨⟨trivial, ?_⟩, ⟨hb, ?_⟩, fun _ h => Body.noConfusion ((h.1.2 hb).symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he hh
    cases he with
    | head => exact h₂ hh
    | tail _ h' => cases h'
  · intro e he hh
    cases he with
    | head => exact hh.elim h₁ h₂
    | tail _ h' => cases h'

/-- Witness: a citizen of Republika Srpska living in Vienna, with Austrian citizenship guaranteed, renounces. RL has the ministry in Banja Luka decide, and her citizenship of BiH ends by
that ruling; SL has the Ministry of Civil Affairs decide. -/
theorem conflict : GenuineConflict rsDecides stateDecides :=
  genuine ⟨.renunciation, false⟩ (Or.inr rfl) (by decide) (by decide)

/-- The same for a withdrawal, -/
theorem conflict_withdrawal : GenuineConflict rsDecides stateDecides :=
  genuine ⟨.withdrawal, false⟩ (Or.inr rfl) (by decide) (by decide)

/-- for an acquisition under a treaty, -/
theorem conflict_acquisition_by_agreement : GenuineConflict rsDecides stateDecides :=
  genuine ⟨.acquisitionByAgreement, false⟩ (Or.inl rfl) (by decide) (by decide)

/-- and for a loss under one (no treaty in force provides for a loss, so this half has no case today). -/
theorem conflict_loss_by_agreement : GenuineConflict rsDecides stateDecides :=
  genuine ⟨.lossByAgreement, false⟩ (Or.inr rfl) (by decide) (by decide)

/-- Control: naturalisation and release are the entity's to decide under both laws. -/
theorem no_collision_left_to_entities (c : Case) (h : c.ground = .leftToEntities) : ¬ Collide rsDecides stateDecides c :=
  fun hc => not_collide_of_defeated_right (a := rsDecides) (b := stateDecides) ⟨_, List.Mem.head _, Or.inl h⟩ hc

/-- Control, the reading not taken: an RS ruling on the citizenship of Republika Srpska alone. -/
theorem no_collision_if_two_decisions (c : Case) :
    ¬ Collide { rsDecides with deontic := .duty fun _ d => d.rs = .rsMinistry } stateDecides c :=
  fun h => h.2.2 ⟨.rsMinistry, .civilAffairs⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3140
