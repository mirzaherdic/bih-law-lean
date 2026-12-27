import BihLaw.Defeasible

/-!
# BIH-3531, blind cross-check (MH-2546)

Independent second formalization, from the claim and the corpus text only. Čl. 187 st. 2 and čl. 146 st. 2 both punish the parent who by serious
threats makes the own child beg and takes it to the place of begging. The court must keep to the range of the offence (čl. 52 st. 1); here no
sentence is in both, unless there are grounds to mitigate (čl. 53, 54), which the situation says.
-/

namespace BihLaw.Findings.Bih3531CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The main punishment for the one offence (čl. 44 st. 1, 2 and 4). -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- Prison alone, between two limits in months. -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- What is done with the child. -/
inductive Handling where
  /-- one of the acts of čl. 146 st. 1: 'vrbuje, preveze, prebaci, preda, proda, kupi, posreduje u prodaji, sakriva, drži ili prihvati' -/
  | traffickingAct
  /-- none of them -/
  | none
  deriving DecidableEq

/-- What the child is used for. -/
inductive Purpose where
  /-- 'prosjačenje' -/
  | begging
  /-- another exploitation of čl. 146 st. 1, not among the acts of čl. 187 st. 2 (as the taking of organs) -/
  | otherExploitation
  /-- none; the child is ill-treated ('zlostavlja') -/
  | illTreatmentOnly
  deriving DecidableEq

structure Situation where
  /-- the person is under eighteen (čl. 123 st. 1 tač. 7) -/
  child : Bool
  handling : Handling
  purpose : Purpose
  /-- the child is made to do it against its will ('prinuđava') -/
  compelled : Bool
  /-- a means of čl. 146 st. 2: 'primjenom sile, ozbiljne prijetnje ili drugim oblicima prinude, …' -/
  graveMeans : Bool
  /-- the court finds grounds to mitigate (čl. 53) -/
  mitigated : Bool

/-- Čl. 187 st. 2: 'Roditelj, usvojilac, staralac ili drugo lice koje zlostavlja dijete ili ga prinuđava na pretjeran rad … ili na
prosjačenje, … kazniće se kaznom zatvora od šest mjeseci do pet godina.' 'Drugo lice' lets in every offender. With grounds to mitigate a fine
may take the place of prison (čl. 54 st. 1 tač. 7). -/
def forcedBegging : Norm Situation Penalty where
  source := kz "čl. 187 st. 2, čl. 52 st. 1"
  scope s := s.child = true ∧ ((s.purpose = .begging ∧ s.compelled = true) ∨ s.purpose = .illTreatmentOnly)
  deontic := .duty fun s p => Prison 6 60 p ∨ (s.mitigated = true ∧ p = .fine)

/-- Čl. 146 st. 2: 'Ko djelo iz stava 1. ovog člana izvrši primjenom sile, ozbiljne prijetnje ili drugim oblicima prinude, … kazniće se
kaznom zatvora najmanje osam godina.' St. 1: 'Ko vrbuje, preveze, prebaci, … drži ili prihvati dijete radi iskorištavanja ili eksploatacije
njegovog rada, … prisiljavanje na prosjačenje, …'. The maximum is the general one, thirty years (čl. 46 st. 1). With grounds to mitigate the
sentence may go down to five years (čl. 54 st. 1 tač. 2; čl. 146 is not among the offences of čl. 54 st. 3). -/
def childTrafficking : Norm Situation Penalty where
  source := kz "čl. 146 st. 2, čl. 146 st. 1, čl. 52 st. 1"
  scope s := s.child = true ∧ s.handling = .traffickingAct ∧ s.purpose ≠ .illTreatmentOnly ∧ s.graveMeans = true
  deontic := .duty fun s p => Prison (if s.mitigated then 60 else 96) 360 p

/-- A father drives his nine-year-old son every day to a crossroads in another town so that he begs there, and makes him do it by seriously
threatening to beat him. There are no grounds to mitigate. -/
def witness : Situation :=
  { child := true, handling := .traffickingAct, purpose := .begging, compelled := true, graveMeans := true, mitigated := false }

/-- Only čl. 187: the parent ill-treats the child, with no exploitation. -/
def illTreatment : Situation := { witness with handling := .none, purpose := .illTreatmentOnly }

/-- Only čl. 146: the child is taken away by force for its organs. -/
def organs : Situation := { witness with purpose := .otherExploitation }

/-- The conditions cross, and no clause gives one article priority. -/
theorem unsettled : ¬ Settled forcedBegging childTrafficking ∧ ¬ Settled childTrafficking forcedBegging :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := illTreatment)
      (by simp [forcedBegging, illTreatment, witness]) (by simp [childTrafficking, illTreatment, witness]))
    (not_moreSpecific_of (t := organs)
      (by simp [childTrafficking, organs, witness]) (by simp [forcedBegging, organs, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The father forces his child to beg (čl. 187 st. 2) and takes it there for that end by a serious threat (čl. 146 st. 1 and 2). At most five
years and at least eight: no sentence honours both. -/
theorem conflict : GenuineConflict forcedBegging childTrafficking := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, unsettled⟩
  · simp [forcedBegging, witness]
  · simp [childTrafficking, witness]
  · rintro (_ | m) ⟨h, h'⟩
    · exact h'
    · simp [Prison, witness] at h h'
      omega

/-- Control: with grounds to mitigate, exactly five years honour both, so the duties collide only without them. -/
theorem no_clash_if_mitigated (s : Situation) (h : s.mitigated = true) : ¬ Collide forcedBegging childTrafficking s := by
  intro hc
  exact hc.2.2 (.prison 60) ⟨Or.inl (by simp [Prison]), by simp [h, Prison]⟩

/-- Čl. 187 st. 2 cut down to forced begging, in the cases where one of the acts and means of čl. 146 st. 2 is present. -/
def beggingAlone : Norm Situation Penalty :=
  { forcedBegging with
    scope := fun s => s.child = true ∧ s.purpose = .begging ∧ s.compelled = true ∧ s.handling = .traffickingAct ∧ s.graveMeans = true }

/-- Control: if every parent who forces the own child to beg also 'drži' it, and all force is a means of čl. 146 st. 2, the begging limb
compared alone would be the special rule. The paragraph has one range for all its acts and the articles are compared whole, so the finding does
not take this reading. -/
theorem settled_if_begging_alone : Settled beggingAlone childTrafficking :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2.2.1, by simp [h.2.1], h.2.2.2.2⟩, organs,
      by simp [childTrafficking, organs, witness], by simp [beggingAlone, organs, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 56 st. 1), a sentence in each range would honour both. The finding reads it as one: the same child
is exploited by the same begging under the same threats. -/
theorem no_collision_if_two : ∃ a b : Penalty, Prison 6 60 a ∧ Prison 96 360 b :=
  ⟨.prison 60, .prison 96, by simp [Prison], by simp [Prison]⟩

end BihLaw.Findings.Bih3531CrossCheck
