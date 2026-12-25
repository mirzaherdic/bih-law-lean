import BihLaw.Defects

/-!
# BIH-2140: reporting a change within 15 days from the day it occurred, FBiH law 14/09 on social protection čl. 24 st. 2 (rejected)

* 14/09 (Službene novine Federacije BiH 14/09) čl. 24 st. 2: 'Korisnik prava, prema ovom Zakonu, dužan je u roku od 15 dana od dana nastale promjene prijaviti
  svaku promjenu koja utiče na korištenje, obim i prestanak tih prava.'
* čl. 25 item 2: a benefit is returned if the person obtained it 'zato što nije prijavilo nastale promjene …, a znalo je ili moralo znati za te promjene'.

**The candidate** took a change in another person's circumstances (a child finds work) that the beneficiary neither knew nor had to know of until the 15 days had
passed, and held that no report could then be in time.

**The duty presupposes knowledge.** To report ('prijaviti') is to pass on what one knows; a duty to do so is addressed to whoever knows or has to know of the
change. The law attaches its own consequence for the omission, repayment, only to that person (čl. 25 item 2). So read, the duty governs a change the beneficiary
knew or had to know of while the 15 days ran, and it can always be met (`not_defect`). The starting day stays the day of the change: who learns of it on the tenth
day has five days left.

**No provision makes the report impossible on the literal reading either.** Taken literally ('svaku promjenu') the duty also governs the unknown change, but then
what stands in the way is only that the person does not know, a fact about the person and not a rule of law. In BIH-1993 the prescribed form must hold a finding
that does not exist yet; here čl. 24 asks for no paper and no finding. A duty is not impossible because the person bound lacks knowledge (BIH-0931).
`impossible_if_unknown_governed` shows that both steps are needed for the defect: the literal scope, and knowledge added as a condition of compliance.

The fine of čl. 98a of the law of 1999 needs fault (Zakon o prekršajima čl. 2 st. 2 and 3), so the unknown change is not punished either.
-/

namespace BihLaw.Findings.Bih2140

open BihLaw

/-- A change that affects the use, extent or end of a right. Days from any common start. -/
structure Change where
  /-- 'koja utiče na korištenje, obim i prestanak tih prava' -/
  affectsRight : Bool
  /-- the day it occurred -/
  occurred : Nat
  /-- the first day, not before the change, on which the beneficiary knew or had to know of it: days after `occurred`; `none` if never -/
  knownAfter : Option Nat
  deriving Repr

/-- Which changes the duty governs. -/
inductive Reading where
  /-- those the beneficiary knew or had to know of while the 15 days ran: the reading taken -/
  | knowable
  /-- all, known or not: 'svaku promjenu' taken literally -/
  | everyChange
  deriving DecidableEq, Repr

def Governs : Reading → Change → Prop
  | .knowable, s => ∃ k, s.knownAfter = some k ∧ k ≤ 15
  | .everyChange, _ => True

/-- 'u roku od 15 dana od dana nastale promjene' -/
def InTime (s : Change) (day : Nat) : Prop := s.occurred ≤ day ∧ day ≤ s.occurred + 15

/-- The beneficiary knew or had to know of the change by `day`. -/
def KnownBy (s : Change) (day : Nat) : Prop := ∃ k, s.knownAfter = some k ∧ s.occurred + k ≤ day

/-- 14/09 čl. 24 st. 2 (quoted above). Conditions: a change that affects the right, governed on the reading `r`. Conduct: the day of the report. Compliant: within
15 days of the change and, though no provision says so, not before the person could know of it. -/
def report (r : Reading) : Norm Change Nat :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o izmjenama i dopunama Zakona o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
        gazette := "Službene novine Federacije BiH 14/09", article := "čl. 24 st. 2" }
    enacted := 20090312
    scope := fun s => s.affectsRight = true ∧ Governs r s
    deontic := .duty fun s day => InTime s day ∧ KnownBy s day }

/-- Every change the duty governs can be reported in time, on the day the beneficiary knows of it, even if a report needs knowledge. -/
theorem not_defect : ¬ ImpossibleDuty (report .knowable) := by
  refine not_impossibleDuty_of_meetable (n := report .knowable) rfl fun s h => ?_
  obtain ⟨k, hk, hle⟩ := h.1.2
  exact ⟨s.occurred + k, ⟨Nat.le_add_right _ _, Nat.add_le_add_left hle _⟩, k, hk, Nat.le_refl _⟩

/-- The candidate's case: a change learned of after 90 days. It is a defect only if the duty governs unknown changes **and** a report before knowledge is
counted as impossible. -/
theorem impossible_if_unknown_governed : ImpossibleDuty (report .everyChange) := by
  refine ⟨⟨true, 0, some 90⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, fun day hc => ?_⟩
  obtain ⟨⟨_, h1⟩, k, hk, h2⟩ := hc
  have h1 : day ≤ 0 + 15 := h1
  have h2 : 0 + k ≤ day := h2
  have : 90 = k := Option.some.inj hk
  omega

/-- What the article itself asks, a report within 15 days, leaves such a day for every change, known or not. -/
theorem in_time_exists (s : Change) : ∃ day, InTime s day :=
  ⟨s.occurred, Nat.le_refl _, Nat.le_add_right _ _⟩

/-- The candidate's case lies outside the duty on the reading taken. -/
theorem unknown_not_governed : ¬ (report .knowable).applies ⟨true, 0, some 90⟩ := by
  intro h
  obtain ⟨k, hk, hle⟩ := h.1.2
  have : 90 = k := Option.some.inj hk
  omega

end BihLaw.Findings.Bih2140
