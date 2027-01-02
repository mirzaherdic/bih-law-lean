import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2901, cross-check (MH-3689)

Second formalization, written without reading `BihLaw.Findings.Bih2901` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in `corpus/canton-zapadnohercegovacki/zakon-o-javnom-redu-i-miru/`.
The general rules of `docs/method/conflicts--two-fine-ranges.md`, read before this module as the method asks, name
this finding and which readings to prove; the first module itself was not opened.

**The texts** (Zakon o javnom redu i miru, Narodne novine Županije Zapadnohercegovačke 4/09).

* čl. 13 st. 1 tač. b: "Novčanom kaznom u iznosu od 200,00 do 800,00 KM …: roditelj ili staratelj koji potiče maloljetnika ili
  štićenika na vršenje prekršaja propisanih ovim Zakonom".
* čl. 12 st. 1 tač. e: "Novčanom kaznom u iznosu od 700,00 do 1.500,00 KM …: tko navodi na prosjačenje i skitnju ili organizira
  prosjačenje malodobne osobe, duševno bolesne osobe ili invalidno-hendikepirane osobe, dovodi ili odvodi osobu koja vrši
  prosjačenje".
* čl. 10 st. 1 tač. b, c: 'tko se odaje skitnji', 'tko prosjači' (300 to 600 KM): begging is an offence of this law.

**Reading.** 'Prosjačenje i skitnju' names two things one may induce to, not one who must be induced to both; the witness
also organises the minor's begging, so the result does not hang on that (`conflict_if_both_needed`). One urging of one
child is one misdemeanour, described twice. 700 to 800 KM lies in both ranges, so the two are no duties that exclude each
other (`ranges_overlap`): one item lets the court go up to 1.500 KM, the other stops it at 800 KM.

**Crime.** A misdemeanour is a breach 'koje nisu zaštićene krivičnim zakonima' (FBiH Zakon o prekršajima čl. 2 st. 1). Krivični zakon FBiH
čl. 219 st. 2 punishes the parent who forces a child to beg ('prisili ga … na prosjačenje') or leads it to harmful conduct out of
greed ('iz koristoljublja'). Written as an exception of both items; the witness neither forces nor profits.

**Priority.** One act, no *posterior*, no clause. 'Prekršaji propisani ovim Zakonom' is a class, compared whole: a parent who
urges a child to litter is only under čl. 13, a stranger who induces an adult to beg only under čl. 12. An inference: taken
offence by offence, the parents' item is the narrower one and prevails (`settled_if_offences_divided`).
-/

namespace BihLaw.Findings.Bih2901CrossCheck

open BihLaw

/-- One person's influence on another, judged in one misdemeanour procedure. -/
structure Situation where
  /-- the offender is a parent or guardian of the other -/
  parentOrGuardian : Bool
  /-- the other's age in completed years -/
  age : Nat
  /-- the other is the offender's ward ('štićenik') -/
  ward : Bool
  /-- the other is mentally ill or disabled ('duševno bolesna', 'invalidno-hendikepirana osoba') -/
  illOrDisabled : Bool
  urgesToBeg : Bool
  urgesToVagrancy : Bool
  /-- urges to some other offence of this law -/
  urgesToOther : Bool
  organisesBegging : Bool
  /-- brings or takes away a person who begs -/
  movesBeggar : Bool
  /-- the act is a crime: force, or harmful conduct out of greed (Krivični zakon FBiH čl. 219 st. 2) -/
  crime : Bool
  /-- the conditions of FBiH Zakon o prekršajima čl. 19 for a milder fine are met -/
  mitigated : Bool
  deriving Repr, DecidableEq

/-- The fine the court fixes, in whole KM. -/
structure Fine where
  km : Nat
  deriving Repr, DecidableEq

/-- A range `[lo, hi]` with FBiH Zakon o prekršajima (63/14, 19/25) čl. 19: without graver consequences and with mitigating
circumstances the fine may go below `lo`, not below the least statutory fine of a natural person (30 KM, čl. 22 st. 4). -/
def within (lo hi : Nat) (mitigated : Bool) (f : Fine) : Prop :=
  (lo ≤ f.km ∨ (mitigated = true ∧ 30 ≤ f.km)) ∧ f.km ≤ hi

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09", article }

/-- FBiH Zakon o prekršajima čl. 2 st. 1: what the criminal laws protect is no misdemeanour. -/
def crimeException : Exception Situation :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima", gazette := "Službene novine Federacije BiH 63/14, 19/25",
                article := "čl. 2 st. 1" }
    holds := fun s => s.crime = true }

def minorOrWard (s : Situation) : Prop := s.age < 18 ∨ s.ward = true

/-- čl. 13 st. 1 tač. b: parent or guardian; a minor or ward; encourages them to commit an offence laid down by this law. The
fine is 200 to 800 KM and no more. -/
def parentItem : Norm Situation Fine :=
  { source := src "čl. 13 st. 1 tač. b"
    scope := fun s => s.parentOrGuardian = true ∧ minorOrWard s ∧
      (s.urgesToBeg = true ∨ s.urgesToVagrancy = true ∨ s.urgesToOther = true)
    exceptions := [crimeException]
    deontic := .duty fun s f => within 200 800 s.mitigated f }

/-- The limbs of čl. 12 st. 1 tač. e on organising and on bringing or taking away. -/
def organisesOrMoves (s : Situation) : Prop :=
  (s.organisesBegging = true ∧ (s.age < 18 ∨ s.illOrDisabled = true)) ∨ s.movesBeggar = true

/-- čl. 12 st. 1 tač. e: whoever induces to begging or vagrancy, organises the begging of a minor or a mentally ill or disabled
person, or brings or takes away a person who begs. The court may fix 700 to 1.500 KM. -/
def inducing : Norm Situation Fine :=
  { source := src "čl. 12 st. 1 tač. e"
    scope := fun s => (s.urgesToBeg = true ∨ s.urgesToVagrancy = true) ∨ organisesOrMoves s
    exceptions := [crimeException]
    deontic := .permission fun s f => within 700 1500 s.mitigated f }

/-- A parent persuades their 15-year-old to beg and arranges where and when, without force and without gain for the
parent; nothing in mitigation. -/
def witness : Situation :=
  { parentOrGuardian := true, age := 15, ward := false, illOrDisabled := false, urgesToBeg := true, urgesToVagrancy := false,
    urgesToOther := false, organisesBegging := true, movesBeggar := false, crime := false, mitigated := false }

/-- The parent urges the child to litter: no begging. -/
def litter : Situation := { witness with urgesToBeg := false, organisesBegging := false, urgesToOther := true }

/-- A stranger induces the same minor to beg, and organises it. -/
def stranger : Situation := { witness with parentOrGuardian := false }

theorem no_crime {n : Norm Situation Fine} (h : n.exceptions = [crimeException]) {s : Situation} (hs : s.crime = false) :
    ∀ e ∈ n.exceptions, ¬ e.holds s := by
  rw [h]
  intro e he hc
  cases he with
  | head => rw [show s.crime = true from hc] at hs; cases hs
  | tail _ h => cases h

theorem high_fine_clash : ∃ f : Fine, within 700 1500 false f ∧ ¬ within 200 800 false f :=
  ⟨⟨1500⟩, ⟨Or.inl (by decide), by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem witness_parent : parentItem.applies witness :=
  ⟨⟨rfl, Or.inl (by decide), Or.inl rfl⟩, no_crime rfl rfl⟩

theorem collide : Collide parentItem inducing witness :=
  ⟨witness_parent, ⟨Or.inl (Or.inl rfl), no_crime rfl rfl⟩, high_fine_clash⟩

/-- A parent who persuades their 15-year-old to beg encourages a minor to an offence of this law (at most 800 KM) and
induces to begging (up to 1.500 KM): a fine of 1.500 KM is allowed by čl. 12 and excluded by čl. 13. Neither item is narrower
(`litter`, `stranger`); no clause orders them. -/
theorem conflict : GenuineConflict parentItem inducing := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := litter) ⟨rfl, Or.inl (by decide), Or.inr (Or.inr rfl)⟩ ?_
    intro h
    rcases h with (h | h) | ⟨h, _⟩ | h <;> cases h
  · refine not_moreSpecific_of (t := stranger) (Or.inl (Or.inl rfl)) ?_
    intro h
    cases h.1

/-- The item on inducing, if 'na prosjačenje i skitnju' asked for both. -/
def inducingToBoth : Norm Situation Fine :=
  { inducing with scope := fun s => (s.urgesToBeg = true ∧ s.urgesToVagrancy = true) ∨ organisesOrMoves s }

/-- The conflict stands on that reading too: the parent organises a minor's begging. -/
theorem conflict_if_both_needed : GenuineConflict parentItem inducingToBoth := by
  refine ⟨witness, ⟨witness_parent, ⟨Or.inr (Or.inl ⟨rfl, Or.inl (by decide)⟩), no_crime rfl rfl⟩, high_fine_clash⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := litter) ⟨rfl, Or.inl (by decide), Or.inr (Or.inr rfl)⟩ ?_
    intro h
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h <;> cases h
  · refine not_moreSpecific_of (t := stranger) (Or.inr (Or.inl ⟨rfl, Or.inl (by decide)⟩)) ?_
    intro h
    cases h.1

/-! ## Controls: the other readings -/

/-- The parents' item for begging alone. -/
def parentBegging : Norm Situation Fine :=
  { parentItem with scope := fun s => s.parentOrGuardian = true ∧ minorOrWard s ∧ s.urgesToBeg = true }

/-- Offence by offence, the parents' item is the narrower one and its 800 KM prevail. Not taken: the item names one class. -/
theorem settled_if_offences_divided : Settled parentBegging inducing :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl (Or.inl h.2.2), stranger, Or.inl (Or.inl rfl), fun h => by cases h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A parent who forces the child, or acts out of greed, commits a crime: neither item applies. -/
theorem no_collision_if_crime {s : Situation} (h : s.crime = true) : ¬ Collide parentItem inducing s :=
  not_collide_of_defeated_left ⟨crimeException, List.Mem.head _, h⟩

/-- 750 KM keeps both ranges: no conflict of two duties is claimed. -/
theorem ranges_overlap : within 200 800 false ⟨750⟩ ∧ within 700 1500 false ⟨750⟩ :=
  ⟨⟨Or.inl (by decide), by decide⟩, ⟨Or.inl (by decide), by decide⟩⟩

/-- If the one urging were two misdemeanours, each would have a fine of its own. -/
theorem no_collision_if_two : ∃ f g : Fine, within 200 800 false f ∧ within 700 1500 false g :=
  ⟨⟨800⟩, ⟨1500⟩, ⟨Or.inl (by decide), by decide⟩, ⟨Or.inl (by decide), by decide⟩⟩

end BihLaw.Findings.Bih2901CrossCheck
