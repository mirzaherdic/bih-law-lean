import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2713 (rejected): flat in the community of old people with support of degree III: an assistant in the night shift (rulebook 96/23 čl. 96 st. 2) vs support of degree III does not include night support (čl. 43 st. 4)

Formalized in MH-3078. No collision: `not_genuine`.

Pravilnik o minimalnim standardima … (Službene novine Federacije BiH 96/23):
* čl. 96 st. 1, 2: for old and infirm persons in organised housing, a table with assistants for all four degrees of support; 'Standardi utvrđeni za poslove
  podrške … odnose se samo na dnevnu smjenu, dok je u noćnoj smjeni potrebno osigurati najmanje jednog asistenta u organizovanom stanovanju po svakoj
  stambenoj jedinici.'
* čl. 43 st. 4: 'Podrška III stepena iz tačke c) stav (1) ovoga člana osigurava se djelimično u trajanju do najviše 12 sati dnevno, te ne uključuje noćnu
  podršku.'

**The reading.** Čl. 43 says what a resident receives by the degree of support; 'ne uključuje' leaves night support out of that service. It forbids nobody's
presence in the flat. Čl. 96 st. 2 is about the staff of a flat, whatever its residents' degree. Grounds: čl. 42 st. 1 has services given in organised
housing 'tokom 24 sata dnevno'; čl. 77 st. 4 lets an institution have more staff than the standards; čl. 96 st. 1 itself lists degrees III and IV, and st. 2
makes no distinction. So an assistant is there at night and the residents' own support stays at 12 hours by day. An inference, not a clause.

**Against it**: for degree II čl. 43 st. 3 counts the night duty ('noćno dežurstvo, odnosno fizičko prisustvo dežurnog radnika') as part of the support, and
čl. 93 and 94 put the night rule after degree I only. Read as a ban on any worker at night, čl. 43 st. 4 would collide with čl. 96 st. 2 and nothing would
order them (`genuine_if_ban`).
-/

namespace BihLaw.Findings.Bih2713

open BihLaw

inductive Degree where
  | first
  | second
  | third
  | fourth
  deriving DecidableEq, Repr

/-- A unit in which residents of one degree of support live. -/
structure Housing where
  /-- Old and infirm persons (čl. 37 st. 1 tač. d). -/
  old : Bool
  /-- A flat of organised housing in the community (čl. 42). -/
  organisedHousing : Bool
  degree : Degree
  deriving DecidableEq, Repr

/-- What the institution provides there. -/
structure Provision where
  /-- Assistants in the flat in the night shift, 19.00 to 07.00 (čl. 33). -/
  nightAssistants : Nat
  /-- Hours of support a day given to each resident. -/
  supportHours : Nat
  /-- Night support is given to the residents as part of their degree. -/
  nightSupport : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o minimalnim standardima za pružanje usluga socijalnog zbrinjavanja i socijalne podrške u ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/23", article }

/-- Čl. 96 st. 2 (quoted above). Conditions encoded: old and infirm persons; organised housing; any degree. Compliant: at least one assistant at night. -/
def nightShift : Norm Housing Provision :=
  { source := src "čl. 96 st. 2"
    enacted := 20231214
    scope := fun h => h.old = true ∧ h.organisedHousing = true
    deontic := .duty fun _ p => 1 ≤ p.nightAssistants }

/-- Čl. 43 st. 4 (quoted above), for every form of the service (čl. 43 st. 1). Conditions encoded: degree III. Compliant: at most 12 hours of support a day,
and no night support as part of it. -/
def degreeThree : Norm Housing Provision :=
  { source := src "čl. 43 st. 4"
    enacted := 20231214
    scope := fun h => h.degree = .third
    deontic := .duty fun _ p => p.supportHours ≤ 12 ∧ p.nightSupport = false }

/-- An assistant in the flat at night and 12 hours of support by day honour both. -/
theorem not_genuine : ¬ GenuineConflict nightShift degreeThree :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨1, 12, false⟩ ⟨Nat.le_refl 1, Nat.le_refl 12, rfl⟩

/-! ## Control: the other reading -/

/-- Čl. 43 st. 4 as a ban on any assistant at night. -/
def noNightStaff : Norm Housing Provision :=
  { degreeThree with deontic := .duty fun _ p => p.supportHours ≤ 12 ∧ p.nightAssistants = 0 }

/-- A flat of old people who all need support of degree III. -/
def flat : Housing := { old := true, organisedHousing := true, degree := .third }

/-- So read, the two collide; each covers cases the other does not, in one act. -/
theorem genuine_if_ban : GenuineConflict nightShift noNightStaff :=
  ⟨flat, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, by
      intro p ⟨h1, _, h2⟩
      have h1 : 1 ≤ p.nightAssistants := h1
      omega⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { flat with degree := .first }) ⟨rfl, rfl⟩ (fun h => Degree.noConfusion h))
      (not_moreSpecific_of (t := { flat with old := false }) rfl (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2713
