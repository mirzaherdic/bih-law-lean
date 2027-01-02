import BihLaw.Defeasible

/-!
# BIH-4342: funeral costs of a war invalid who also held a war honour (HNK Zakon o dopunskim pravima branilaca čl. 31 st. 1 vs st. 2)

Formalized in MH-3749. The law: Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23 (applied in `corpus/`).
* čl. 30 st. 1: on the death of a war invalid, a holder of war honours, a close relative of a fallen veteran who received the family disability
  benefit, a fallen veteran's child of at most 40, or an unemployed demobilised veteran, 'član porodice koji sahrani umrlog ima pravo na naknadu troškova
  sahrane/dženaze u visini jedne prosječne neto plate'. One payment for one death.
* čl. 31 st. 1: 'Novčana sredstva za pokrivanje troškova sahrane/dženaze umrlog člana porodice poginulog šehida/branioca korisnika porodične invalidnine, kao i
  u slučaju smrti djeteta poginulog branioca … i dobitnika ratnih priznanja i odlikovanja osiguravaju se u Budžetu Kantona.'
* čl. 31 st. 2: '… umrlog ratnog vojnog invalida i nezaposlenog demobilisanog branioca, osiguravaju se u Budžetu jedinica lokalne samouprave.'
* čl. 31 st. 3: the right lapses one year after the death. Čl. 3 st. 1 tač. 4: only if the right cannot be or was not obtained in full on another ground.
* čl. 44 st. 2, 4: the budget decides where the request goes and who rules on it (Ministry, or municipal service).

**The reading the result turns on.** `assigns`: the two paragraphs divide the payments of čl. 30 between two budgets, so each says which budget bears the
payment. For it: together they go through the list of čl. 30 once; neither says 'dio'; čl. 44 makes the budget the test of who decides. `plansOnly`: each only
has its budget hold money for its groups; then both may hold it, the family is paid once by either, and nothing collides (`compatible_if_plansOnly`). For
it: 'osiguravaju se', and čl. 3 st. 1 tač. 4, which itself keeps a second payment out. No words decide.

The Ministry's rulebook (8/18, 12/22) čl. 8 st. 1 repeats st. 1 for every holder of honours and says nothing of those who were invalids too.

**Priority.** One act; the conditions cross, so nothing settles the pair.
-/

namespace BihLaw.Findings.Bih4342

inductive Reading where
  /-- the paragraph says which budget bears the payment -/
  | assigns
  /-- the paragraph only has the budget hold money for its groups -/
  | plansOnly
  deriving DecidableEq, Repr

/-- A death for which the one payment of čl. 30 st. 1 is sought. -/
structure Death where
  invalid : Bool
  honour : Bool
  /-- unemployed demobilised veteran -/
  unemployedVeteran : Bool
  /-- close relative of a fallen veteran with the family disability benefit, or a fallen veteran's child of at most 40 -/
  fallenFamily : Bool
  /-- a relative buried the deceased and asked within a year (čl. 31 st. 3) -/
  timelyRequest : Bool
  /-- the costs were already met in full on another ground (čl. 3 st. 1 tač. 4) -/
  metOtherwise : Bool
  deriving Repr

inductive Bearer where
  | canton
  | municipality
  /-- part each -/
  | both
  deriving DecidableEq, Repr

/-- How the one payment is provided for. -/
structure Funding where
  cantonHolds : Bool
  municipalityHolds : Bool
  bearer : Bearer
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23", article }

/-- The conditions of the payment itself, common to both paragraphs. -/
def Death.Owed (d : Death) : Prop := d.timelyRequest = true ∧ d.metOtherwise = false

/-- Čl. 31 st. 1 (quoted above). Conditions: the payment is owed; the deceased held a war honour or was of a fallen veteran's family. -/
def cantonPays (r : Reading) : Norm Death Funding :=
  { source := src "čl. 31 st. 1"
    scope := fun d => d.Owed ∧ (d.honour = true ∨ d.fallenFamily = true)
    deontic := .duty fun _ f => f.cantonHolds = true ∧ (r = .assigns → f.bearer = .canton) }

/-- Čl. 31 st. 2 (quoted above). Conditions: the payment is owed; the deceased was a war invalid or an unemployed demobilised veteran. -/
def municipalityPays (r : Reading) : Norm Death Funding :=
  { source := src "čl. 31 st. 2"
    scope := fun d => d.Owed ∧ (d.invalid = true ∨ d.unemployedVeteran = true)
    deontic := .duty fun _ f => f.municipalityHolds = true ∧ (r = .assigns → f.bearer = .municipality) }

/-- Neither paragraph is the narrower: many holders of honours are no invalids, and the reverse. -/
theorem not_special (r : Reading) :
    ¬ MoreSpecific (cantonPays r) (municipalityPays r) ∧ ¬ MoreSpecific (municipalityPays r) (cantonPays r) :=
  ⟨not_moreSpecific_of (t := ⟨false, true, false, false, true, false⟩) ⟨⟨rfl, rfl⟩, .inl rfl⟩
      (fun h => h.2.elim Bool.noConfusion Bool.noConfusion),
    not_moreSpecific_of (t := ⟨true, false, false, false, true, false⟩) ⟨⟨rfl, rfl⟩, .inl rfl⟩
      (fun h => h.2.elim Bool.noConfusion Bool.noConfusion)⟩

theorem unsettled (r : Reading) :
    ¬ Settled (cantonPays r) (municipalityPays r) ∧ ¬ Settled (municipalityPays r) (cantonPays r) :=
  unsettled_within_act_of_incomparable rfl (not_special r).1 (not_special r).2 (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Wherever both paragraphs govern, they collide if they assign the payment. -/
theorem always_collides (d : Death) (h1 : (cantonPays .assigns).scope d) (h2 : (municipalityPays .assigns).scope d) :
    GenuineConflictAt (cantonPays .assigns) (municipalityPays .assigns) d :=
  ⟨⟨Norm.applies_of_no_exceptions rfl h1, Norm.applies_of_no_exceptions rfl h2,
      fun _ ⟨⟨_, c⟩, ⟨_, m⟩⟩ => Bearer.noConfusion ((c rfl).symm.trans (m rfl))⟩, unsettled _⟩

/-- The witness in words: a war invalid who also held a war honour dies; the relative who buried them asks in time for the one payment of čl. 30.
St. 1 puts it on the canton's budget, st. 2 on the municipality's; not even a half from each meets both. -/
theorem conflict : GenuineConflict (cantonPays .assigns) (municipalityPays .assigns) :=
  ⟨⟨true, true, false, false, true, false⟩, always_collides _ ⟨⟨rfl, rfl⟩, .inl rfl⟩ ⟨⟨rfl, rfl⟩, .inl rfl⟩⟩

/-- The same for an unemployed demobilised veteran with a war honour who was no invalid. -/
theorem conflict_unemployed : GenuineConflict (cantonPays .assigns) (municipalityPays .assigns) :=
  ⟨⟨false, true, true, false, true, false⟩, always_collides _ ⟨⟨rfl, rfl⟩, .inl rfl⟩ ⟨⟨rfl, rfl⟩, .inr rfl⟩⟩

/-! ## Controls -/

/-- The other reading: both budgets hold the money and one of them pays. Nothing collides. -/
theorem compatible_if_plansOnly (d : Death) : ¬ Collide (cantonPays .plansOnly) (municipalityPays .plansOnly) d :=
  fun ⟨_, _, h⟩ => h ⟨true, true, .canton⟩ ⟨⟨rfl, fun e => Reading.noConfusion e⟩, ⟨rfl, fun e => Reading.noConfusion e⟩⟩

/-- Costs already met on another ground: no payment is owed, and nothing collides on either reading. -/
theorem no_collision_if_met (r : Reading) (d : Death) (h : d.metOtherwise = true) : ¬ Collide (cantonPays r) (municipalityPays r) d :=
  fun ⟨h1, _, _⟩ => Bool.noConfusion (h.symm.trans h1.1.1.2)

end BihLaw.Findings.Bih4342
