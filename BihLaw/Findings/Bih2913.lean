import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2913: a drunk person who quarrels in public (BPK Zakon o prekršajima protiv javnog reda i mira čl. 7): st. 1 tač. a, 100 KM, against st. 4 tač. b, 250 to 1000 KM

Formalized in MH-2848.

**The law**: Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде, Službene novine Bosansko-podrinjskog kantona
Goražde 11/14 (no amendment found; two scanned issues of 2016 were not searched).
* čl. 7 st. 1: 'Новчаном казном од 100,00 КМ ће се казнити за прекршај: а) ко на јавном мјесту нарушава јавни ред и мир свађом, виком, непристојним или дрским
  понашањем'. 'Од 100,00 КМ' names one figure and is read as a fixed amount (ZP čl. 22 st. 1).
* čl. 7 st. 4: 'Новчаном казном од 250,00 до 1.000,00 КМ ће се казнити за прекршај: … б) ко конзумира алкохол у већим количинама усљед чега долази до нарушавања
  јавног реда и мира'.
* čl. 3: what counts as a public place; st. 2 adds places in view of one and acts whose result came about in one.
* čl. 2: offences against public order are also those that hinder the movement of people in public places. Čl. 4 tač. b: 'дрско понашање' is a hurtful act, as
  spitting, swearing, quarrelling, shouting.
* čl. 9 st. 1: for any misdemeanour of čl. 7 under the decisive effect of dependence on alcohol the court may order treatment. So a drinker may be fined under the other
  items too; that does not say whether st. 4 tač. b then stands beside them.

**The federal law**: Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25 ("ZP").
* čl. 2 st. 1 and 2: a misdemeanour is the breach of a regulation; liability supposes an act ('radnja') that a regulation lays down as one.
* čl. 19: in mitigating circumstances, without graver consequences, the fine may go below the least one laid down, not below the least of its kind (30 KM,
  čl. 22 st. 4). Drunkenness the person brought on is no such ground where it only lessens capacity (Krivični zakon čl. 36 st. 4, through ZP čl. 18 st. 1).
* čl. 22 st. 1 allows a fixed fine. Čl. 24 st. 1: where one or several acts are several misdemeanours, a fine is fixed for each.
* čl. 40 st. 2, 41: a person under 14 is not proceeded against, one of 14 or 15 is not fined.

**One misdemeanour or two: open.** `conflict` reads them as one: the same person, and the same disturbance of the peace, which the quarrel is and which the
other item needs as the result of the drinking; drinking alone is not punished. `no_collision_if_two` reads them as two: one item names the quarrel, the
other the drinking before it, and ZP čl. 2 st. 2 ties a misdemeanour to the act a regulation describes. No words of either law decide, so the finding stays
a candidate.

**Specialis, if they are one.** The conditions cross. The quarrel item also reaches the sober and needs a public place (or one the law puts beside it); the other
needs drinking and also reaches other disturbances, as lying drunk across a street, and names no place. 'Narušavanje javnog reda i mira' names one class and
no list, so it is compared whole; `settled_if_quarrels_apart` proves that with quarrels in public taken out as a rule of their own the drunkenness item
prevails.

**Left out.** A reprimand (ZP čl. 27) needs circumstances that greatly lessen responsibility; the witness has none. A conditional sentence (čl. 25)
still fixes the fine.
-/

namespace BihLaw.Findings.Bih2913

/-- How the peace was disturbed. -/
inductive Disturbance where
  | none
  /-- 'свађом, виком, непристојним или дрским понашањем' (st. 1 tač. a), short of the especially insolent behaviour fined elsewhere. -/
  | quarrel
  /-- Any other way: a fight, especially insolent behaviour, lying across a street. -/
  | other
  deriving Repr, DecidableEq

/-- A misdemeanour court, or the body that issues a misdemeanour order, dealing with a natural person. -/
structure Situation where
  age : Nat
  disturbance : Disturbance
  /-- In a public place (čl. 3 st. 1) or one čl. 3 st. 2 treats as one. -/
  publicPlace : Bool
  /-- The person drank alcohol in larger quantities ('конзумира алкохол у већим количинама'). -/
  drunk : Bool
  /-- The disturbance came about because of that. -/
  becauseOfIt : Bool
  /-- At fault, negligence being enough (ZP čl. 2 st. 2, 5). -/
  atFault : Bool
  /-- The conditions of ZP čl. 19 for a milder fine are met. -/
  mitigated : Bool
  deriving Repr

/-- A fine in KM within a range; with mitigation (ZP čl. 19) also below it, from 30 KM. -/
def Within (lo hi : Nat) (mitigated : Bool) (fine : Nat) : Prop :=
  (lo ≤ fine ∧ fine ≤ hi) ∨ (mitigated = true ∧ 30 ≤ fine ∧ fine ≤ hi)

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/14", article := article }

/-- The conditions of st. 1 tač. a (quoted above), for a person who may be fined. -/
def quarrelScope (s : Situation) : Prop :=
  16 ≤ s.age ∧ s.atFault = true ∧ s.disturbance = .quarrel ∧ s.publicPlace = true

/-- The conditions of st. 4 tač. b (quoted above), for a person who may be fined. -/
def drunkScope (s : Situation) : Prop :=
  16 ≤ s.age ∧ s.atFault = true ∧ s.drunk = true ∧ s.becauseOfIt = true ∧ s.disturbance ≠ .none

/-- st. 1 tač. a: a fine of exactly 100 KM. -/
def quarrelFine : Norm Situation Nat :=
  { source := lawSource "čl. 7 st. 1 tač. a"
    scope := quarrelScope
    deontic := .duty fun s fine => Within 100 100 s.mitigated fine }

/-- st. 4 tač. b: a fine of 250 to 1000 KM. -/
def drunkFine : Norm Situation Nat :=
  { source := lawSource "čl. 7 st. 4 tač. b"
    scope := drunkScope
    deontic := .duty fun s fine => Within 250 1000 s.mitigated fine }

/-- An adult who has drunk too much shouts and quarrels in front of a café because of it. -/
def cafe : Situation :=
  { age := 30, disturbance := .quarrel, publicPlace := true, drunk := true, becauseOfIt := true, atFault := true, mitigated := false }

/-- The same quarrel by someone sober: the quarrel item alone. -/
def sober : Situation := { cafe with drunk := false, becauseOfIt := false }

/-- A drunk person who lies across the street and stops the passers-by: the drunkenness item alone. -/
def lying : Situation := { cafe with disturbance := .other }

/-- The witness in words: an adult, drunk, shouts and quarrels in front of a café because of the drink, without mitigating circumstances. The quarrel costs
exactly 100 KM; the drinking that led to the same disturbance costs at least 250 KM. If this is one misdemeanour, no fine honours both items. -/
theorem conflict : GenuineConflict quarrelFine drunkFine :=
  ⟨cafe,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl, by decide⟩,
      fun c h => by simp [Within, cafe] at h; omega⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := sober) ⟨by decide, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (not_moreSpecific_of (t := lying) ⟨by decide, rfl, rfl, rfl, by decide⟩ (fun h => Disturbance.noConfusion h.2.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- With mitigation (ZP čl. 19) 100 KM honours both: the witness needs to be without it. -/
theorem shared_fine_if_mitigated : Within 100 100 true 100 ∧ Within 250 1000 true 100 :=
  ⟨Or.inl (by decide), Or.inr (by decide)⟩

/-! ## The other readings -/

/-- The two fines fixed for two misdemeanours (ZP čl. 24 st. 1). -/
structure Fines where
  forQuarrel : Nat
  forDrunkenness : Nat

def quarrelAlone : Norm Situation Fines :=
  { source := quarrelFine.source, scope := quarrelScope
    deontic := .duty fun s f => Within 100 100 s.mitigated f.forQuarrel }

def drunkAlone : Norm Situation Fines :=
  { source := drunkFine.source, scope := drunkScope
    deontic := .duty fun s f => Within 250 1000 s.mitigated f.forDrunkenness }

/-- If they are two misdemeanours, a fine of 100 KM for one and 250 KM for the other honours both items in every case. -/
theorem no_collision_if_two : ¬ GenuineConflict quarrelAlone drunkAlone :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨100, 250⟩ ⟨Or.inl (by decide), Or.inl (by decide)⟩

/-- Quarrels in public by the drunk, taken out of the drunkenness item as a rule of their own. -/
def drunkQuarrel : Norm Situation Nat :=
  { drunkFine with scope := fun s => drunkScope s ∧ s.disturbance = .quarrel ∧ s.publicPlace = true }

/-- So compared, the drunkenness item is strictly narrower than the quarrel item and prevails: no finding. -/
theorem settled_if_quarrels_apart : Settled drunkQuarrel quarrelFine :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.1.2.1, h.2.1, h.2.2⟩,
      sober, ⟨by decide, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2913
