import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2864: compensation for a slaughtered animal whose meat is still usable: the full market price (FBiH Zakon o veterinarstvu čl. 46 st. 1), or less the usable part (state law čl. 47 st. 1)

Formalized in MH-2016 from Službene novine Federacije BiH 46/00 and Službeni glasnik BiH 34/02.

Modelling choices.
* **One decision.** The competent body of the entity decides on the amount under both laws (FBiH čl. 46 st. 3: the cantonal ministry; state čl. 47 st. 4). The conduct is the amount it awards.
* **'Tržišna cijena na dan izvršenja mjere' and 'tržišna vrijednost'** are read as one figure. A difference between them would be another conflict, not this one.
* **The doubt: compensation or loss.** FBiH čl. 46 st. 1 fixes the amount ('u visini tržišne cijene') and st. 2 has the commission value the animal, not the loss. But st. 3 and čl. 47 call the same right 'naknada
  štete'. If both laws meant the loss only, and the meat left with the keeper counted as value received, nothing would collide (`no_collision_if_both_mean_the_loss`).
* **Priority**: two legal orders. State čl. 102 repeals other laws; čl. 98 st. 2 concerns bylaws; čl. 99 orders the entities to bring 46/00 into line within a year. That order is addressed to those who make
  the law and is no clause by which 46/00 gives way.
-/

namespace BihLaw.Findings.Bih2864

open BihLaw BihLaw.Patterns

/-- An animal killed or slaughtered in the control of an infectious disease. -/
structure Case where
  /-- Killed or slaughtered on an order under FBiH čl. 45, a measure against an infectious disease (state čl. 46 st. 1). -/
  onOrder : Bool
  /-- The disease is on list A or is a 'naročito opasna zarazna bolest' or zoonosis (state čl. 46 st. 1, 3). -/
  listAOrSpeciallyDangerous : Bool
  /-- Reported at once, and the animal handled as čl. 36 asks (FBiH čl. 47 tač. 1; state čl. 46 st. 1 tač. a). -/
  reportedAtOnce : Bool
  /-- Compulsory vaccination and tests done and the other measures taken (FBiH čl. 47 tač. 2; state čl. 46 st. 1 tač. b, c). -/
  measuresTaken : Bool
  /-- The disease appeared at import or in quarantine (FBiH čl. 47 tač. 5; state čl. 46 st. 2). -/
  atImport : Bool
  /-- Another ground of FBiH čl. 47: tač. 3 (moved into or out of an endangered area), 4 (unlawful trade), 6 (forbidden pasture), 7 (bees). -/
  otherGroundOfLoss : Bool
  /-- Market price of the animal on the day of the measure, in fening. -/
  price : Nat
  /-- Value of what is still usable, in fening. -/
  usable : Nat
  /-- The usable part stays with the keeper. Neither law speaks of it. -/
  keptByKeeper : Bool
  deriving Repr

def fbihLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu"
    gazette := "Službene novine Federacije BiH 46/00", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 34/02", article }

/-- FBiH čl. 47: 'Držalac životinje, odnosno vlasnik predmeta nema pravo na naknadu štete iz člana 46. stav 1. ovog zakona ako: …' (seven grounds). -/
def lossOfRight : Exception Case :=
  { source := fbihLaw "čl. 47"
    holds := fun s => s.reportedAtOnce = false ∨ s.measuresTaken = false ∨ s.atImport = true ∨ s.otherGroundOfLoss = true }

/-- FBiH čl. 46 st. 1: 'Za životinju koja je ubijena, eutanazirana, zaklana … zbog provedene naređene mjere, … iz člana 45. ovog zakona, držalac životinje … ima pravo na naknadu u visini tržišne
cijene na dan izvršenja mjere.' In force on the eighth day after 2. 11. 2000 (čl. 154). -/
def fullPrice : Norm Case (Qty .fening) :=
  { source := fbihLaw "čl. 46 st. 1"
    enacted := 20001110
    scope := fun s => s.onOrder = true
    exceptions := [lossOfRight]
    deontic := exactly fun s => ⟨s.price⟩ }

/-- State čl. 46 st. 2: 'Nadoknade iz stava 1. ne isplaćuju se ako se bolest pojavila tokom uvoza životinje ili tokom propisanih ispitivanja životinje u međunarodnoj trgovini (karantin).' -/
def importOrQuarantine : Exception Case :=
  { source := stateLaw "čl. 46 st. 2", holds := fun s => s.atImport = true }

/-- State čl. 47 st. 1: 'Nadoknada iz člana 46. stav 1. određuje se prema tržišnoj vrijednosti životinje … Ako je ubijena, odnosno zaklana životinja … u cijelosti ili djelimično još upotrebljiva, nadoknada se
smanjuje za vrijednost još upotrebljivog dijela.' The conditions are those of čl. 46 st. 1. In force on the eighth day after 22. 11. 2002 (čl. 103). -/
def lessUsable : Norm Case (Qty .fening) :=
  { source := stateLaw "čl. 47 st. 1"
    enacted := 20021130
    scope := fun s => s.onOrder = true ∧ s.listAOrSpeciallyDangerous = true ∧ s.reportedAtOnce = true ∧ s.measuresTaken = true
    exceptions := [importOrQuarantine]
    deontic := exactly fun s => ⟨s.price - s.usable⟩ }

/-- Both laws give the right to compensation. -/
def Entitled (s : Case) : Prop :=
  s.onOrder = true ∧ s.listAOrSpeciallyDangerous = true ∧ s.reportedAtOnce = true ∧ s.measuresTaken = true ∧
    s.atImport = false ∧ s.otherGroundOfLoss = false

theorem fullPrice_applies {s : Case} (h : Entitled s) : fullPrice.applies s := by
  obtain ⟨ho, _, hr, hm, hi, hg⟩ := h
  refine ⟨ho, fun e he hs => ?_⟩
  cases List.mem_singleton.mp he
  simp [lossOfRight, hr, hm, hi, hg] at hs

theorem lessUsable_applies {s : Case} (h : Entitled s) : lessUsable.applies s := by
  obtain ⟨ho, hl, hr, hm, hi, _⟩ := h
  refine ⟨⟨ho, hl, hr, hm⟩, fun e he hs => ?_⟩
  cases List.mem_singleton.mp he
  simp [importOrQuarantine, hi] at hs

/-- Wherever both laws give compensation and something of value is still usable, the two amounts differ. -/
theorem collide_of_usable {s : Case} (h : Entitled s) (hp : 0 < s.price) (hu : 0 < s.usable) :
    Collide fullPrice lessUsable s :=
  ⟨fullPrice_applies h, lessUsable_applies h,
    clash_exactly (Qty.ne_of_val_ne (show s.price ≠ s.price - s.usable by omega))⟩

/-- A cow worth 3.000 KM, slaughtered on order because of a list A disease; the meat, worth 1.000 KM, may be used and stays with the keeper. -/
def witness : Case :=
  { onOrder := true, listAOrSpeciallyDangerous := true, reportedAtOnce := true, measuresTaken := true, atImport := false
    otherGroundOfLoss := false, price := 300000, usable := 100000, keptByKeeper := true }

theorem unsettled : ¬ Settled fullPrice lessUsable ∧ ¬ Settled lessUsable fullPrice :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- **BIH-2864.** Witness: the keeper reported the disease at once and did all that was asked; the cow, worth 3.000 KM, is slaughtered on order and meat worth 1.000 KM may be used. The FBiH law
gives 3.000 KM (čl. 46 st. 1: slaughtered on an order under čl. 45, no ground of čl. 47), the state law 2.000 KM (čl. 47 st. 1: a list A disease, the conditions of čl. 46 st. 1 met). -/
theorem conflict : GenuineConflict fullPrice lessUsable :=
  ⟨witness, collide_of_usable ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩ (by decide) (by decide), unsettled⟩

/-! ## Controls -/

/-- Nothing collides where nothing is usable. -/
theorem no_collision_if_unusable (s : Case) (h : s.usable = 0) : ¬ Collide fullPrice lessUsable s :=
  fun hc => hc.2.2 ⟨s.price⟩ ⟨rfl, by simp [h]⟩

/-- What the keeper has received besides the money, if kept meat counts. -/
def Case.kept (s : Case) : Nat := if s.keptByKeeper then s.usable else 0

/-- The reading not taken: each law makes good the loss, and what stays with the keeper counts as received. -/
def fbihLoss : Norm Case (Qty .fening) :=
  { fullPrice with deontic := .duty fun s c => c.val + s.kept = s.price }

def stateLoss : Norm Case (Qty .fening) :=
  { lessUsable with deontic := exactly fun s => ⟨s.price - s.kept⟩ }

/-- So read, the two agree, if the usable part is worth no more than the animal. -/
theorem no_collision_if_both_mean_the_loss (s : Case) (h : s.usable ≤ s.price) : ¬ Collide fbihLoss stateLoss s := by
  intro hc
  have hk : s.kept ≤ s.price := by
    unfold Case.kept
    split <;> omega
  exact hc.2.2 ⟨s.price - s.kept⟩ ⟨Nat.sub_add_cancel hk, rfl⟩

/-- If only the FBiH law is read so, the two still collide where the usable part does not stay with the keeper: the state law makes no such difference. -/
theorem conflict_if_only_fbih_means_the_loss : GenuineConflict fbihLoss lessUsable := by
  refine ⟨{ witness with keptByKeeper := false },
    ⟨fullPrice_applies (s := { witness with keptByKeeper := false }) ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
      lessUsable_applies (s := { witness with keptByKeeper := false }) ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨(h₁ : c.val + 0 = 300000), (h₂ : c = ⟨300000 - 100000⟩)⟩
  rw [h₂] at h₁
  exact absurd h₁ (by decide)

end BihLaw.Findings.Bih2864
