import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3325, cross-check (MH-2498): the time to sue against the final ban of a peaceful assembly in Unsko-sanski kanton

Written from the claim and the articles in `corpus/`, before the first module was opened.

Zakon o slobodi mirnog okupljanja (Službeni glasnik Unsko-sanskog kantona 4/24) čl. 18 st. 5: 'Protiv rješenja iz stava (4) ovog člana
organizator može u roku od 3 dana od zaprimanja rješenja pokrenuti upravni spor kod nadležnog suda koji o tužbi odlučuje po hitnom postupku.'
FBiH Zakon o upravnim sporovima (Službene novine Federacije BiH 9/05) čl. 18: 'Upravni spor pokreće se tužbom.' 'Tužba se podnosi u roku od
30 dana od dana dostavljanja upravnog akta stranci koja podnosi tužbu.' Čl. 5: 'Upravne sporove rješava kantonalni sud …'. Čl. 25 st. 1: 'Nadležni sud
rješenjem će odbaciti tužbu ako utvrdi: • da je tužba neblagovremena (član 18.) …'.

Modelling choices.
* **Whose conduct.** For the organiser alone the two times are two ceilings, and an action within three days meets both
  (`no_collision_for_the_organiser`). They collide for the court that receives the action: a time to sue tells the court which
  actions are late, and a late one is rejected (čl. 25). On the tenth day the action is late by one law and in time by the other. So the
  conduct is what the court does with the action: take it as filed in time, or reject it as late.
* The cantonal law has no rejection rule of its own. That an action after its three days is late is an inference from 'u roku od 3 dana'; without
  it the time would mean nothing.
* **Čl. 18 of the federal law** has no 'ako zakonom nije drugačije određeno', though čl. 17 st. 1 and čl. 20 st. 1 of the same law make
  such room for other laws; so no `yields`. The cantonal law sends only to the Zakon o upravnom postupku for what it leaves open (čl. 3).
* 'Zaprimanje' and 'dostavljanje' are the same day: the day the organiser receives the decision. How days are counted does not matter for the tenth.
* **Scope of the federal law**: an act of a cantonal administrative body (čl. 4, 8) given at second instance, or at first instance where no
  appeal is allowed (čl. 9), and a plaintiff to whom it was delivered. Čl. 11 (no administrative dispute) is an exception. The 60 days
  of čl. 18 st. 3, for an attorney or ombudsman not served, are outside.
* **Priority**: laws of a canton and of the Federation are of two legal orders, so the narrower and later cantonal rule does not displace
  the federal one. Within one order it would (`settled_if_one_order`): that is the main objection.
-/

namespace BihLaw.Findings.Bih3325CrossCheck

/-- The decision the action attacks. -/
inductive Decision where
  /-- The Ministry's decision on the organiser's appeal against the ban of a peaceful assembly in Unsko-sanski kanton (čl. 17, 18 st. 1 to 4). -/
  | assemblyBanOnAppeal
  /-- Another administrative act given at second instance. -/
  | otherSecondInstance
  /-- A first-instance act against which the law allows no appeal. -/
  | firstInstanceFinal
  /-- A first-instance act open to appeal. -/
  | firstInstanceAppealable
  deriving DecidableEq, Repr

/-- Who sues. -/
inductive Plaintiff where
  /-- The organiser of the assembly, to whom the decision was delivered. -/
  | organiser
  /-- Another person to whom the act was delivered. -/
  | otherServed
  /-- An attorney's office or ombudsman to whom it was not delivered (čl. 18 st. 3). -/
  | notServed
  deriving DecidableEq, Repr

/-- An action received by the cantonal court (čl. 5). -/
structure Action where
  decision : Decision
  plaintiff : Plaintiff
  /-- Days from the day the plaintiff received the decision to the day of filing. -/
  day : Nat
  /-- One of the matters of čl. 11, in which no administrative dispute may be conducted. -/
  excludedMatter : Bool
  deriving Repr

/-- What the court does with the action as to its time. -/
inductive Ruling where
  | takenAsTimely
  | rejectedAsLate
  deriving DecidableEq, Repr

/-- The court applies a time of `n` days: it rejects as late what is filed after it and nothing else. -/
def AppliesTime (n : Nat) (a : Action) (r : Ruling) : Prop :=
  r = .rejectedAsLate ↔ n < a.day

/-- Čl. 18 st. 5 (quoted above). Conditions: the decision on the appeal against the ban (st. 4), and the organiser as plaintiff.
Compliant: the court rejects as late what is filed after three days. In force since 20. 2. 2024 (published 12. 2. 2024, čl. 35). -/
def cantonalTime : Norm Action Ruling :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o slobodi mirnog okupljanja",
                gazette := "Službeni glasnik Unsko-sanskog kantona 4/24", article := "čl. 18 st. 5" }
    enacted := 20240220
    scope := fun a => a.decision = .assemblyBanOnAppeal ∧ a.plaintiff = .organiser
    deontic := .duty (AppliesTime 3) }

def disputesLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnim sporovima",
    gazette := "Službene novine Federacije BiH 9/05", article }

/-- Čl. 18 st. 2 with čl. 25 st. 1 (quoted above), 4, 5, 8 and 9. Conditions: an act against which an administrative dispute is open, and a
plaintiff served with it. Exception: čl. 11. Compliant: the court rejects as late what is filed after 30 days. In force since
24. 2. 2005 (published 16. 2. 2005, čl. 78). -/
def federalTime : Norm Action Ruling :=
  { source := disputesLaw "čl. 18, čl. 5"
    enacted := 20050224
    scope := fun a => a.decision ≠ .firstInstanceAppealable ∧ a.plaintiff ≠ .notServed
    exceptions := [{ source := disputesLaw "čl. 11", holds := fun a => a.excludedMatter = true }]
    deontic := .duty (AppliesTime 30) }

/-- The organiser sues on day `d`. -/
def suit (d : Nat) : Action :=
  { decision := .assemblyBanOnAppeal, plaintiff := .organiser, day := d, excludedMatter := false }

theorem cantonal_applies (d : Nat) : cantonalTime.applies (suit d) :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem federal_applies (d : Nat) : federalTime.applies (suit d) := by
  refine ⟨⟨fun h => Decision.noConfusion h, fun h => Plaintiff.noConfusion h⟩, ?_⟩
  intro e he
  simp only [federalTime, List.mem_singleton] at he
  subst he
  simp [suit]

/-- The two laws collide exactly from the fourth to the thirtieth day. -/
theorem collide_iff (d : Nat) : Collide cantonalTime federalTime (suit d) ↔ 3 < d ∧ d ≤ 30 := by
  constructor
  · intro ⟨_, _, h⟩
    by_cases h3 : 3 < d
    · by_cases h30 : 30 < d
      · exact absurd ⟨⟨fun _ => h3, fun _ => rfl⟩, ⟨fun _ => h30, fun _ => rfl⟩⟩ (h .rejectedAsLate)
      · exact ⟨h3, Nat.le_of_not_lt h30⟩
    · have h30 : ¬ 30 < d := by omega
      exact absurd ⟨⟨fun e => Ruling.noConfusion e, fun k => absurd k h3⟩,
        ⟨fun e => Ruling.noConfusion e, fun k => absurd k h30⟩⟩ (h .takenAsTimely)
  · intro ⟨h3, h30⟩
    refine ⟨cantonal_applies d, federal_applies d, ?_⟩
    intro c ⟨hc, hf⟩
    have h : 30 < d := hf.1 (hc.2 h3)
    omega

theorem unsettled : ¬ Settled cantonalTime federalTime ∧ ¬ Settled federalTime cantonalTime :=
  unsettled_of_order_ne (by simp [cantonalTime, federalTime, disputesLaw]) (fun h => h) (fun h => h)

/-- The witness: the organiser receives the Ministry's decision that upholds the ban and sues in the cantonal court on the tenth day.
By the cantonal law the action is a week late and must be rejected; by the federal law it is in time and may not be. -/
theorem conflict : GenuineConflict cantonalTime federalTime :=
  ⟨suit 10, (collide_iff 10).2 ⟨by decide, by decide⟩, unsettled⟩

/-! ## Other readings -/

/-- The two times as limits on the organiser alone, whose conduct is the day of filing. -/
def organiserLimit (n : Nat) (m : Norm Action Ruling) : Norm Action Nat :=
  { source := m.source, enacted := m.enacted, scope := m.scope, exceptions := m.exceptions
    deontic := .duty fun _ day => day ≤ n }

theorem no_collision_for_the_organiser (a : Action) :
    ¬ Collide (organiserLimit 3 cantonalTime) (organiserLimit 30 federalTime) a :=
  fun h => h.2.2 0 ⟨Nat.zero_le _, Nat.zero_le _⟩

/-- The federal rule as if the canton had written it. -/
def federalTimeInCanton : Norm Action Ruling :=
  { federalTime with source := { federalTime.source with jurisdiction := .canton "Unsko-sanski" } }

/-- Within one legal order the narrower and later rule on assemblies would prevail. -/
theorem settled_if_one_order : Settled cantonalTime federalTimeInCanton := by
  have hs : MoreSpecific cantonalTime federalTimeInCanton := by
    refine ⟨?_, { suit 10 with decision := .otherSecondInstance }, ?_, ?_⟩
    · intro a ⟨h, h'⟩
      exact ⟨by rw [h]; exact fun e => Decision.noConfusion e, by rw [h']; exact fun e => Plaintiff.noConfusion e⟩
    · exact ⟨fun h => Decision.noConfusion h, fun h => Plaintiff.noConfusion h⟩
    · exact fun h => Decision.noConfusion h.1
  refine ⟨⟨.specialis, rfl, rfl, rfl, hs⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact h.2.2.2.elim fun t ⟨hc, hf⟩ => hf (hs.1 t hc)
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    simp [PrevailsBy, StateConstitutionOver, cantonalTime, federalTimeInCanton, federalTime, disputesLaw, Rank.Above,
      Rank.level] at h
  | express => simp [PrevailsBy, cantonalTime, federalTimeInCanton, federalTime] at h

end BihLaw.Findings.Bih3325CrossCheck
