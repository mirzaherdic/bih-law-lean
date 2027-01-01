import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2801: a drunk person who quarrels in public (TK Zakon o javnom redu i miru): tač. 1, 100 KM, against tač. 15, 150 to 1500 KM

Formalized in MH-2848.

**The law**: Zakon o javnom redu i miru, Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21 (text in corpus/, amendments applied; no official
consolidated text).
* čl. 3 st. 1: 'Prekršaj javnog reda i mira čini: 1. ko na javnom mjestu narušava javni red i mir svađom, vikom ili drskim ponašanjem; … 15. ko konzumirajući
  alkohol dovede sebe u pijano stanje, usljed koga dolazi do narušavanja javnog reda i mira'.
* čl. 7 st. 1: 'Učinilac će biti kažnjen: 1. za prekršaj iz člana 3. stav 1. tačke 1. i 30. ovog zakona, novčanom kaznom od 100,00 KM, … 3. za prekršaj iz člana
  3. stav 1. od tačke 2. do 19., … ovog zakona, novčanom kaznom od 150,00 do 1.500,00 KM.'
* čl. 2 tač. 2 and čl. 4: what counts as a public place; for tač. 1 to 10 (not tač. 15) also offices, the shared rooms of a building and other places where the
  act, by being near or in view, disturbed the peace.
* čl. 11 st. 2: for any misdemeanour of čl. 3 st. 1 by someone dependent on alcohol the court may order treatment. So a drinker may be fined under the other items
  too; that does not say whether tač. 15 then stands beside them.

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

namespace BihLaw.Findings.Bih2801

/-- How the peace was disturbed. -/
inductive Disturbance where
  | none
  /-- 'svađom, vikom ili drskim ponašanjem' (tač. 1), short of the especially insolent behaviour fined elsewhere. -/
  | quarrel
  /-- Any other way: a fight, especially insolent behaviour, lying across a street. -/
  | other
  deriving Repr, DecidableEq

/-- A misdemeanour court, or the body that issues a misdemeanour order, dealing with a natural person. -/
structure Situation where
  age : Nat
  disturbance : Disturbance
  /-- In a public place (čl. 2 tač. 2) or one čl. 4 puts beside it. -/
  publicPlace : Bool
  /-- The person brought themselves into a drunken state by drinking alcohol ('konzumirajući alkohol dovede sebe u pijano stanje'). -/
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
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21", article := article }

/-- The conditions of tač. 1 (quoted above), for a person who may be fined. -/
def quarrelScope (s : Situation) : Prop :=
  16 ≤ s.age ∧ s.atFault = true ∧ s.disturbance = .quarrel ∧ s.publicPlace = true

/-- The conditions of tač. 15 (quoted above), for a person who may be fined. -/
def drunkScope (s : Situation) : Prop :=
  16 ≤ s.age ∧ s.atFault = true ∧ s.drunk = true ∧ s.becauseOfIt = true ∧ s.disturbance ≠ .none

/-- tač. 1: a fine of exactly 100 KM. -/
def quarrelFine : Norm Situation Nat :=
  { source := lawSource "čl. 3 st. 1 tač. 1, čl. 7 st. 1 tač. 1"
    scope := quarrelScope
    deontic := .duty fun s fine => Within 100 100 s.mitigated fine }

/-- tač. 15: a fine of 150 to 1500 KM. -/
def drunkFine : Norm Situation Nat :=
  { source := lawSource "čl. 3 st. 1 tač. 15, čl. 7 st. 1 tač. 3"
    scope := drunkScope
    deontic := .duty fun s fine => Within 150 1500 s.mitigated fine }

/-- An adult who has drunk too much shouts and quarrels in front of a café because of it. -/
def cafe : Situation :=
  { age := 30, disturbance := .quarrel, publicPlace := true, drunk := true, becauseOfIt := true, atFault := true, mitigated := false }

/-- The same quarrel by someone sober: the quarrel item alone. -/
def sober : Situation := { cafe with drunk := false, becauseOfIt := false }

/-- A drunk person who lies across the street and stops the passers-by: the drunkenness item alone. -/
def lying : Situation := { cafe with disturbance := .other }

/-- The witness in words: an adult, drunk, shouts and quarrels in front of a café because of the drink, without mitigating circumstances. The quarrel costs
exactly 100 KM; the drinking that led to the same disturbance costs at least 150 KM. If this is one misdemeanour, no fine honours both items. -/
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
theorem shared_fine_if_mitigated : Within 100 100 true 100 ∧ Within 150 1500 true 100 :=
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
    deontic := .duty fun s f => Within 150 1500 s.mitigated f.forDrunkenness }

/-- If they are two misdemeanours, a fine of 100 KM for one and 150 KM for the other honours both items in every case. -/
theorem no_collision_if_two : ¬ GenuineConflict quarrelAlone drunkAlone :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨100, 150⟩ ⟨Or.inl (by decide), Or.inl (by decide)⟩

/-- Quarrels in public by the drunk, taken out of the drunkenness item as a rule of their own. -/
def drunkQuarrel : Norm Situation Nat :=
  { drunkFine with scope := fun s => drunkScope s ∧ s.disturbance = .quarrel ∧ s.publicPlace = true }

/-- So compared, the drunkenness item is strictly narrower than the quarrel item and prevails: no finding. -/
theorem settled_if_quarrels_apart : Settled drunkQuarrel quarrelFine :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.1.2.1, h.2.1, h.2.2⟩,
      sober, ⟨by decide, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2801
