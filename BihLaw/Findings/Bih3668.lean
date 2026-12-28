import BihLaw.Defeasible

/-!
# BIH-3668: the protective provisions once the person is 21, in joined proceedings (Brčko law on children and juveniles in criminal proceedings čl. 72 st. 2 against čl. 79 st. 6)

Formalized in MH-2652. Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 44/11):
* čl. 2 st. 3: a juvenile is whoever was 14 to 17 at the time of the offence; čl. 10 st. 2 applies the law to adults tried for what they did then.
* čl. 68: 'Punoljetnom licu koje je navršilo 21 godinu života ne može se suditi za krivično djelo koje je učinilo kao mlađi maloljetnik.' So whoever is 21 at the trial was 16 or 17.
* čl. 72 st. 1: the law applies 'u postupku prema licima koja su učinila krivično djelo kao maloljetnici, a u vrijeme pokretanja postupka, odnosno
  suđenja nisu navršila 23 godine života'.
* čl. 72 st. 2: 'Odredbe članova 76, 81 stava 3, 82, 94, 111 i 112 ovog zakona ne primjenjuju se u postupku prema učiniocu koji je u vrijeme
  pokretanja postupka, odnosno suđenja napunio 21 godinu života.'
* čl. 79 st. 6: 'Kada se provodi jedinstven postupak za maloljetnika i punoljetne učinioce, u pogledu maloljetnika uvijek se primjenjuju
  odredbe članova od 76 do 78, od 81 do 86, … 111, 112, 115 i 119 ovog zakona, a ostale odredbe ovog zakona ukoliko njihova primjena nije u
  suprotnosti s vođenjem jedinstvenog postupka.'
* čl. 111 st. 1: 'Kada se sudi maloljetniku, javnost je uvijek isključena.'

Čl. 111 stands for the articles both paragraphs name (76, 81 st. 3, 82, 94, 111, 112).

**Readings.** 'Maloljetnik' in čl. 79 st. 6 is the person who was a juvenile at the time of the offence, whatever the age at the trial (čl. 2 st. 3); if it
meant only a person still under 21, the norms would never meet (`no_collision_if_under_21`). The word 'uvijek' names no provision that gives way: read as a
clause of priority it would settle the pair for čl. 79 st. 6 (`settled_if_always_overrides`); čl. 72 st. 2 read as a limit that čl. 79 st. 6 takes over
would remove the collision (`no_conflict_if_within_limits`). The two point opposite ways and the text states neither.
-/

namespace BihLaw.Findings.Bih3668

open BihLaw

/-- The trial of a person for one offence. Ages in completed years. -/
structure Trial where
  ageAtOffence : Nat
  /-- 'u vrijeme pokretanja postupka' -/
  ageAtStart : Nat
  /-- '… suđenja' -/
  ageAtTrial : Nat
  /-- the case was joined with that of an adult who took part in the offence, under čl. 79 st. 2 -/
  joinedWithAdult : Bool

/-- What the court does as regards this person. -/
structure Conduct where
  /-- it applies čl. 111, and so excludes the public by that article -/
  appliesArt111 : Bool

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 44/11", article }

/-- The persons of čl. 72 st. 1 (with čl. 2 st. 3 and čl. 68): 14 to 17 at the time of the offence, under 23 at the start and at the trial, and not
21 at the trial if a younger juvenile (under 16) then. The proceedings start before the trial. -/
def Governed (s : Trial) : Prop :=
  14 ≤ s.ageAtOffence ∧ s.ageAtOffence < 18 ∧ s.ageAtStart ≤ s.ageAtTrial ∧ (s.ageAtStart < 23 ∧ s.ageAtTrial < 23) ∧
    (16 ≤ s.ageAtOffence ∨ s.ageAtTrial < 21)

/-- 'Turned 21' at the start of the proceedings or at the trial. -/
def Turned21 (s : Trial) : Prop := 21 ≤ s.ageAtStart ∨ 21 ≤ s.ageAtTrial

/-- Čl. 72 st. 2 (quoted above). Conditions: a person of čl. 72 st. 1; turned 21 at the start or at the trial. Čl. 111 is not applied. -/
def notFrom21 : Norm Trial Conduct :=
  { source := src "čl. 72 st. 2"
    scope := fun s => Governed s ∧ Turned21 s
    deontic := .duty fun _ c => c.appliesArt111 = false }

/-- Čl. 79 st. 6 (quoted above). Conditions: a person of čl. 72 st. 1; one joined proceeding with an adult. Čl. 111 is always applied. -/
def alwaysIfJoined : Norm Trial Conduct :=
  { source := src "čl. 79 st. 6"
    scope := fun s => Governed s ∧ s.joinedWithAdult = true
    deontic := .duty fun _ c => c.appliesArt111 = true }

/-- The offence at 17, 21 years old at the start and at the trial, joined with an adult accomplice's case. -/
def witness : Trial := ⟨17, 21, 21, true⟩

/-- 21 and tried alone: only čl. 72 st. 2. -/
theorem not_narrower_age : ¬ MoreSpecific notFrom21 alwaysIfJoined :=
  not_moreSpecific_of (t := ⟨17, 21, 21, false⟩)
    (by simp [notFrom21, Governed, Turned21]) (by simp [alwaysIfJoined])

/-- 17 and tried with an adult: only čl. 79 st. 6. -/
theorem not_narrower_joinder : ¬ MoreSpecific alwaysIfJoined notFrom21 :=
  not_moreSpecific_of (t := ⟨17, 17, 17, true⟩)
    (by simp [alwaysIfJoined, Governed]) (by simp [notFrom21, Turned21])

/-- The witness committed the offence at 17 and is 21 when the proceedings start and at the trial, held together with that of an adult accomplice.
Čl. 72 st. 2 takes čl. 111 away because of the age; čl. 79 st. 6 has it applied because of the joinder. One act; each paragraph reaches cases the other
does not, so neither is the special one. -/
theorem conflict : GenuineConflict notFrom21 alwaysIfJoined := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl not_narrower_age not_narrower_joinder
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [notFrom21, Governed, Turned21, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [alwaysIfJoined, Governed, witness])
  · intro c ⟨h₁, h₂⟩
    exact Bool.false_ne_true (h₁.symm.trans h₂)

/-! ## Readings not taken -/

/-- The juvenile of čl. 79 st. 6 as a person still under 21 at both times: nothing collides. -/
theorem no_collision_if_under_21 (s : Trial) :
    ¬ Collide notFrom21
      { alwaysIfJoined with
        scope := fun s => alwaysIfJoined.scope s ∧ s.ageAtStart < 21 ∧ s.ageAtTrial < 21 } s := by
  intro ⟨ha, hb, _⟩
  have h₁ : 21 ≤ s.ageAtStart ∨ 21 ≤ s.ageAtTrial := ha.1.2
  have h₂ := hb.1.2
  omega

/-- Čl. 72 st. 2 as an exception of čl. 79 st. 6 too: nothing collides. -/
theorem no_conflict_if_within_limits :
    ¬ GenuineConflict notFrom21
      { alwaysIfJoined with exceptions := [⟨src "čl. 72 st. 2", Turned21⟩] } := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact hb.2 _ (List.mem_singleton.2 rfl) ha.1.2

/-- The word 'uvijek' as a clause against the act's other provisions. -/
def overriding : Norm Trial Conduct :=
  { alwaysIfJoined with overrides := fun x => x.act = (src "").act }

/-- So read, čl. 79 st. 6 prevails and the pair is settled. -/
theorem settled_if_always_overrides : Settled overriding notFrom21 := by
  refine ⟨⟨.express, rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact not_narrower_age h.2.2
  | posterior => exact h.2.2.1 rfl
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express => rcases h with h | ⟨h, _⟩ <;> exact h

end BihLaw.Findings.Bih3668
