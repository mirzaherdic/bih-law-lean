import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2737 (rejected): permit for measuring emissions of a laboratory that no longer meets the conditions: it is withdrawn (čl. 55 st. 3) vs the ministry may withdraw it (čl. 57 st. 1)

Decided in MH-1974: no genuine conflict. FBiH Zakon o zaštiti zraka (Službene novine Federacije BiH 72/24).

**The reading taken: 'može oduzeti' allows the withdrawal and nothing else.** Čl. 57 st. 1 says who withdraws ('Federalno ministarstvo'), on whose
initiative and after what finding. It does not say that the ministry may leave a permit in force that another article orders withdrawn. So a withdrawal
honours both (`not_genuine`), also if either condition of čl. 55 st. 3 were enough (`not_genuine_either`). The same answer as in BIH-3421 ('može odbiti'
beside 'odbit će'). It is an inference from the act's words, not a clause.

**The reading not taken.** 'Može' as a choice to withdraw or not. With the inspector's initiative as a condition of čl. 57 the conditions cross and the
conflict is genuine (`conflict_if_choice`); with the initiative as a step of the procedure only, čl. 55 st. 3 is the narrower rule and prevails
(`settled_if_initiative_is_procedure`).
-/

namespace BihLaw.Findings.Bih2737

inductive Permit where
  /-- Of a legal person that measures for others (čl. 55). -/
  | laboratory
  /-- Of an operator for its own source (čl. 56 st. 2). -/
  | operator
  deriving DecidableEq, Repr

/-- A permit to measure emissions, with what the Federal Ministry has established. -/
structure Case where
  permit : Permit
  /-- 'na osnovu inicijative inspektora' -/
  initiative : Bool
  /-- 'prestane da ispunjava propisane uslove' -/
  lostConditions : Bool
  /-- 'ove poslove ne obavlja u skladu sa izdatim dozvolama i propisima iz čl. 33. i 34.' -/
  irregularWork : Bool
  deriving Repr

inductive Answer where
  | withdraw
  | leave
  deriving DecidableEq, Repr

/-- 'nakon utvrđivanja osnovanosti sumnje': one of the two irregularities is established. -/
def Founded (s : Case) : Prop := s.lostConditions = true ∨ s.irregularWork = true

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti zraka"
    gazette := "Službene novine Federacije BiH 72/24", article }

/-- čl. 55 st. 3: 'Dozvole za mjerenje emisije oduzet će se ako pravno lice prestane da ispunjava propisane uslove i ako se utvrdi da pravno lice ove
poslove ne obavlja u skladu sa izdatim dozvolama i propisima iz čl. 33. i 34. ovog Zakona.' Both conditions, as printed ('i ako'). -/
def mustWithdraw : Norm Case Answer :=
  { source := src "čl. 55 st. 3"
    scope := fun s => s.permit = .laboratory ∧ s.lostConditions = true ∧ s.irregularWork = true
    deontic := .duty fun _ a => a = .withdraw }

/-- The same paragraph if one of the conditions were enough. -/
def mustWithdrawEither : Norm Case Answer :=
  { mustWithdraw with scope := fun s => s.permit = .laboratory ∧ Founded s }

/-- čl. 57 st. 1: 'Federalno ministarstvo na osnovu inicijative inspektora, a nakon utvrđivanja osnovanosti sumnje, može oduzeti dozvolu iz čl. 55. i 56.
ovog Zakona.' Both kinds of permit. -/
def mayWithdraw : Norm Case Answer :=
  { source := src "čl. 57 st. 1"
    scope := fun s => s.initiative = true ∧ Founded s
    deontic := .permission fun _ a => a = .withdraw }

/-- The withdrawal čl. 57 st. 1 allows is what čl. 55 st. 3 orders. -/
theorem not_genuine : ¬ GenuineConflict mayWithdraw mustWithdraw :=
  fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha

theorem not_genuine_either : ¬ GenuineConflict mayWithdraw mustWithdrawEither :=
  fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha

/-! ## Controls: the reading not taken -/

/-- Čl. 57 st. 1 as a choice to withdraw or to leave the permit in force. -/
def withdrawOrLeave : Norm Case Answer := { mayWithdraw with deontic := .permission fun _ _ => True }

/-- On an inspector's initiative the ministry establishes that a laboratory has lost its equipment and measures against the rules. -/
def witness : Case := { permit := .laboratory, initiative := true, lostConditions := true, irregularWork := true }

theorem collide_if_choice : Collide withdrawOrLeave mustWithdraw witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    .leave, trivial, fun h => Answer.noConfusion h⟩

/-- The conditions cross: an operator's permit is under čl. 57 alone, a case without an inspector's initiative under čl. 55 alone. -/
theorem conflict_if_choice : GenuineConflict withdrawOrLeave mustWithdraw :=
  ⟨witness, collide_if_choice,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with permit := .operator }) ⟨rfl, Or.inl rfl⟩ (fun h => Permit.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with initiative := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The choice, with the initiative as a step of the procedure and not a condition. -/
def withdrawOrLeaveAnyCase : Norm Case Answer := { withdrawOrLeave with scope := Founded }

theorem settled_if_initiative_is_procedure : Settled mustWithdraw withdrawOrLeaveAnyCase :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h.2.1, { witness with permit := .operator }, Or.inl rfl, fun h => Permit.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2737
