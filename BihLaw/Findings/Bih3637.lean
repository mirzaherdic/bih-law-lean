import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3637: forcing a child to beg: three months to three years (Brčko Krivični zakon čl. 216 st. 2) vs at least ten years as trafficking in children (čl. 207b st. 1)

The Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2445.

Modelling choices.
* Conduct: the sentence the court fixes for the one act. Čl. 49 st. 1 binds it to 'granicama koje su zakonom propisane za to krivično
  djelo'. Mitigation (čl. 50, 51) needs a ground; the witness has none. It brings ten years down to five at the lowest (čl. 51 st. 1 a), still above three.
* One act under both: the parent drives the child to the crossing and keeps it there ('preveze', 'drži') while forcing it to beg. Čl. 207b
  has no word that keeps parents or the child's own household out. If the carrying and the forcing are told apart as two offences, čl. 54
  gives each its own sentence and nothing collides (`no_collision_if_two`).
* Čl. 207b st. 2 (at least 12 years) takes the case where the carrying or keeping itself is done by force, serious threat or abuse of
  trust or dependence. The witness's threats concern the begging, not the journey. Whoever sees abuse of the child's dependence in every
  such act of a parent comes to st. 2, and the conflict is the same (`conflict_graver_form`).
* Specialty. As written the conditions cross (`conflict`), also when only forced begging is compared (`conflict_same_alternative`): čl. 216
  asks for no act of čl. 207b and no purpose of exploitation, čl. 207b for no force already used. The readings not taken:
  `settled_if_forcing_is_trafficking` (čl. 216 prevails) and `settled_if_carrier_forces` (čl. 207b prevails).
* 'Drugo lice' (čl. 216) is read narrowly, as a person with care of the child; the witness, a parent, falls under both readings.
* Later rule: provisions of one act are not ordered by *posterior*.
-/

namespace BihLaw.Findings.Bih3637

/-- What čl. 216 st. 2 punishes. -/
inductive Treatment where
  /-- 'prisili ga … na prosjačenje' -/
  | forcedToBeg
  /-- 'zlostavi', 'prisili ga na rad koji ne odgovara njegovoj životnoj dobi, ili na pretjerani rad', 'iz koristoljublja navodi na
  ponašanje koje je štetno za njegov razvoj' -/
  | otherIllTreatment
  /-- None of these. -/
  | none
  deriving DecidableEq, Repr

/-- The acts of čl. 207b st. 1. -/
inductive Trafficking where
  /-- 'preveze', 'prebaci' or 'drži' -/
  | carryHold
  /-- 'vrbuje', 'preda', 'proda', 'kupi', 'posreduje u prodaji', 'sakriva' or 'prihvati' -/
  | recruitTradeHide
  /-- None of these. -/
  | none
  deriving DecidableEq, Repr

/-- What the act of čl. 207b is done for. -/
inductive Purpose where
  /-- 'radi iskorištavanja … prisiljavanje na prosjačenje' -/
  | forcedBegging
  /-- Another exploitation of čl. 207b st. 1. -/
  | otherExploitation
  /-- No exploitation. -/
  | none
  deriving DecidableEq, Repr

/-- One person's intended act against a person whose age they know (both offences need intent, čl. 35). -/
structure Case where
  /-- The victim is under 18 ('dijete', čl. 2 st. 13). -/
  child : Bool
  /-- 'Roditelj, usvojilac, staralac ili drugo lice' with care of the child (čl. 216 st. 1, 2). -/
  carer : Bool
  treatment : Treatment
  trafficking : Trafficking
  purpose : Purpose
  /-- The child was gravely injured or its health gravely harmed, or it took to begging, prostitution or delinquency (čl. 216 st. 3). -/
  graveOutcome216 : Bool
  /-- Force, serious threat, deceit, abduction, abuse of position, trust or dependence, or payment to who controls the child
  (čl. 207b st. 2). -/
  graveMeans : Bool
  /-- Within an organised criminal group (čl. 207b st. 5). -/
  inGroup : Bool
  /-- An official in the exercise of duty (čl. 207b st. 6). -/
  officialOnDuty : Bool
  /-- Grievous injury, grave harm to health or death followed (čl. 207b st. 7). -/
  graveHarm : Bool
  deriving DecidableEq, Repr

/-- Conduct: the prison sentence the court fixes for the act, in months (čl. 43 st. 2). -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- The graver forms of trafficking in children by who acts or what follows, each with its own range: st. 5 'u sastavu organizovane
kriminalne grupe' and st. 6 'službeno lice u vršenju službe' (at least 12 years), st. 7 'teška tjelesna povreda, teško narušavanje
zdravlja ili smrt' (at least 15). -/
def graver207b : List (Exception Case) :=
  [{ source := kzSource "čl. 207b st. 5", holds := fun s => s.inGroup = true },
   { source := kzSource "čl. 207b st. 6", holds := fun s => s.officialOnDuty = true },
   { source := kzSource "čl. 207b st. 7", holds := fun s => s.graveHarm = true }]

/-- Čl. 207b st. 1: "Ko vrbuje, preveze, prebaci, preda, proda, kupi, posreduje u prodaji, sakriva, drži ili prihvati dijete radi
iskorištavanja ili eksploatacije njegovog rada, vršenja krivičnog djela, prostitucije ili drugih oblika seksualnog iskorištavanja,
pornografije, prisiljavanje na prosjačenje, … ili drugih oblika iskorištavanja, kaznit će se kaznom zatvora od najmanje deset godina."

Conditions encoded: one of the acts; a child; the purpose of exploitation, of any kind. The graver forms of st. 2 and 5 to 7 are
exceptions. Compliant: 10 to 20 years (čl. 43 st. 1). -/
def range207b : Norm Case Months :=
  { source := kzSource "čl. 207b st. 1"
    scope := fun s => s.child = true ∧ s.trafficking ≠ .none ∧ s.purpose ≠ .none
    exceptions := { source := kzSource "čl. 207b st. 2", holds := fun s => s.graveMeans = true } :: graver207b
    deontic := .duty fun _ c => 120 ≤ c ∧ c ≤ 240 }

/-- Čl. 207b st. 2: "Ko djelo iz stava 1 ovog člana učini primjenom sile, ozbiljne prijetnje ili drugim oblicima prinude, … zloupotrebom
svog položaja, ovlaštenja ili uticaja, odnosa povjerenja, zavisnosti ili bespomoćnosti, … kaznit će se kaznom zatvora najmanje 12 godina."

Conditions encoded: those of st. 1 and one of the means. Compliant: 12 to 20 years. -/
def range207b2 : Norm Case Months :=
  { source := kzSource "čl. 207b st. 2"
    scope := fun s => s.child = true ∧ s.trafficking ≠ .none ∧ s.purpose ≠ .none ∧ s.graveMeans = true
    exceptions := graver207b
    deontic := .duty fun _ c => 144 ≤ c ∧ c ≤ 240 }

/-- Čl. 216 st. 2: "Kaznom iz stava 1 ovoga člana kaznit će se roditelj, usvojilac, staralac ili drugo lice koje zlostavi dijete, prisili ga
na rad koji ne odgovara njegovoj životnoj dobi, ili na pretjerani rad, ili na prosjačenje, ili ga iz koristoljublja navodi na ponašanje
koje je štetno za njegov razvoj." St. 1: "… kaznit će se kaznom zatvora od tri mjeseca do tri godine."

Conditions encoded: a child; a person with care of it; one of the treatments. The graver form of st. 3 (three months to five years) is an
exception. -/
def range216 : Norm Case Months :=
  { source := kzSource "čl. 216 st. 1, 2"
    scope := fun s => s.child = true ∧ s.carer = true ∧ s.treatment ≠ .none
    exceptions := [{ source := kzSource "čl. 216 st. 3", holds := fun s => s.graveOutcome216 = true }]
    deontic := .duty fun _ c => 3 ≤ c ∧ c ≤ 36 }

/-- Witness: a parent drives their 12-year-old to a crossing, keeps it there, makes it beg by threats and lives off what it gets. -/
def witness : Case :=
  { child := true, carer := true, treatment := .forcedToBeg, trafficking := .carryHold, purpose := .forcedBegging,
    graveOutcome216 := false, graveMeans := false, inGroup := false, officialOnDuty := false, graveHarm := false }

/-- The same, where the parent is found to abuse the child's dependence already in bringing it there (čl. 207b st. 2). -/
def abusing : Case := { witness with graveMeans := true }

/-- Under čl. 216 only: the parent forces the child to beg with no act of čl. 207b. -/
def atHome : Case := { witness with trafficking := .none }

/-- Under čl. 207b only: the child is driven to where it will be made to beg, and nobody has forced it yet. -/
def notForced : Case := { witness with treatment := .none }

theorem collide : Collide range216 range207b witness := by
  refine ⟨⟨by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced], by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced]⟩, ⟨by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced], by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced]⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  exact absurd (Nat.le_trans h₂.1 h₁.2) (by decide)

/-- The witness in words: a parent drives their 12-year-old to a crossing, keeps it there, makes it beg by threats and lives off what it
gets. The parent 'prisili' the child 'na prosjačenje' (čl. 216 st. 2: three months to three years) and 'preveze' and 'drži' a child to
exploit it by forced begging (čl. 207b st. 1: at least ten years). Every sentence breaks one of the two ranges. Neither article names the
other and the conditions cross. -/
theorem conflict :
    GenuineConflict range216 range207b :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := atHome) (by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced]) (by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced]))
      (not_moreSpecific_of (t := notForced) (by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced]) (by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_graver_form : Collide range216 range207b2 abusing := by
  refine ⟨⟨by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced], by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced]⟩, ⟨by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced], by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced]⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  exact absurd (Nat.le_trans h₂.1 h₁.2) (by decide)

/-- Where the journey itself abuses the child's dependence, čl. 207b st. 2 (at least 12 years) stands in the place of st. 1, and the
conflict is the same. -/
theorem conflict_graver_form :
    GenuineConflict range216 range207b2 :=
  ⟨abusing, collide_graver_form,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := atHome) (by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced]) (by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced]))
      (not_moreSpecific_of (t := { abusing with treatment := .none }) (by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced]) (by simp [range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The graver form of čl. 216 (st. 3, three months to five years) has no sentence in common with čl. 207b st. 1 either. -/
theorem graver_216_is_apart_too (c : Nat) : ¬ ((3 ≤ c ∧ c ≤ 60) ∧ (120 ≤ c ∧ c ≤ 240)) := by omega

/-! ## The shared alternative alone, and the readings that settle it -/

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Months) : Norm S Months :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

theorem collide_part {S : Type} (e : S → Case) (s : S) (h : e s = witness) :
    Collide (onPart e range216) (onPart e range207b) s := by
  have hc := collide
  rw [← h] at hc
  refine ⟨⟨hc.1.1, ?_⟩, ⟨hc.2.1.1, ?_⟩, hc.2.2⟩
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact hc.1.2 y hy
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact hc.2.1.2 y hy

/-- A parent and a child's begging. -/
structure Begging where
  /-- The parent forces the child to beg. -/
  forces : Bool
  /-- The parent carries or keeps the child to exploit it by forced begging. -/
  carriesToExploit : Bool
  deriving DecidableEq, Repr

def Begging.case (s : Begging) : Case :=
  { witness with
    treatment := if s.forces then .forcedToBeg else .none
    trafficking := if s.carriesToExploit then .carryHold else .none
    purpose := if s.carriesToExploit then .forcedBegging else .none }

/-- Compared on forced begging alone, the conditions still cross. -/
theorem conflict_same_alternative :
    GenuineConflict (onPart Begging.case range216) (onPart Begging.case range207b) :=
  ⟨⟨true, true⟩, collide_part _ _ rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false⟩) (by simp [onPart, range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced, Begging.case]) (by simp [onPart, range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced, Begging.case]))
      (not_moreSpecific_of (t := ⟨false, true⟩) (by simp [onPart, range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced, Begging.case]) (by simp [onPart, range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced, Begging.case]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Reading not taken: a parent who forces their child to beg always also 'drži' it to exploit it (`Bool`: forces). Čl. 216 st. 2 is then
the narrower and prevails. Against it: 'drži' would say nothing if every carer did it, and čl. 216 names no exploitation. -/
theorem settled_if_forcing_is_trafficking :
    Settled (onPart (fun x : Bool => Begging.case ⟨x, true⟩) range216)
      (onPart (fun x : Bool => Begging.case ⟨x, true⟩) range207b) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x hx; revert hx; cases x <;> simp [onPart, range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced, Begging.case], false, by simp [onPart, range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced, Begging.case], by simp [onPart, range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced, Begging.case]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: who carries or keeps a child for forced begging always forces it (`Bool`: carries to exploit). Čl. 207b st. 1 is
then the narrower and prevails. Against it: a purpose need not be realised. -/
theorem settled_if_carrier_forces :
    Settled (onPart (fun x : Bool => Begging.case ⟨true, x⟩) range207b)
      (onPart (fun x : Bool => Begging.case ⟨true, x⟩) range216) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x hx; revert hx; cases x <;> simp [onPart, range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced, Begging.case], false, by simp [onPart, range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced, Begging.case], by simp [onPart, range216, range207b, range207b2, graver207b, witness, abusing, atHome, notForced, Begging.case]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Concurrence (čl. 54)

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela … sud će prvo utvrditi kazne za svako od
tih krivičnih djela'. If the two provisions were two offences, each range would bound the sentence fixed for its own offence. -/

/-- The offence a sentence is fixed for, were they two. -/
inductive Offence where
  | first
  | second
  deriving DecidableEq, Repr

/-- A sentence fixed for one of two offences in concurrence. -/
structure Fixing where
  offence : Offence
  months : Months
  deriving DecidableEq, Repr

/-- A range that speaks only of the sentence for its own offence. -/
def ifTwo (o : Offence) (n : Norm Case Months) : Norm Case Fixing :=
  { source := n.source, scope := n.scope, exceptions := n.exceptions
    deontic := match n.deontic with
      | .duty f => .duty fun s x => x.offence = o → f s x.months
      | .permission p => .permission fun s x => x.offence = o ∧ p s x.months }

/-- On the reading not taken (two offences) nothing collides: the range of the one does not touch a sentence fixed for the other. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo .first range216) (ifTwo .second range207b) s := by
  intro ⟨_, _, h⟩
  exact h ⟨.first, 12⟩ ⟨fun _ => ⟨by decide, by decide⟩, fun h' => Offence.noConfusion h'⟩

end BihLaw.Findings.Bih3637
