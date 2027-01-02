import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2869: a consignment the veterinary inspector at the border has cleared, without a decision of the Federal Ministry: its import is allowed (state Zakon o veterinarstvu u BiH čl. 24 st. 4, čl. 87 tač. 1) vs not allowed (FBiH Zakon o veterinarstvu čl. 67 st. 1)

Formalized in MH-2017. Acts as in BIH-2867: "ZVS" 34/02, "ZVF" 46/00.

* ZVS čl. 24 st. 4: 'Uvoz i tranzit životinja, prehrambenih proizvoda, … dozvoljava se nakon prethodnog veterinarskog pregleda na
  granici, odlukom kojom se, za svaki slučaj posebno, ustanovljava da, s obzirom na propisane uslove, nema veterinarskih smetnji za
  njihov uvoz i tranzit.' Čl. 87 tač. 1: the inspector at the border crossing has the right and the duty 'nakon prethodnog veterinarskog
  pregleda pošiljke i prateće dokumentacije, odobriti uvoz i tranzit … odlukom kojom za svaki slučaj posebno ustanovljava da, na osnovu
  propisanih uslova, nema veterinarskih smetnji'. Čl. 83 st. 3: control in international trade is the Office's.
* ZVF čl. 67 st. 1: such consignments 'mogu se uvoziti i provoziti na osnovu rješenja Federalnog ministarstva kojim se utvrđuje da ne
  postoje veterinarsko-zdravstvene smetnje za uvoz i provoz tih pošiljki'. Importing without it is an offence (čl. 144 st. 1 tač. 21).

**What collides.** As in BIH-2867: two bans would add up, and an importer could obtain both decisions. But ZVS says by which decision the
import is allowed ('dozvoljava se … odlukom') and has the inspector allow it ('odobriti'). Where it wants a further consent it says so:
čl. 24 st. 6, for foreign wild species, 'saglasnost nadležnog ministarstva'. So the decision at the border is enough for the rest, and ZVF
forbids the import while the Ministry has not decided. An inference from the structure of čl. 24. ZVF 'mogu se uvoziti … na osnovu
rješenja' is read as a ban without the decision, which čl. 144 st. 1 tač. 21 confirms.

**Objection.** The decision is made 'na osnovu propisanih uslova'. Those are prescribed by the Council of Ministers (čl. 24 st. 8), so they
are not the entity law's; if they took in the Ministry's decision, nothing would collide (`no_collision_if_condition_included`).

**Not part of the proof.** Who examines at the border: ZVF čl. 62 st. 2 names the federal border inspector; the FBiH Zakon o inspekcijama
(73/14) čl. 175 keeps that control in the Federation only until state inspection is set up. It does not touch the Ministry's decision.

**Priority**: as in BIH-2867. ZVS čl. 99 is an order to the legislator, no clause on which norm applies; two legal orders. Foreign trade is a
matter of the institutions of BiH (Ustav BiH čl. III st. 1 tač. b): that speaks for the state norm and does not reconcile the two.
-/

namespace BihLaw.Findings.Bih2869

open BihLaw

/-- A consignment to be imported over a border crossing in the Federation. -/
structure Consignment where
  /-- A kind both laws list: animals, food and other products of animal origin, raw materials, feed (ZVS čl. 24 st. 4; ZVF čl. 67 st. 1). -/
  listedKind : Bool
  /-- Examined at the border before the decision (ZVS čl. 24 st. 4, čl. 87 tač. 1). -/
  examinedAtBorder : Bool
  /-- The inspector's decision for this consignment that, on the prescribed conditions, nothing stands against the import. -/
  borderDecision : Bool
  /-- 'strane vrste životinja koje slobodno žive' (ZVS čl. 24 st. 6) -/
  foreignWildSpecies : Bool
  /-- The competent ministry's consent for them (ZVS čl. 24 st. 6). -/
  wildSpeciesConsent : Bool
  /-- Food, raw materials, products, feed: from a facility registered in the EU and with the Office, or allowed by it (ZVS čl. 26 st. 1, 2);
  true for live animals, to which that rule does not speak. -/
  facilityInOrder : Bool
  /-- The Council of Ministers has restricted or banned this trade (ZVS čl. 21 st. 1). -/
  tradeBan : Bool
  /-- The Federal Ministry's decision that nothing stands against the import (ZVF čl. 67 st. 1). -/
  federalDecision : Bool
  deriving DecidableEq, Repr

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 34/02", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu",
    gazette := "Službene novine Federacije BiH 46/00", article }

/-- What the state law itself asks for beside the decision: čl. 24 st. 6, čl. 26 st. 1 and 2, čl. 21 st. 1. -/
def stateExceptions : List (Exception Consignment) :=
  [{ source := stateSrc "čl. 24 st. 6", holds := fun c => c.foreignWildSpecies = true ∧ c.wildSpeciesConsent = false },
   { source := stateSrc "čl. 26 st. 1, 2", holds := fun c => c.facilityInOrder = false },
   { source := stateSrc "čl. 21 st. 1", holds := fun c => c.tradeBan = true }]

/-- ZVS čl. 24 st. 4, first sentence, with čl. 87 tač. 1 (quoted above). Conduct: whether the consignment is imported.

Conditions encoded: a listed kind, the examination, the decision. Exceptions: `stateExceptions`. Allowed: the import. -/
def stateAllowed : Norm Consignment Bool :=
  { source := stateSrc "čl. 24 st. 4, čl. 87 st. 1 tač. 1"
    enacted := 20021130
    scope := fun c => c.listedKind = true ∧ c.examinedAtBorder = true ∧ c.borderDecision = true
    exceptions := stateExceptions
    deontic := .permission fun _ imported => imported = true }

/-- ZVF čl. 67 st. 1 (quoted above). Condition encoded: a listed kind. Compliant: no import without the Ministry's decision. -/
def fbihOnlyWithDecision : Norm Consignment Bool :=
  { source := fbihSrc "čl. 67 st. 1"
    enacted := 20001110
    scope := fun c => c.listedKind = true
    deontic := .duty fun c imported => imported = true → c.federalDecision = true }

/-- Fresh meat from a registered facility, examined and cleared at the border; the Federal Ministry has not decided. -/
def witness : Consignment :=
  { listedKind := true, examinedAtBorder := true, borderDecision := true, foreignWildSpecies := false, wildSpeciesConsent := false,
    facilityInOrder := true, tradeBan := false, federalDecision := false }

theorem collision : Collide stateAllowed fbihOnlyWithDecision witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, true, rfl, ?_⟩
  · simp [stateAllowed, stateExceptions, witness]
  · intro h
    exact Bool.noConfusion (h rfl)

/-- A lorry of fresh meat from a registered facility comes to a crossing in the Federation. The inspector examines it and decides that no
veterinary obstacle stands against the import; the importer has no decision of the Federal Ministry. The state law allows the import,
the federal law forbids it. -/
theorem conflict : GenuineConflict stateAllowed fbihOnlyWithDecision :=
  ⟨witness, collision, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with the Ministry's decision too, nothing collides. -/
theorem no_collision_with_both (c : Consignment) (h : c.federalDecision = true) : ¬ Collide stateAllowed fbihOnlyWithDecision c :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: a consignment the inspector has not cleared may not be imported by either law. -/
theorem no_collision_uncleared (c : Consignment) (h : c.borderDecision = false) : ¬ Collide stateAllowed fbihOnlyWithDecision c :=
  fun ⟨⟨hs, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hs.2.2)

/-- The reading not followed: čl. 24 st. 4 only forbids the import without the inspector's decision. -/
def stateOnlyCondition : Norm Consignment Bool :=
  { stateAllowed with
    scope := fun c => c.listedKind = true
    exceptions := []
    deontic := .duty fun c imported => imported = true → c.borderDecision = true }

/-- On that reading the two conditions add up. -/
theorem no_collision_if_only_condition (c : Consignment) : ¬ Collide stateOnlyCondition fbihOnlyWithDecision c :=
  fun ⟨_, _, h⟩ => h false ⟨fun e => Bool.noConfusion e, fun e => Bool.noConfusion e⟩

/-- The other reading not followed: the 'propisani uslovi' include the Federal Ministry's decision. -/
def stateConditionIncluded : Norm Consignment Bool :=
  { stateAllowed with
    scope := fun c => c.listedKind = true ∧ c.examinedAtBorder = true ∧ c.borderDecision = true ∧ c.federalDecision = true }

theorem no_collision_if_condition_included (c : Consignment) : ¬ Collide stateConditionIncluded fbihOnlyWithDecision c :=
  fun ⟨⟨hs, _⟩, _, _, _, hn⟩ => hn fun _ => hs.2.2.2

end BihLaw.Findings.Bih2869
