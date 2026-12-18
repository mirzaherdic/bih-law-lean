import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0467, cross-check (MH-582)

Second formalization, written without reading `BihLaw.Findings.Bih0467` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dobit (Službene novine Federacije BiH 15/16, 15/20):

* čl. 25 st. 1: "Ako se prilikom utvrđivanja osnovice poreza na dobit u poreznom bilansu iskaže porezni gubitak,
  tada se taj porezni gubitak, iskazan u poreznom bilansu, može koristiti za umanjenje porezne osnovice u budućim
  obračunskim periodima, a ne duže od pet godina." St. 3: a loss not used in the next five years can no longer
  be used; st. 4: a loss arisen outside the Federation "ne priznaje se".
* čl. 26 st. 2: "Prava i obaveze spojenih, pripojenih ili podijeljenih obveznika preuzimaju pravni sljednici iz
  porezno-pravnog odnosa."
* čl. 27 st. 2: "Ukoliko postoji kontinuitet u oporezivanju prilikom spajanja, pripajanja, podjele i promjene
  oblika pravnog lica, te obveznik nastavlja djelatnost, porezna obaveza se utvrđuje na način kao i da nije bilo
  statusne promjene." St. 3: continuity exists "ako pri prijenosu na pravnog sljednika isti nastavljaju voditi
  knjigovodstvene vrijednosti imovine i obaveza".
* čl. 42 st. 3 (group taxation) and čl. 30 st. 3 (liquidation) are the law's only other limits on losses; neither
  concerns mergers.

*Reading.* The right of čl. 25 st. 1 to use an unexpired tax loss of the Federation is a right "iz
porezno-pravnog odnosa" of the merged or absorbed taxpayer, which čl. 26 st. 2 passes to the successor; and where
there is continuity of taxation and the activity goes on, čl. 27 st. 2 determines the liability as if there had
been no status change, so the loss keeps reducing the base. Encoded as a permission of the successor to use the
merged or absorbed taxpayer's loss, under these conditions: a merger ("spajanje") or an absorption
("pripajanje"), continuity (book values carried over), activity continued, the loss arisen in the Federation and
not older than five years. These are the law's conditions read together; the permission is the law's, not one
paragraph's (the source cites čl. 26 st. 2 and čl. 27 st. 2).

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH 88/16, 11/17, 96/17,
94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26), čl. 50:

* st. 1: "Porezni obveznik - pravni sljednik spojenih poreznih obveznika ne može koristiti porezni gubitak
  poreznog obveznika koji je spojen kao umanjenje svoje buduće porezne osnovice."
* st. 2: "Porezni obveznik kojem se pripaja drugi porezni obveznik, ne može koristiti porezni gubitak pripojenog
  kao umanjenje svoje buduće porezne osnovice. Porezni gubitak obveznika kojem se pripaja drugi porezni obveznik
  može se koristiti kao umanjenje buduće porezne obaveze."
* st. 4 allows a change of form to keep the loss with continuity; st. 1 and 2 have no such condition.

*Reading.* St. 1 and 2 forbid the successor of a merger, and the absorbing taxpayer, to use the merged or
absorbed taxpayer's loss, with or without continuity. Two prohibitions (duties not to use), one per paragraph.

**Conduct.** Whether the successor uses the predecessor's tax loss to reduce its own future tax base.
-/

namespace BihLaw.Findings.Bih0467CrossCheck

open BihLaw

/-- The status changes of ZPDobit čl. 26 st. 1. -/
inductive Change where
  | merger
  | absorption
  | division
  | formChange
  deriving Repr, DecidableEq

/-- A successor taxpayer after a status change, and a tax loss of the predecessor. -/
structure Situation where
  change : Change
  /-- the successor carries over the book values of the assets and liabilities (čl. 27 st. 3) -/
  continuity : Bool
  /-- the activity goes on (čl. 27 st. 2 "obveznik nastavlja djelatnost") -/
  activityContinued : Bool
  /-- the predecessor's loss was shown in its tax balance (čl. 25 st. 1) -/
  lossShown : Bool
  /-- the loss is not older than five years (čl. 25 st. 1, 3) -/
  withinFiveYears : Bool
  /-- the loss arose in the Federation (čl. 25 st. 4) -/
  lossInFederation : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the successor uses the predecessor's loss to reduce its future tax base -/
  usesPredecessorLoss : Bool
  deriving Repr, DecidableEq

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, " ++
      "101/24, 43/25, 75/25, 39/26", article }

/-- The loss is one čl. 25 st. 1, 3 and 4 let its holder use. -/
def UsableLoss (s : Situation) : Prop :=
  s.lossShown = true ∧ s.withinFiveYears = true ∧ s.lossInFederation = true

/-- ZPDobit čl. 26 st. 2 and čl. 27 st. 2 (with čl. 25 st. 1): "Prava i obaveze spojenih, pripojenih …
obveznika preuzimaju pravni sljednici"; "Ukoliko postoji kontinuitet u oporezivanju prilikom spajanja,
pripajanja …, te obveznik nastavlja djelatnost, porezna obaveza se utvrđuje na način kao i da nije bilo
statusne promjene." Conditions: merger or absorption, continuity, activity continued, a usable loss.
Permission: the successor uses the predecessor's loss. -/
def lawSuccession : Norm Situation Conduct :=
  { source := zpd "čl. 26 st. 2; čl. 27 st. 2",
    scope := fun s => (s.change = .merger ∨ s.change = .absorption) ∧ s.continuity = true ∧
      s.activityContinued = true ∧ UsableLoss s,
    deontic := .permission fun _ c => c.usesPredecessorLoss = true }

/-- Pravilnik čl. 50 st. 1: "pravni sljednik spojenih poreznih obveznika ne može koristiti porezni gubitak
poreznog obveznika koji je spojen". Condition: a merger and a loss of the merged taxpayer. Duty: not to use
it. -/
def bylawMerger : Norm Situation Conduct :=
  { source := pravilnik "čl. 50 st. 1",
    scope := fun s => s.change = .merger ∧ s.lossShown = true,
    deontic := .duty fun _ c => c.usesPredecessorLoss = false }

/-- Pravilnik čl. 50 st. 2: "Porezni obveznik kojem se pripaja drugi porezni obveznik, ne može koristiti porezni
gubitak pripojenog". Condition: an absorption and a loss of the absorbed taxpayer. Duty: not to use it. -/
def bylawAbsorption : Norm Situation Conduct :=
  { source := pravilnik "čl. 50 st. 2",
    scope := fun s => s.change = .absorption ∧ s.lossShown = true,
    deontic := .duty fun _ c => c.usesPredecessorLoss = false }

/-- A merger with continuity, the activity continued, and an unexpired loss of the Federation. -/
def witnessMerger : Situation :=
  { change := .merger, continuity := true, activityContinued := true, lossShown := true,
    withinFiveYears := true, lossInFederation := true }

def witnessAbsorption : Situation := { witnessMerger with change := .absorption }

theorem clash_merger (s : Situation) : Deontic.Clash lawSuccession.deontic bylawMerger.deontic s :=
  ⟨⟨true⟩, rfl, Bool.noConfusion⟩

theorem clash_absorption (s : Situation) :
    Deontic.Clash lawSuccession.deontic bylawAbsorption.deontic s :=
  ⟨⟨true⟩, rfl, Bool.noConfusion⟩

theorem unsettled_merger :
    ¬ Settled lawSuccession bylawMerger ∧ ¬ Settled bylawMerger lawSuccession :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem unsettled_absorption :
    ¬ Settled lawSuccession bylawAbsorption ∧ ¬ Settled bylawAbsorption lawSuccession :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: two taxpayers merge into a new one, which carries over their book values (continuity, čl. 27
st. 3) and goes on with the activity; one of them has a loss of the Federation shown two years before. Under
ZPDobit čl. 26 st. 2 and čl. 27 st. 2 the successor takes over the right to use it and its liability is
determined as if there had been no merger; Pravilnik čl. 50 st. 1 forbids it to use the loss. Bylaw against law:
genuine. -/
theorem conflict : GenuineConflict lawSuccession bylawMerger :=
  ⟨witnessMerger,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash_merger witnessMerger⟩,
    unsettled_merger⟩

/-- The same for an absorption: Pravilnik čl. 50 st. 2 forbids the absorbing taxpayer to use the absorbed
taxpayer's loss, which ZPDobit čl. 26 st. 2 and čl. 27 st. 2 pass to it. -/
theorem conflict_absorption : GenuineConflict lawSuccession bylawAbsorption :=
  ⟨witnessAbsorption,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash_absorption witnessAbsorption⟩,
    unsettled_absorption⟩

/-- Control: without continuity (book values not carried over) čl. 27 st. 2 does not apply and the law's
permission, as encoded, does not reach the case; no collision. -/
theorem no_collision_without_continuity :
    ¬ Collide lawSuccession bylawMerger { witnessMerger with continuity := false } := by
  intro ⟨⟨⟨_, h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

/-- Control: a loss older than five years is lost under čl. 25 st. 3; no collision. -/
theorem no_collision_expired :
    ¬ Collide lawSuccession bylawMerger { witnessMerger with withinFiveYears := false } := by
  intro ⟨⟨⟨_, _, _, _, h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0467CrossCheck
