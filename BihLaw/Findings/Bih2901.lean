import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2901: a parent who makes their 15-year-old beg: at most 800 KM (ŽZH Zakon o javnom redu i miru čl. 13 st. 1 tač. b) vs 700–1.500 KM (čl. 12 st. 1 tač. e)

Formalized in MH-2851 together with BIH-2971 (a parent who urges a minor to fight, Kanton 10).

**The law**: Zakon o javnom redu i miru, Narodne novine Županije Zapadnohercegovačke 4/09, in force 26. 3. 2009.
* čl. 13 st. 1: 'Novčanom kaznom u iznosu od 200,00 do 800,00 KM kaznit će se za prekršaj: … b) roditelj ili staratelj koji potiče maloljetnika ili štićenika na vršenje prekršaja
  propisanih ovim Zakonom,'
* čl. 12 st. 1: 'Novčanom kaznom u iznosu od 700,00 do 1.500,00 KM kaznit će se za prekršaj: … e) tko navodi na prosjačenje i skitnju ili organizira prosjačenje malodobne osobe,
  duševno bolesne osobe ili invalidno-hendikepirane osobe, dovodi ili odvodi osobu koja vrši prosjačenje,'
* čl. 10 st. 1: 'Novčanom kaznom u iznosu od 300,00 do 600,00 KM kaznit će se za prekršaj: … b) tko se odaje skitnji, c) tko prosjači,'. So begging and vagrancy are offences of this law.

**How the words are read.** 'Navodi' and 'potiče' both mean persuading someone to do it. 'Na prosjačenje i skitnju' names two things, each enough by itself; `conflict_if_both_needed` proves the
conflict also if both are needed. 'Prekršaji propisani ovim Zakonom' is a class and is compared whole.

**Not a crime.** FBiH Krivični zakon čl. 219 st. 2 punishes a parent who forces a child to beg or leads it 'iz koristoljublja' to conduct that harms it; a misdemeanour is a breach the criminal laws do not cover (FBiH
Zakon o prekršajima, "ZP", 63/14, 19/25, čl. 2 st. 1). So both norms here leave out what is also a crime (`alsoCrime`); in the witness the parent neither forces the son nor gains by it. `conflict_ward` has a guardian and an
adult ward, whom čl. 219 (children only) does not reach.

**Neither item is narrower.** Čl. 13 tač. b covers every offence of the law but only parents and guardians; čl. 12 tač. e covers everyone but only begging and vagrancy. If the offences were compared one by one, the
parent's item would be the special one and its ceiling would prevail (`settled_if_offences_one_by_one`). No clause orders the items.

**One misdemeanour or two** (ZP čl. 24 st. 1). Read as one: the same person, the same persuading, the same begging, in one law. That čl. 13 protects minors does not separate them: čl. 12 tač. e itself names the begging of a
'malodobna osoba'. An inference: `no_collision_if_two`.

**What collides.** The ranges share 700 to 800 KM, so a court can honour both (`shared_fine`). One is therefore written as the power it gives and the other as a limit: 1.200 KM is allowed by one
and above the ceiling of the other. Mitigation (ZP čl. 19) lifts no ceiling and is left out.
-/

namespace BihLaw.Findings.Bih2901

inductive Urger where
  | parent
  | guardian
  /-- Anyone who is neither parent nor guardian of the person urged. -/
  | stranger
  deriving Repr, DecidableEq

/-- Who is urged. -/
inductive Urged where
  | minor
  /-- An adult under guardianship. -/
  | adultWard
  | otherAdult
  deriving Repr, DecidableEq

structure Act where
  urger : Urger
  urged : Urged
  toBegging : Bool
  toVagrancy : Bool
  /-- To another offence of this law. -/
  toOtherOffence : Bool
  /-- The act is also a crime, as under Krivični zakon FBiH čl. 219 st. 2. -/
  alsoCrime : Bool
  deriving Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09", article }

/-- A parent or guardian, and a minor or ward. -/
def InCare (s : Act) : Prop := s.urger ≠ .stranger ∧ s.urged ≠ .otherAdult

/-- Čl. 13 st. 1 tač. b (quoted above), as a limit: 200 to 800 KM. Conditions: a parent or guardian, a minor or ward, urged to any offence of this law. -/
def parentItem : Norm Act FineKM :=
  { source := src "čl. 13 st. 1 tač. b"
    enacted := 20090326
    scope := fun s => s.alsoCrime = false ∧ InCare s ∧ (s.toBegging = true ∨ s.toVagrancy = true ∨ s.toOtherOffence = true)
    deontic := .duty fun _ c => 200 ≤ c ∧ c ≤ 800 }

/-- Čl. 12 st. 1 tač. e (quoted above), its limb on urging, as the power it gives: any fine of 700 to 1.500 KM. Conditions: anyone, who urges anyone to beg or to vagrancy. -/
def beggingAllowed : Norm Act FineKM :=
  { source := src "čl. 12 st. 1 tač. e"
    enacted := 20090326
    scope := fun s => s.alsoCrime = false ∧ (s.toBegging = true ∨ s.toVagrancy = true)
    deontic := .permission fun _ c => 700 ≤ c ∧ c ≤ 1500 }

/-- The same item as a limit. -/
def beggingLimit : Norm Act FineKM := { beggingAllowed with deontic := .duty fun _ c => 700 ≤ c ∧ c ≤ 1500 }

/-- A parent persuades a son of 15 to beg in the street for his own pocket money. -/
def son : Act :=
  { urger := .parent, urged := .minor, toBegging := true, toVagrancy := false, toOtherOffence := false, alsoCrime := false }

/-- A stranger persuades an adult to beg: čl. 12 tač. e only. -/
def byStranger : Act := { son with urger := .stranger, urged := .otherAdult }

/-- A parent urges the son to another offence of the law: čl. 13 tač. b only. -/
def toFight : Act := { son with toBegging := false, toOtherOffence := true }

theorem unsettled : ¬ Settled beggingAllowed parentItem ∧ ¬ Settled parentItem beggingAllowed :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := byStranger) (by simp [beggingAllowed, byStranger, son]) (by simp [parentItem, InCare, byStranger, son]))
    (not_moreSpecific_of (t := toFight) (by simp [parentItem, InCare, toFight, son]) (by simp [beggingAllowed, toFight, son]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a parent persuades a son of 15 to beg, without force and without gain, and is fined 1.200 KM. Čl. 12 tač. e allows that for whoever urges someone to beg; begging is an offence of
this law, so čl. 13 tač. b covers the same urging by a parent and stops at 800 KM. -/
theorem conflict : GenuineConflict beggingAllowed parentItem :=
  ⟨son,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [beggingAllowed, son]), Norm.applies_of_no_exceptions rfl (by simp [parentItem, InCare, son]),
      1200, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled⟩

/-- The same for a guardian who persuades an adult ward. -/
theorem conflict_ward : GenuineConflict beggingAllowed parentItem :=
  ⟨{ son with urger := .guardian, urged := .adultWard },
    ⟨Norm.applies_of_no_exceptions rfl (by simp [beggingAllowed, son]), Norm.applies_of_no_exceptions rfl (by simp [parentItem, InCare, son]),
      1200, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled⟩

/-! ## Controls -/

/-- Čl. 12 tač. e if the urging must be to begging and to vagrancy together. -/
def bothNeeded : Norm Act FineKM :=
  { beggingAllowed with scope := fun s => s.alsoCrime = false ∧ s.toBegging = true ∧ s.toVagrancy = true }

theorem conflict_if_both_needed : GenuineConflict bothNeeded parentItem :=
  ⟨{ son with toVagrancy := true },
    ⟨Norm.applies_of_no_exceptions rfl (by simp [bothNeeded, son]), Norm.applies_of_no_exceptions rfl (by simp [parentItem, InCare, son]),
      1200, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { byStranger with toVagrancy := true }) (by simp [bothNeeded, byStranger, son]) (by simp [parentItem, InCare, byStranger, son]))
      (not_moreSpecific_of (t := toFight) (by simp [parentItem, InCare, toFight, son]) (by simp [bothNeeded, toFight, son]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Two duties to stay within the ranges never collide: 700 KM honours both. -/
theorem shared_fine (s : Act) : ¬ Collide beggingLimit parentItem s :=
  fun ⟨_, _, h⟩ => h 700 ⟨⟨by decide, by decide⟩, by decide, by decide⟩

/-- Čl. 13 tač. b for begging and vagrancy alone. -/
def parentItemOnBegging : Norm Act FineKM :=
  { parentItem with scope := fun s => s.alsoCrime = false ∧ InCare s ∧ (s.toBegging = true ∨ s.toVagrancy = true) }

/-- If the offences were compared one by one, the parent's item is strictly narrower and the lower ceiling prevails. -/
theorem settled_if_offences_one_by_one : Settled parentItemOnBegging beggingAllowed :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ ⟨h1, _, h3⟩ => ⟨h1, h3⟩, byStranger, by simp [beggingAllowed, byStranger, son], by simp [parentItemOnBegging, InCare, byStranger, son]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The fines fixed for each of two misdemeanours (ZP čl. 24 st. 1). -/
structure Fixings where
  forParent : FineKM
  forBegging : FineKM
  deriving Repr, DecidableEq

def parentItemIfTwo : Norm Act Fixings :=
  { source := parentItem.source, scope := parentItem.scope, deontic := .duty fun _ f => 200 ≤ f.forParent ∧ f.forParent ≤ 800 }

def beggingIfTwo : Norm Act Fixings :=
  { source := beggingAllowed.source, scope := beggingAllowed.scope,
    deontic := .permission fun _ f => (700 ≤ f.forBegging ∧ f.forBegging ≤ 1500) ∧ 200 ≤ f.forParent ∧ f.forParent ≤ 800 }

/-- As two misdemeanours each range bounds its own fine: what the one allows for its fine, the other does not forbid. -/
theorem no_collision_if_two (s : Act) : ¬ Collide beggingIfTwo parentItemIfTwo s :=
  fun ⟨_, _, _, hp, hd⟩ => hd hp.2

end BihLaw.Findings.Bih2901
