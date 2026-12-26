import BihLaw.Defeasible

/-!
# BIH-2330: a foreigner with permanent residence in the Brčko Distrikt: naturalisation in the Federation closed (FBiH Zakon o državljanstvu čl. 8 st. 1 tač. b, čl. 9 tač. c) vs a choice of either entity citizenship (Zakon o državljanstvu BiH čl. 30 st. 3)

Formalized in MH-1759. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "CL": Zakon o
državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16).

* SL čl. 30 st. 3: 'Lica sa prebivalištem u Brčko Distriktu Bosne i Hercegovine koja stiču državljanstvo BiH naturalizacijom, biraju svoje
  entitetsko državljanstvo.' A foreigner with permanent residence has a 'prebivalište' (state Zakon o strancima čl. 100 st. 2).
* SL čl. 9 st. 1 tač. b, čl. 10 tač. c: permanent residence 'na teritoriji Bosne i Hercegovine', no entity named. SL čl. 31 st. 2: the authorities of
  the entities decide under čl. 9 and 10.
* CL čl. 8 st. 1: 'Stranac … može steći državljanstvo Federacije naturalizacijom ako ispunjava sljedeće uvjete: … b) da ima odobren stalni boravak
  na teritoriji Bosne i Hercegovine najmanje tri godine prije podnošenja zahtjeva, s tim da u momentu podnošenja zahtjeva ima stalni boravak na
  teritoriji Federacije'. Čl. 9 tač. c: the same last clause for the spouse of a citizen of the Federation.

**Is Brčko 'teritorija Federacije'?** Amendment I to the Constitution of BiH calls the territory of the Distrikt a 'zajednička svojina (kondominij)
entiteta' and the Distrikt a unit of local self-government. CL itself sets the two apart: čl. 28 st. 1 to 4 govern persons with residence 'u Brčko
Distriktu', st. 5 a person who 'ima prebivalište u Federaciji' and is entered in the registers of the Distrikt. The reading not taken is the control
`no_collision_if_brcko_is_federation`.

**Who 'acquires by naturalisation'?** The words name no ground. The narrow reading, only those naturalised for special benefit by the Council of
Ministers (SL čl. 15, 31 st. 3; CL čl. 14), who as citizens of BiH without a declared entity citizenship can then choose under CL čl. 28 st. 1, is the
control `no_collision_if_only_special_benefit`. It would leave a foreigner in the Distrikt who meets čl. 9 or 10 without any authority to grant what those articles offer.

**Priority.** Different legal orders. SL čl. 1 st. 2 asks entity laws to agree with it, and CL čl. 1 says it regulates 'u skladu sa' SL: both name what CL
must be, and neither says that a rule of CL gives way in a given case, so no `yields` is set.
-/

namespace BihLaw.Findings.Bih2330

inductive Place where
  | federation
  | republikaSrpska
  | brcko
  deriving DecidableEq, Repr

/-- The ground on which the foreigner seeks citizenship. -/
inductive Ground where
  /-- SL čl. 9, CL čl. 8. -/
  | ordinary
  /-- Spouse of a citizen of the Federation: SL čl. 10, CL čl. 9. -/
  | spouse
  /-- Special benefit for Bosnia and Herzegovina: SL čl. 15, CL čl. 14. -/
  | specialBenefit
  deriving DecidableEq, Repr

/-- A foreigner who has applied for citizenship. -/
structure Applicant where
  ground : Ground
  /-- Where the permanent residence is on the day of the application. -/
  residence : Place
  /-- Full years of approved permanent residence in BiH before the application. -/
  years : Nat
  /-- The competent authority has found every condition met that the two laws share (age, language, security, income, renunciation, guarantee,
  length of the marriage, …), and no ground of SL čl. 9 st. 2 or CL čl. 8 st. 2 against it. A finding made in the case, not a reading of those terms. -/
  sharedConditionsFound : Bool
  deriving Repr

/-- Whether the applicant acquires the citizenship of the Federation (and with it that of BiH). -/
inductive Outcome where
  | acquiresFederation
  | doesNot
  deriving DecidableEq, Repr

/-- State law on citizenship ("SL"). -/
def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

/-- FBiH law on citizenship ("CL"). -/
def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article := article }

/-- The conditions of the state law for the applicant's ground: three years of permanent residence for the ordinary one (čl. 9 st. 1 tač. b); permanent
residence for a spouse (čl. 10 tač. c), which every applicant of this type has; and the shared conditions. -/
def Applicant.meetsStateLaw (s : Applicant) : Prop :=
  (s.ground = .ordinary → 3 ≤ s.years) ∧ s.sharedConditionsFound = true

/-- SL čl. 30 st. 3 (quoted above). Conditions: residence in the Distrikt; acquires citizenship of BiH by naturalisation, that is, meets the state law's
conditions. Allowed: choosing the citizenship of the Federation. -/
def choiceNorm : Norm Applicant Outcome :=
  { source := stateSource "čl. 30 st. 3"
    scope := fun s => s.residence = .brcko ∧ s.meetsStateLaw
    deontic := .permission fun _ c => c = .acquiresFederation }

/-- CL čl. 8 st. 1 tač. b, with `inFederation` the reading of 'na teritoriji Federacije'. Condition: a foreigner who applies on the ordinary ground.
Compliant: the citizenship is acquired only with three years of permanent residence in BiH and permanent residence in the Federation when applying. -/
def ordinaryRule (inFederation : Place → Prop) : Norm Applicant Outcome :=
  { source := fbihSource "čl. 8 st. 1 tač. b"
    scope := fun s => s.ground = .ordinary
    deontic := .duty fun s c => c = .acquiresFederation → 3 ≤ s.years ∧ inFederation s.residence }

/-- CL čl. 9 tač. c: the same clause for the spouse of a citizen of the Federation. -/
def spouseRule (inFederation : Place → Prop) : Norm Applicant Outcome :=
  { source := fbihSource "čl. 9 tač. c"
    scope := fun s => s.ground = .spouse
    deontic := .duty fun s c => c = .acquiresFederation → inFederation s.residence }

/-- The reading taken: the Distrikt is not the territory of the Federation (CL čl. 28). -/
def federationOnly (p : Place) : Prop := p = .federation

def ordinaryNorm : Norm Applicant Outcome := ordinaryRule federationOnly
def spouseNorm : Norm Applicant Outcome := spouseRule federationOnly

def witness : Applicant := { ground := .ordinary, residence := .brcko, years := 5, sharedConditionsFound := true }

/-- The witness in words: a trader from abroad has had permanent residence in Brčko for five years; every other condition is found met. The state law
lets the trader choose the citizenship of the Federation; the FBiH law refuses it, because the residence is not in the Federation. -/
theorem conflict : GenuineConflict choiceNorm ordinaryNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => by decide, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      .acquiresFederation, rfl, fun h => Place.noConfusion (h rfl).2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same for a foreigner living in Brčko who has been married to a citizen of the Federation for five years or more. -/
theorem conflict_spouse : GenuineConflict choiceNorm spouseNorm :=
  ⟨{ witness with ground := .spouse, years := 1 },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Ground.noConfusion h, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      .acquiresFederation, rfl, fun h => Place.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control, the reading not taken: if the Distrikt, held by both entities, counted as territory of the Federation, nothing would collide. -/
theorem no_collision_if_brcko_is_federation (s : Applicant) :
    ¬ Collide choiceNorm (ordinaryRule fun p => p = .federation ∨ p = .brcko) s ∧
    ¬ Collide choiceNorm (spouseRule fun p => p = .federation ∨ p = .brcko) s := by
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

end BihLaw.Findings.Bih2330
