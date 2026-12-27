import BihLaw.Defeasible

/-!
# BIH-3727 (rejected): RS strike in an activity of general interest: the dispute must be brought to the Agency (Zakon o mirnom rješavanju radnih sporova čl. 32, 33 st. 1) vs it may be brought before a conciliation body (Zakon o štrajku čl. 7 st. 2)

Rejected in MH-2471: no reading leaves a genuine conflict.

* Disputes law (91/16, published 28. 10. 2016, in force on the eighth day, čl. 55) čl. 32: 'U djelatnostima od opšteg interesa, utvrđenim zakonom, ili u djelatnostima
  u kojima bi prekid rada mogao da ugrozi život i zdravlje ljudi ili da nanese štetu većih razmjera strane u kolektivnom pravnom i interesnom sporu dužne su da podnesu
  prijedlog Agenciji za mirno rješavanje nastalog spora.' Čl. 33 st. 1: within five days of the start of the dispute.
* Strike law čl. 7 st. 2, as 23/20 čl. 4 wrote it (published 13. 3. 2020, in force on the eighth day): 'Ako se spor ne riješi u roku od osam dana od početka štrajka,
  strane u sporu mogu pozvati da u rješavanju spora učestvuje predstavnik organa Republike … ili mogu iznijeti spor pred posebno tijelo za mirenje, u skladu sa zakonom
  kojim se uređuje mirno rješavanje radnih sporova.'

**Reading taken.** The power is given 'u skladu sa' the disputes law, so it does not free the parties from what that law orders for activities of general interest. The history
points the same way: 23/20 čl. 6 deleted čl. 14 of the strike law, which had its own five-day duty to conciliate in those activities (gazette page of 111/08), after
the disputes law had laid down the same duty, and sent the reader to that law. This is an inference: the words are no clause 'osim ako'. Then nothing collides (`not_genuine`).

**The literal reading** (the parties may stay away from conciliation in every strike) collides with čl. 32, but is no defect either: the strike law's rule is later and čl. 32 is
not narrower, since it also covers disputes without a strike (`settled_if_literal`).
-/

namespace BihLaw.Findings.Bih3727

/-- *Lex posterior* settles two laws of an entity or the District when the earlier one is not the narrower and no clause orders them. -/
theorem settled_of_later {S C : Type} {a b : Norm S C} (hj : a.source.jurisdiction ≠ .state) (hr : a.source.rank = .law)
    (hpost : PrevailsBy .posterior a b) (hspec : ¬ MoreSpecific b a) (hya : ∀ src, ¬ a.yields src)
    (hob : ∀ src, ¬ b.overrides src) (hout : ∀ src, ¬ b.outranks src) : Settled a b := by
  refine ⟨⟨.posterior, rfl, hpost⟩, fun β h => ?_⟩
  have hr' : b.source.rank = .law := hpost.2.1.symm.trans hr
  cases β with
  | specialis => exact hspec h.2.2
  | posterior => exact Nat.lt_asymm h.2.2.2.2 hpost.2.2.2.2
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _, _⟩ | h
    · rw [hr, hr'] at h; exact absurd h (by decide)
    · exact hj (hpost.1.trans h)
    · exact hout _ h
  | express =>
    rcases h with h | h
    · exact hya _ h
    · exact hob _ h.1

/-- An unresolved collective dispute, legal or of interests, between a union or strike committee and an employer in Republika Srpska. -/
structure Dispute where
  /-- An activity of general interest, or one whose interruption could endanger life and health or do great damage. -/
  generalInterest : Bool
  /-- A strike is under way. -/
  strike : Bool
  /-- Days since the strike began. -/
  strikeDays : Nat
  deriving Repr, DecidableEq

/-- What a party does about conciliation. -/
inductive Step where
  | proposesConciliation
  | staysAway
  deriving Repr, DecidableEq

/-- Čl. 32 with čl. 33 st. 1 (quoted above). Condition: an activity of general interest or a dangerous one. Compliant: the proposal is made. -/
def mustPropose : Norm Dispute Step :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o mirnom rješavanju radnih sporova",
                gazette := "Službeni glasnik Republike Srpske 91/16", article := "čl. 32, čl. 33 st. 1" }
    enacted := 20161105
    scope := fun d => d.generalInterest = true
    deontic := .duty fun _ c => c = .proposesConciliation }

/-- Čl. 7 st. 2 (quoted above), literally. Conditions: a strike that has lasted eight days without a settlement. Permitted: to go to conciliation or not. -/
def mayProposeLiteral : Norm Dispute Step :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o štrajku",
                gazette := "Službeni glasnik Republike Srpske 111/08, 23/20", article := "čl. 7 st. 2" }
    enacted := 20200321
    scope := fun d => d.strike = true ∧ 8 ≤ d.strikeDays
    deontic := .permission fun _ _ => True }

/-- The reading taken: 'u skladu sa zakonom kojim se uređuje mirno rješavanje radnih sporova' leaves the disputes law's duty in place where it exists. -/
def mayPropose : Norm Dispute Step :=
  { mayProposeLiteral with
    exceptions := [{ source := mayProposeLiteral.source, holds := fun d => d.generalInterest = true }] }

/-- Hospital workers have been on strike for nine days; nobody has gone to the Agency. -/
def witness : Dispute := { generalInterest := true, strike := true, strikeDays := 9 }

theorem not_genuine : ¬ GenuineConflict mayPropose mustPropose :=
  fun ⟨_, h⟩ => h.1.1.2 _ (List.Mem.head _) h.1.2.1.1

/-- Read literally, the two do collide. -/
theorem collide_if_literal : Collide mayProposeLiteral mustPropose witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
   .staysAway, trivial, fun h => Step.noConfusion h⟩

/-- Čl. 32 is not the narrower rule: it covers a dispute without a strike. -/
theorem duty_not_narrower : ¬ MoreSpecific mustPropose mayProposeLiteral :=
  not_moreSpecific_of (t := { generalInterest := true, strike := false, strikeDays := 0 }) rfl (fun h => Bool.noConfusion h.1)

/-- Then the later strike law prevails, and the collision is no defect. -/
theorem settled_if_literal : Settled mayProposeLiteral mustPropose :=
  settled_of_later (by decide) rfl ⟨rfl, rfl, by decide, by decide, by decide⟩ duty_not_narrower
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_if_literal : ¬ GenuineConflict mayProposeLiteral mustPropose :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled_if_literal) h

end BihLaw.Findings.Bih3727
