import BihLaw.Defeasible

/-!
# BIH-2156, cross-check (MH-1944)

Second formalization, written from čl. 2, 10, 14, 72, 79, 94, 111 and 112 without the first module.

**Who is meant.** 'Maloljetnik' goes by the age at the time of the offence (čl. 2 st. 3), and the law applies to
adults tried for what they did as juveniles (čl. 10 st. 2, čl. 72 st. 1, below 23). So the 'maloljetnik' of a joint
procedure (čl. 79 st. 6) can be 21 or 22 when tried.

**Priority.** The conditions cross: čl. 72 st. 2 also covers a separate procedure, čl. 79 st. 6 also a juvenile below 21.
'Uvijek' names no other provision; čl. 111 st. 1 itself says 'uvijek' and čl. 72 st. 2 still switches it off. Two readings
would decide the pair, in opposite directions, and the text names neither: čl. 79 st. 6 calls the articles up only within
their own limits (`no_conflict_if_within_limits`), or its 'uvijek' displaces čl. 72 st. 2, which would be one of the
'ostale odredbe' (`settled_if_always_overrides`).
-/

namespace BihLaw.Findings.Bih2156CrossCheck

open BihLaw

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20",
    article := article }

/-- Provisions of the law that a court applies or not. -/
inductive Provision where
  | art76 | art81_3 | art82 | art94 | art111 | art112
  /-- any other provision -/
  | other
  deriving DecidableEq

/-- One accused in a criminal procedure. Ages in completed years. -/
structure Case where
  ageAtOffence : Nat
  ageAtStart : Nat
  ageAtTrial : Nat
  /-- a single procedure with an adult co-offender (čl. 79 st. 2) -/
  joint : Bool

/-- The court's conduct: which provisions it applies to this accused. -/
abbrev Conduct := Provision → Prop

/-- Čl. 72 st. 1: "osobama koje su učinile krivično djelo kao maloljetnici, a u vrijeme pokretanja postupka, odnosno
suđenja nisu imale navršene 23 godine života"; juvenile by čl. 2 st. 3 (16 to 18 at the time of the offence). -/
def Governed (s : Case) : Prop :=
  16 ≤ s.ageAtOffence ∧ s.ageAtOffence < 18 ∧ s.ageAtStart < 23 ∧ s.ageAtTrial < 23

/-- Čl. 72 st. 2: "u vrijeme pokretanja postupka, odnosno suđenja napunio 21 godinu života". -/
def Turned21 (s : Case) : Prop := 21 ≤ s.ageAtStart ∨ 21 ≤ s.ageAtTrial

/-- Čl. 72 st. 2: "Odredbe člana 76., člana 81. stav (3) i čl. 82., 94., 111. i 112. ovog zakona ne primjenjuju se u
postupku prema učinitelju koji je … napunio 21 godinu života." -/
def notApplied : Norm Case Conduct :=
  { source := source "čl. 72 st. 2"
    scope := fun s => Governed s ∧ Turned21 s
    deontic := .duty fun _ c => ∀ p, p ≠ .other → ¬ c p }

/-- Čl. 79 st. 6: "Kad se provodi jedinstven postupak za maloljetnika i punoljetne učinitelje u pogledu maloljetnika
uvijek će se primijenjivati odredbe čl. od 76. do 78., čl. od 81. do 86., čl. 89., 90. i 92., čl. od 94. do 103., član 110.
stav (3) i čl. 111., 112., 115. i 119. ovog zakona". All six provisions of čl. 72 st. 2 are in the list. -/
def alwaysApplied : Norm Case Conduct :=
  { source := source "čl. 79 st. 6"
    scope := fun s => Governed s ∧ s.joint = true
    deontic := .duty fun _ c => ∀ p, p ≠ .other → c p }

/-- 17 at the time of the offence, 21 when the procedure starts, 22 at the trial, together with an adult. -/
def witness : Case := ⟨17, 21, 22, true⟩

theorem unsettled : ¬ Settled notApplied alwaysApplied ∧ ¬ Settled alwaysApplied notApplied :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨17, 21, 22, false⟩)
      (by simp [notApplied, Governed, Turned21]) (by simp [alwaysApplied]))
    (not_moreSpecific_of (t := ⟨17, 17, 18, true⟩)
      (by simp [alwaysApplied, Governed]) (by simp [notApplied, Turned21]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Whether to apply čl. 111 (the public is excluded): čl. 72 st. 2 says no, čl. 79 st. 6 says always. -/
theorem conflict : GenuineConflict notApplied alwaysApplied := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled⟩
  · simp [Norm.applies, notApplied, Governed, Turned21, witness]
  · simp [Norm.applies, alwaysApplied, Governed, witness]
  · intro c ⟨hn, ha⟩
    exact hn .art111 (by decide) (ha .art111 (by decide))

/-! ## The readings not taken -/

/-- Čl. 72 st. 2 read as an exception of čl. 79 st. 6 as well. -/
def appliedWithinLimits : Norm Case Conduct :=
  { alwaysApplied with exceptions := [⟨source "čl. 72 st. 2", Turned21⟩] }

theorem no_conflict_if_within_limits : ¬ GenuineConflict notApplied appliedWithinLimits := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact hb.2 _ (List.mem_singleton.2 rfl) ha.1.2

/-- 'Uvijek' read as a clause against the act's other provisions. -/
def overriding : Norm Case Conduct :=
  { alwaysApplied with overrides := fun src => src.act = (source "").act }

theorem settled_if_always_overrides : Settled overriding notApplied := by
  refine ⟨⟨.express, rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    exact not_moreSpecific_of (a := notApplied) (b := overriding) (t := ⟨17, 21, 22, false⟩)
      (by simp [notApplied, Governed, Turned21]) (by simp [overriding, alwaysApplied]) h.2.2
  | posterior => exact h.2.2.1 rfl
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express =>
    rcases h with h | ⟨h, _⟩ <;> exact h

end BihLaw.Findings.Bih2156CrossCheck
