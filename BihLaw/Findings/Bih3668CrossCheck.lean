import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3668, cross-check (MH-2717)

Second formalization, written without reading `BihLaw.Findings.Bih3668` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Law** (Službeni glasnik Brčko distrikta BiH 44/11):

* čl. 72 st. 2: "Odredbe članova 76, 81 stava 3, 82, 94, 111 i 112 ovog zakona ne primjenjuju se u postupku prema
  učiniocu koji je u vrijeme pokretanja postupka, odnosno suđenja napunio 21 godinu života."
* čl. 72 st. 1: "Odredbe ovog zakona primjenjuju se u postupku prema licima koja su učinila krivično djelo kao
  maloljetnici, a u vrijeme pokretanja postupka, odnosno suđenja nisu navršila 23 godine života …"
* čl. 79 st. 6: "Kada se provodi jedinstven postupak za maloljetnika i punoljetne učinioce, u pogledu maloljetnika
  uvijek se primjenjuju odredbe članova od 76 do 78, od 81 do 86, 89, 90, 92, od 94 do 103, 110 stav 3, 111, 112, 115
  i 119 ovog zakona, a ostale odredbe ovog zakona ukoliko njihova primjena nije u suprotnosti s vođenjem jedinstvenog
  postupka."
* čl. 79 st. 2: "… postupak prema maloljetniku može se spojiti s postupkom protiv punoljetnog lica …"
* čl. 111 st. 1: "Kada se sudi maloljetniku, javnost je uvijek isključena."
* čl. 2 st. 3: "Maloljetnik je dijete koje je u vrijeme izvršenja krivičnog djela navršilo 14 godina, a nije navršilo
  18 godina života …": who is a juvenile depends on the age at the time of the offence, so a person of 22 tried
  for an offence committed at 17 is still "the juvenile" of čl. 79 st. 6.
* čl. 68: "Punoljetnom licu koje je navršilo 21 godinu života ne može se suditi za krivično djelo koje je učinilo kao
  mlađi maloljetnik.": in both scopes only offences committed at 16 or 17 are left once the person is 21.

*Conduct.* Whether the court applies čl. 111 to that person. The conduct is not whether the trial is public: the
criminal procedure law may close a trial on other grounds.

*Readings.* No clause orders the two articles. Two readings would remove the conflict and are proved as controls:
"uvijek" as words of priority over čl. 72 st. 2 (`settled_if_always_overrides`), and čl. 72 st. 2 as a condition the
listed articles bring with them, or as one of the "other provisions" of čl. 79 st. 6, compatible with a joint trial
(`no_collision_if_limit_comes_along`).
-/

namespace BihLaw.Findings.Bih3668CrossCheck

open BihLaw

def zakon (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 44/11", article }

/-- A person is tried for an offence. Ages are completed years. -/
structure Situation where
  ageAtOffence : Nat
  /-- when the proceedings are opened (čl. 75) -/
  ageAtStart : Nat
  ageAtTrial : Nat
  /-- one procedure for this person and adult offenders (čl. 79 st. 2 and 6) -/
  jointWithAdult : Bool
  deriving Repr, DecidableEq

/-- What the court does with čl. 111 (closed trial) as regards that person. -/
inductive Conduct where
  | applies111 | doesNotApply111
  deriving Repr, DecidableEq

/-- The procedure of this law against a juvenile: čl. 2 st. 3 (14 to 17 at the offence), čl. 72 st. 1 (not yet 23),
and čl. 68 (no trial at 21 for an offence committed before 16). -/
def TriedAsJuvenile (s : Situation) : Prop :=
  (14 ≤ s.ageAtOffence ∧ s.ageAtOffence < 18) ∧ (s.ageAtStart < 23 ∧ s.ageAtTrial < 23) ∧
    (16 ≤ s.ageAtOffence ∨ s.ageAtTrial < 21)

/-- Čl. 72 st. 2: the offender "koji je u vrijeme pokretanja postupka, odnosno suđenja napunio 21 godinu života". -/
def notAfter21 : Norm Situation Conduct :=
  { source := zakon "čl. 72 st. 2",
    scope := fun s => TriedAsJuvenile s ∧ (21 ≤ s.ageAtStart ∨ 21 ≤ s.ageAtTrial),
    deontic := .duty fun _ c => c = .doesNotApply111 }

/-- Čl. 79 st. 6: one procedure for the juvenile and adult offenders; čl. 111 is always applied. -/
def alwaysInJoint : Norm Situation Conduct :=
  { source := zakon "čl. 79 st. 6",
    scope := fun s => TriedAsJuvenile s ∧ s.jointWithAdult = true,
    deontic := .duty fun _ c => c = .applies111 }

/-- Offence at 17, proceedings opened at 21, trial at 22, joined with those against an adult. -/
def witness : Situation :=
  { ageAtOffence := 17, ageAtStart := 21, ageAtTrial := 22, jointWithAdult := true }

/-- The same person tried alone: only čl. 72 st. 2. -/
def alone : Situation := { witness with jointWithAdult := false }

/-- A person of 18 tried with an adult: only čl. 79 st. 6. -/
def under21 : Situation := { witness with ageAtStart := 17, ageAtTrial := 18 }

/-- Every person in both scopes is caught between the two orders. -/
theorem collide_of (s : Situation) (ha : notAfter21.scope s) (hb : alwaysInJoint.scope s) :
    Collide notAfter21 alwaysInJoint s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb,
    fun c h => by have h1 : c = .doesNotApply111 := h.1; have h2 : c = .applies111 := h.2; rw [h1] at h2; cases h2⟩

theorem not_narrower_after21 : ¬ MoreSpecific notAfter21 alwaysInJoint :=
  not_moreSpecific_of (t := alone) (by simp [notAfter21, TriedAsJuvenile, alone, witness])
    (by simp [alwaysInJoint, alone])

theorem not_narrower_joint : ¬ MoreSpecific alwaysInJoint notAfter21 :=
  not_moreSpecific_of (t := under21) (by simp [alwaysInJoint, TriedAsJuvenile, under21, witness])
    (by simp [notAfter21, under21])

/-- The person committed the offence at 17 and is 21 when the proceedings are opened and 22 at the trial, which is
joined with that of an adult. Čl. 72 st. 2 forbids and čl. 79 st. 6 orders the use of čl. 111. The conditions cross
(a person over 21 tried alone; a person under 21 tried with an adult), so neither is the special rule. -/
theorem conflict : GenuineConflict notAfter21 alwaysInJoint :=
  ⟨witness, collide_of witness (by simp [notAfter21, TriedAsJuvenile, witness])
      (by simp [alwaysInJoint, TriedAsJuvenile, witness]),
    unsettled_within_act_of_incomparable rfl not_narrower_after21 not_narrower_joint
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: čl. 79 st. 6 if "uvijek" were words of priority over čl. 72 st. 2. -/
def alwaysOverriding : Norm Situation Conduct :=
  { alwaysInJoint with overrides := fun src => src.article = "čl. 72 st. 2" }

/-- Control: then čl. 79 st. 6 prevails and there is no defect. -/
theorem settled_if_always_overrides : Settled alwaysOverriding notAfter21 := by
  refine ⟨⟨.express, rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_narrower_after21 hp.2.2
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Control: čl. 79 st. 6 if the age limit of čl. 72 st. 2 also held inside the joint procedure. -/
def alwaysWithLimit : Norm Situation Conduct :=
  { alwaysInJoint with
    exceptions := [{ source := zakon "čl. 72 st. 2", holds := fun s => 21 ≤ s.ageAtStart ∨ 21 ≤ s.ageAtTrial }] }

/-- Control: then nothing collides. -/
theorem no_collision_if_limit_comes_along : ¬ GenuineConflict notAfter21 alwaysWithLimit := by
  intro ⟨s, hc, _⟩
  exact hc.2.1.2 _ (List.mem_singleton.2 rfl) hc.1.1.2

end BihLaw.Findings.Bih3668CrossCheck
