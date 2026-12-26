import BihLaw.Defeasible

/-!
# BIH-3139: a foreigner with permanent residence in the Brčko Distrikt: naturalisation in Republika Srpska closed (Zakon o državljanstvu RS čl. 11 st. 1 tač. b, čl. 12 st. 1 tač. v) vs a choice of either entity citizenship (Zakon o državljanstvu BiH čl. 30 st. 3)

Formalized in MH-2166 after its FBiH twin BIH-2330. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14).

* SL čl. 30 st. 3: 'Lica sa prebivalištem u Brčko Distriktu Bosne i Hercegovine koja stiču državljanstvo BiH naturalizacijom, biraju svoje entitetsko državljanstvo.' A
  foreigner with permanent residence has a 'prebivalište' (state Zakon o strancima čl. 100 st. 2).
* SL čl. 9 st. 1 tač. b, čl. 10 tač. c: permanent residence 'na teritoriji Bosne i Hercegovine', no entity named. SL čl. 31 st. 2: the authorities of the entities decide under
  čl. 9 and 10.
* RL čl. 11 st. 1: 'Strani državljanin … može steći državljanstvo prirođenjem ako ispunjava sljedeće uslove: … b) da ima odobren stalni boravak na teritoriji Republike Srpske
  najmanje tri godine prije podnošenja zahtjeva'. Čl. 12 st. 1: the spouse of a citizen of Republika Srpska 'v) da ima odobren stalni boravak na teritoriji Republike Srpske'.

**Is Brčko 'teritorija Republike Srpske'?** Amendment I to the Constitution of BiH calls the territory of the Distrikt a 'zajednička svojina (kondominij) entiteta' and the Distrikt a unit
of local self-government. RL itself sets the two apart: čl. 30 governs persons with residence 'u Brčko Distriktu', čl. 29 st. 2 a person 'sa prebivalištem u Republici Srpskoj' who is
entered in the registers of the Distrikt. The reading not taken is the control `no_collision_if_brcko_is_rs`.

**Who 'acquires by naturalisation'?** The words name no ground. The narrow reading, only those naturalised for special benefit by the Council of Ministers (SL čl. 15, 31 st. 3; RL čl. 17),
who as citizens of BiH without a declared entity citizenship can then choose under RL čl. 30 st. 2, is the control `no_collision_if_only_special_benefit`. It would leave a
foreigner in the Distrikt who meets čl. 9 or 10 without any authority to grant what those articles offer.

**When is the choice made?** If only after naturalisation, by one who already is a citizen of BiH (the Brčko law 32/09 čl. 7 says 'stekne'), it would run under RL čl. 30 st. 2 and no foreigner
would fall under both norms. Not taken: SL čl. 30 st. 3 says 'stiču', a citizen without an entity citizenship already has the choice by st. 2, and since both entity laws ask for
residence in the entity, a foreigner living in the Distrikt would never reach that later choice by čl. 9 or 10.

**Priority.** Different legal orders. SL čl. 1 st. 2 asks entity laws to agree with it: it names what RL must be and does not say that a rule of RL gives way in a given case, so no `yields` is set.
-/

namespace BihLaw.Findings.Bih3139

open BihLaw

inductive Place where
  | federation
  | republikaSrpska
  | brcko
  deriving DecidableEq, Repr

/-- The ground on which the foreigner seeks citizenship. -/
inductive Ground where
  /-- SL čl. 9, RL čl. 11. -/
  | ordinary
  /-- Spouse of a citizen of Republika Srpska: SL čl. 10, RL čl. 12. -/
  | spouse
  /-- Special benefit: SL čl. 15, RL čl. 17. -/
  | specialBenefit
  deriving DecidableEq, Repr

/-- A foreigner with approved permanent residence who has applied for citizenship. -/
structure Applicant where
  ground : Ground
  /-- Where the permanent residence is, and has been for `years`. -/
  residence : Place
  /-- Full years of approved permanent residence before the application. -/
  years : Nat
  /-- The competent authority has found every other condition of both laws met (age, language, security, income, earlier citizenship, guarantee, length of the
  marriage, …), and no ground of SL čl. 9 st. 2 or RL čl. 11 st. 2 against it. A finding made in the case, not a reading of those terms. -/
  sharedConditionsFound : Bool
  deriving Repr

/-- Whether the applicant acquires the citizenship of Republika Srpska (and with it that of BiH). -/
inductive Outcome where
  | acquiresRs
  | doesNot
  deriving DecidableEq, Repr

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-- The conditions of the state law for the applicant's ground: three years of permanent residence for the ordinary one (čl. 9 st. 1 tač. b); permanent residence for a
spouse (čl. 10 tač. c), which every applicant of this type has; and the shared conditions. -/
def Applicant.meetsStateLaw (s : Applicant) : Prop :=
  (s.ground = .ordinary → 3 ≤ s.years) ∧ s.sharedConditionsFound = true

/-- SL čl. 30 st. 3 (quoted above). Conditions: residence in the Distrikt; acquires citizenship of BiH by naturalisation, that is, meets the state law's conditions.
Allowed: choosing the citizenship of Republika Srpska. -/
def choiceNorm : Norm Applicant Outcome :=
  { source := stateSource "čl. 30 st. 3"
    scope := fun s => s.residence = .brcko ∧ s.meetsStateLaw
    deontic := .permission fun _ c => c = .acquiresRs }

/-- RL čl. 11 st. 1 tač. b, with `inRs` the reading of 'na teritoriji Republike Srpske'. Condition: a foreigner who applies on the ordinary ground. Compliant: the
citizenship is acquired only with three years of permanent residence there. -/
def ordinaryRule (inRs : Place → Prop) : Norm Applicant Outcome :=
  { source := rsSource "čl. 11 st. 1 tač. b"
    scope := fun s => s.ground = .ordinary
    deontic := .duty fun s c => c = .acquiresRs → 3 ≤ s.years ∧ inRs s.residence }

/-- RL čl. 12 st. 1 tač. v: permanent residence there, for the spouse of a citizen of Republika Srpska. -/
def spouseRule (inRs : Place → Prop) : Norm Applicant Outcome :=
  { source := rsSource "čl. 12 st. 1 tač. v"
    scope := fun s => s.ground = .spouse
    deontic := .duty fun s c => c = .acquiresRs → inRs s.residence }

/-- The reading taken: the Distrikt is not the territory of Republika Srpska (RL čl. 29, 30). -/
def rsOnly (p : Place) : Prop := p = .republikaSrpska

def ordinaryNorm : Norm Applicant Outcome := ordinaryRule rsOnly
def spouseNorm : Norm Applicant Outcome := spouseRule rsOnly

def witness : Applicant := { ground := .ordinary, residence := .brcko, years := 5, sharedConditionsFound := true }

/-- The witness in words: a trader from abroad has had permanent residence in Brčko for five years; every other condition is found met. The state law lets the trader
choose the citizenship of Republika Srpska; the RS law refuses it, because the residence is not in Republika Srpska. -/
theorem conflict : GenuineConflict choiceNorm ordinaryNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => by decide, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      .acquiresRs, rfl, fun h => Place.noConfusion (h rfl).2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same for a foreigner living in Brčko who has been married to a citizen of Republika Srpska for five years or more. -/
theorem conflict_spouse : GenuineConflict choiceNorm spouseNorm :=
  ⟨{ witness with ground := .spouse, years := 1 },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Ground.noConfusion h, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      .acquiresRs, rfl, fun h => Place.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control, the reading not taken: if the Distrikt, held by both entities, counted as territory of Republika Srpska, nothing would collide. -/
theorem no_collision_if_brcko_is_rs (s : Applicant) :
    ¬ Collide choiceNorm (ordinaryRule fun p => p = .republikaSrpska ∨ p = .brcko) s ∧
    ¬ Collide choiceNorm (spouseRule fun p => p = .republikaSrpska ∨ p = .brcko) s := by
  constructor
  · intro ⟨ha, hb, _, _, hn⟩
    exact hn fun _ => ⟨ha.1.2.1 hb.1, Or.inr ha.1.1⟩
  · intro ⟨ha, _, _, _, hn⟩
    exact hn fun _ => Or.inr ha.1.1

/-- Control, the narrow reading of 'stiču … naturalizacijom': if only persons naturalised for special benefit could choose, no one would fall under both. -/
theorem no_collision_if_only_special_benefit (s : Applicant) :
    let narrow := { choiceNorm with scope := fun s => s.residence = .brcko ∧ s.meetsStateLaw ∧ s.ground = .specialBenefit }
    ¬ Collide narrow ordinaryNorm s ∧ ¬ Collide narrow spouseNorm s := by
  constructor <;>
  · intro ⟨ha, hb, _⟩
    exact Ground.noConfusion (ha.1.2.2.symm.trans hb.1)

end BihLaw.Findings.Bih3139
