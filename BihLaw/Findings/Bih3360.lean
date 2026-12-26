import BihLaw.Defeasible

/-!
# BIH-3360: sale by sample outside the economy, material defect or non-fulfilment

FBiH Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11;
the corpus text is ekavian and not a gazette page).

* čl. 479: "Nedostatak postoji: … 4) kad je prodavac predao stvar koja nije saobrazna uzorku ili modelu, osim ako su uzorak ili
  model pokazani samo radi obaveštenja."
* čl. 481 st. 1: "Kupac je dužan … da o vidljivim nedostacima obavesti prodavca u roku od osam dana, a kod ugovora u privredi
  bez odlaganja, inače gubi pravo koje mu po tom osnovu pripada." Čl. 482 st. 1 has eight days from the discovery for hidden ones.
* čl. 538 st. 1: "U slučaju prodaje po uzorku ili modelu kod ugovora u privredi ako stvar … nije saobrazna uzorku ili modelu,
  prodavac odgovara po propisima o odgovornosti prodavca za materijalne nedostatke stvari, a u drugim slučajevima po propisima o
  odgovornosti za neispunjenje obaveze."
* čl. 262 st. 2: "Kad dužnik ne ispuni obavezu …, poverilac ima pravo zahtevati i naknadu štete koju je usled toga pretrpeo."

Čl. 538 st. 1 answers the question which rules govern: it names the liability for material defects and keeps it for the economy.
Its second limb is strictly narrower than čl. 479 tač. 4, so it prevails (`settled`). The comparison is of the two bases of
liability, not of čl. 481 alone: whether the defect was visible says how the first basis works, not whether it governs
(`conflict_if_notice_rule_alone` shows what the other division would give).
-/

namespace BihLaw.Findings.Bih3360

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- A thing handed over that is not 'saobrazna uzorku ili modelu', or is; the parties did not limit the seller's liability
(čl. 486), and the difference existed when the risk passed (čl. 478 st. 1). -/
structure Delivery where
  /-- 'prodaja po uzorku ili modelu' (čl. 538). -/
  saleBySample : Bool
  /-- 'ugovor u privredi' (čl. 25 st. 2). -/
  economy : Bool
  /-- The thing is not 'saobrazna uzorku ili modelu'. -/
  differs : Bool
  /-- The sample was shown 'samo radi obaveštenja' (čl. 479 tač. 4, čl. 538 st. 2). -/
  informationOnly : Bool
  /-- 'Neznatan materijalni nedostatak' (čl. 478 st. 3). -/
  insignificant : Bool
  /-- The seller knew the defect or could not but know it (čl. 485). -/
  sellerKnew : Bool
  /-- 'prinudna javna prodaja' (čl. 487). -/
  forcedSale : Bool
  /-- Visible on the usual inspection (čl. 481); otherwise hidden (čl. 482). -/
  visible : Bool
  /-- The buyer told the seller within the period of čl. 481 or 482. -/
  noticeInTime : Bool
  deriving Repr

/-- What the buyer does. -/
inductive Step where
  | claimDamages
  | noClaim
  deriving Repr, DecidableEq

/-- Exceptions to the loss of the right for want of notice; the first stands in tač. 4 itself. -/
def defectExceptions : List (Exception Delivery) :=
  [{ source := zoo "čl. 479 tač. 4", holds := fun s => s.informationOnly = true },
   { source := zoo "čl. 478 st. 3", holds := fun s => s.insignificant = true },
   { source := zoo "čl. 485", holds := fun s => s.sellerKnew = true },
   { source := zoo "čl. 487", holds := fun s => s.forcedSale = true }]

/-- Čl. 479 tač. 4 with 481 st. 1 and 482 st. 1: the difference is a material defect, and without timely notice the buyer has
no claim on it. -/
def materialDefect : Norm Delivery Step :=
  { source := zoo "čl. 479 tač. 4, čl. 481 st. 1"
    scope := fun s => s.differs = true
    exceptions := defectExceptions
    deontic := .duty fun s c => s.noticeInTime = false → c = .noClaim }

/-- Čl. 538 st. 1, second limb, with čl. 262 st. 2: outside the economy the seller of a sale by sample is liable for
non-fulfilment, so the buyer may claim damages; no notice is asked. 'U drugim slučajevima' is the counterpart of 'kod ugovora u
privredi'. -/
def nonFulfilment : Norm Delivery Step :=
  { source := zoo "čl. 538 st. 1, čl. 262 st. 2"
    scope := fun s => s.saleBySample = true ∧ s.economy = false ∧ s.differs = true
    exceptions := [{ source := zoo "čl. 538 st. 2", holds := fun s => s.informationOnly = true }]
    deontic := .permission fun _ c => c = .claimDamages }

/-- A consumer buys cloth by a sample, the cloth visibly differs, and the consumer tells the seller after three weeks. -/
def witness : Delivery :=
  { saleBySample := true, economy := false, differs := true, informationOnly := false, insignificant := false,
    sellerKnew := false, forcedSale := false, visible := true, noticeInTime := false }

theorem defect_applies {n : Norm Delivery Step} (hn : n.exceptions = defectExceptions) (h : n.scope witness) :
    n.applies witness := by
  refine ⟨h, ?_⟩
  rw [hn]
  intro e he hs
  simp only [defectExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl <;> exact Bool.noConfusion hs

theorem nonFulfilment_applies : nonFulfilment.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he hs
  cases List.mem_singleton.1 he
  exact Bool.noConfusion hs

/-- Side by side the two provisions do collide: this is what the candidate saw. -/
theorem literal_collision : Collide nonFulfilment materialDefect witness :=
  ⟨nonFulfilment_applies, defect_applies rfl rfl, .claimDamages, rfl, fun h => Step.noConfusion (h rfl)⟩

/-- Čl. 538 st. 1 governs only sales by sample outside the economy, čl. 479 tač. 4 every difference from a sample: *lex
specialis* within one act. -/
theorem settled : Settled nonFulfilment materialDefect :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.2, { witness with economy := true }, rfl, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict nonFulfilment materialDefect :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Čl. 479 tač. 4 keeps its case: in the economy it governs, as čl. 538 st. 1, first limb, says, and the second limb does not. -/
theorem economy_left_to_479 (s : Delivery) (h : s.economy = true) : ¬ nonFulfilment.applies s :=
  fun ha => Bool.noConfusion (h.symm.trans ha.1.2.1)

/-! ## The reading not taken -/

/-- Čl. 481 st. 1 compared alone, with 'vidljiv' as a condition of the norm. -/
def noticeRuleAlone : Norm Delivery Step :=
  { materialDefect with source := zoo "čl. 481 st. 1", scope := fun s => s.differs = true ∧ s.visible = true }

/-- Then the conditions would cross (čl. 538 also covers hidden differences) and nothing would order the two. -/
theorem conflict_if_notice_rule_alone : GenuineConflict nonFulfilment noticeRuleAlone :=
  ⟨witness, ⟨nonFulfilment_applies, defect_applies rfl ⟨rfl, rfl⟩, .claimDamages, rfl, fun h => Step.noConfusion (h rfl)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with visible := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := { witness with economy := true }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3360
