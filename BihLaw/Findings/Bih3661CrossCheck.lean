import BihLaw.Defeasible

/-!
# BIH-3661, cross-check (MH-2726)

A go-between who carries an arbitrator's demand to a party and the party's gift to the arbitrator, for an award the
arbitrator may not make: prison from one to ten years (čl. 374 st. 1), or from six months to five years (čl. 375 st. 1). For a
due act, up to five years (čl. 374 st. 2), or a fine or up to three years (čl. 375 st. 2).
-/

namespace BihLaw.Findings.Bih3661CrossCheck

/-- A provision of the Krivični zakon Brčko distrikta Bosne i Hercegovine. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article := article }

/-- The principal sentence for one offence: a fine, or prison in months. Čl. 41 st. 4: 'Ako je za jedno krivično
djelo propisano više kazni, samo se jedna može izreći kao glavna'. -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Prison between two limits. Čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su
zakonom propisane za to krivično djelo'. Čl. 43 st. 1: prison is never under 30 days (one month here) or over 20
years, which fills in a limit the article leaves out. Mitigation (čl. 50, 51) only lowers a sentence, so it does
not touch the ceilings the theorems below rest on. -/
def prisonFrom (lo hi : Nat) : Sentence → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- A fine, or prison up to a limit. -/
def fineOrPrison (hi : Nat) : Sentence → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

/-- Who is bribed. `publicBody`: one who serves in a body financed from public funds (čl. 376b). `districtOther`: an
official or responsible person in the District's institutions outside those bodies. -/
inductive Bribed where
  | publicBody
  | districtOther
  | foreignOfficial
  | internationalOfficial
  | arbitrator
  | layJudge
  | other
  deriving DecidableEq

/-- Whose conduct is judged. -/
inductive Offender where
  | recipient
  | giver
  | goBetween
  deriving DecidableEq

/-- For whom the go-between acts. -/
inductive Side where
  | recipientSide
  | giverSide
  | both
  deriving DecidableEq

structure Case where
  bribed : Bribed
  offender : Offender
  side : Side
  /-- the bribed person demands or receives a gift, or accepts its promise -/
  taken : Bool
  /-- a gift is made or promised to the bribed person -/
  given : Bool
  /-- true: to do what may not be done or leave undone what must be done; false: the due act -/
  undueAct : Bool

/-- Čl. 374 st. 1 (`undue = true`) and st. 2: whoever takes, 'ili ko posreduje pri ovakvom podmićivanju'. Čl. 376b
(3/24) has its own bands, with a fine beside the prison, for a bribe in the bodies it names; it is written as an
exception, an inference the witness does not need. -/
def art374 (article : String) (undue : Bool) (lo hi : Nat) : Norm Case Sentence :=
  { source := kz article
    scope := fun s => s.bribed ≠ .other ∧ (s.offender = .recipient ∨ s.offender = .goBetween) ∧ s.taken = true ∧
      s.undueAct = undue
    exceptions := [⟨kz "čl. 376b st. 1, 2", fun s => s.bribed = .publicBody⟩]
    deontic := .permission fun _ => prisonFrom lo hi }

/-- Čl. 375 st. 1 and st. 2: whoever makes or promises the gift, 'ili ko posreduje pri ovakvom podmićivanju'. -/
def art375 (article : String) (undue : Bool) (band : Sentence → Prop) : Norm Case Sentence :=
  { source := kz article
    scope := fun s => s.bribed ≠ .other ∧ (s.offender = .giver ∨ s.offender = .goBetween) ∧ s.given = true ∧
      s.undueAct = undue
    exceptions := [⟨kz "čl. 376b st. 3, 4", fun s => s.bribed = .publicBody⟩]
    deontic := .duty fun _ => band }

/-- 'kaznom zatvora od jedne do deset godina' -/
def art374_1 : Norm Case Sentence := art374 "čl. 374 st. 1" true 12 120
/-- 'kaznom zatvora od šest mjeseci do pet godina' -/
def art374_2 : Norm Case Sentence := art374 "čl. 374 st. 2" false 6 60
/-- 'kaznom zatvora od šest mjeseci do pet godina' -/
def art375_1 : Norm Case Sentence := art375 "čl. 375 st. 1" true (prisonFrom 6 60)
/-- 'novčanom kaznom ili kaznom zatvora do tri godine' -/
def art375_2 : Norm Case Sentence := art375 "čl. 375 st. 2" false (fineOrPrison 36)

/-- The go-between between a party and an arbitrator (čl. 2 st. 10), acting for both; the gift is demanded and given. The
go-between uses no position or influence of their own, so čl. 376 st. 2 is not met. -/
def witness : Case :=
  { bribed := .arbitrator, offender := .goBetween, side := .both, taken := true, given := true, undueAct := true }

def dueWitness : Case := { witness with undueAct := false }

/-- Eight years: allowed by čl. 374 st. 1, above the ceiling of čl. 375 st. 1. A demand nobody meets falls under čl. 374
alone, an offer nobody accepts under čl. 375 alone. -/
theorem conflict : GenuineConflict art374_1 art375_1 := by
  refine ⟨witness, ⟨⟨by simp [art374_1, art374, witness], by simp [art374_1, art374, witness]⟩,
    ⟨by simp [art375_1, art375, witness], by simp [art375_1, art375, witness]⟩,
    .prison 96, by simp [prisonFrom], by simp [prisonFrom]⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with given := false })
      (by simp [art374_1, art374, witness]) (by simp [art375_1, art375, witness]))
    (not_moreSpecific_of (t := { witness with taken := false })
      (by simp [art375_1, art375, witness]) (by simp [art374_1, art374, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The due act: four years against at most three. -/
theorem conflict_due : GenuineConflict art374_2 art375_2 := by
  refine ⟨dueWitness, ⟨⟨by simp [art374_2, art374, dueWitness, witness], by simp [art374_2, art374, dueWitness, witness]⟩,
    ⟨by simp [art375_2, art375, dueWitness, witness], by simp [art375_2, art375, dueWitness, witness]⟩,
    .prison 48, by simp [prisonFrom], by simp [fineOrPrison]⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { dueWitness with given := false })
      (by simp [art374_2, art374, dueWitness, witness]) (by simp [art375_2, art375, dueWitness, witness]))
    (not_moreSpecific_of (t := { dueWitness with taken := false })
      (by simp [art375_2, art375, dueWitness, witness]) (by simp [art374_2, art374, dueWitness, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls: the readings not taken -/

/-- Each article kept to the go-between of its own side ('ovakvom' read as the taking in čl. 374, the giving in 375). -/
def sided (n : Norm Case Sentence) (sd : Side) : Norm Case Sentence :=
  { n with scope := fun s => n.scope s ∧ (s.offender = .goBetween → s.side = sd ∨ s.side = .both) }

/-- On that reading a go-between of one side falls under one article only. -/
theorem no_collision_if_sides (s : Case) (hg : s.offender = .goBetween) (hs : s.side ≠ .both) :
    ¬ Collide (sided art374_1 .recipientSide) (sided art375_1 .giverSide) s := by
  intro ⟨ha, hb, _⟩
  have h1 := (ha.1.2 hg).resolve_right hs
  have h2 := (hb.1.2 hg).resolve_right hs
  rw [h1] at h2
  cases h2

/-- One who acts for both sides, as in the witness, stays under both. -/
theorem collision_if_sides : Collide (sided art374_1 .recipientSide) (sided art375_1 .giverSide) witness :=
  ⟨⟨by simp [sided, art374_1, art374, witness], by simp [sided, art374_1, art374, witness]⟩,
    ⟨by simp [sided, art375_1, art375, witness], by simp [sided, art375_1, art375, witness]⟩,
    .prison 96, by simp [prisonFrom], by simp [prisonFrom]⟩

/-- Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom … izvršio više krivičnih djela … sud će prvo utvrditi kazne za
svako od tih krivičnih djela'. `which` says for which of the two the sentence is fixed. -/
def counted (n : Norm Case Sentence) (which : Bool) : Norm (Case × Bool) Sentence :=
  { source := n.source, scope := fun s => n.applies s.1 ∧ s.2 = which
    deontic := match n.deontic with
      | .duty f => .duty fun s => f s.1
      | .permission f => .permission fun s => f s.1 }

/-- Control: if the act were two offences, each band would bound its own sentence and nothing would collide. -/
theorem no_collision_if_two (a b : Norm Case Sentence) (s : Case × Bool) :
    ¬ Collide (counted a true) (counted b false) s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.2 = true := ha.1.2
  have h2 : s.2 = false := hb.1.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3661CrossCheck
