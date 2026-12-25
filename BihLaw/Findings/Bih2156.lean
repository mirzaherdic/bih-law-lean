import BihLaw.Defeasible

/-!
# BIH-2156: the protective provisions once the person is 21, in joined proceedings (FBiH law on children and juveniles in criminal proceedings čl. 72 st. 2 against čl. 79 st. 6)

Formalized in MH-1606. Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (7/14, 74/20):
* čl. 72 st. 1: the law applies 'u postupku prema osobama koje su učinile krivično djelo kao maloljetnici, a u vrijeme pokretanja postupka, odnosno
  suđenja nisu imale navršene 23 godine života'.
* čl. 72 st. 2: 'Odredbe člana 76., člana 81. stav (3) i čl. 82., 94., 111. i 112. ovog zakona ne primjenjuju se u postupku prema učinitelju koji je u
  vrijeme pokretanja postupka, odnosno suđenja napunio 21 godinu života.'
* čl. 79 st. 6: 'Kad se provodi jedinstven postupak za maloljetnika i punoljetne učinitelje u pogledu maloljetnika uvijek će se primijenjivati odredbe
  čl. od 76. do 78., čl. od 81. do 86., … i čl. 111., 112., 115. i 119. ovog zakona, a ostale odredbe ovog zakona ukoliko njihova primjena nije u
  suprotnosti sa vođenjem jedinstvenog postupka.'
* čl. 111 st. 1: 'Kada se sudi maloljetniku, javnost je uvijek isključena.'

Čl. 111 stands for the articles both paragraphs name (76, 81 st. 3, 82, 94, 111, 112).

**Readings.** 'Maloljetnik' in čl. 79 st. 6 is the person who was a juvenile at the time of the offence (čl. 2 st. 3 defines the term by that time),
whatever the age at the trial. If it meant only a person still under 21, the norms would never meet (`no_collision_if_under_21`). 'Uvijek' is not read as
a clause on priority: it names no other provision that would give way. 'Pokretanja postupka, odnosno suđenja' is read as either time; the witness is 21
at both.
-/

namespace BihLaw.Findings.Bih2156

open BihLaw

/-- The trial of a person for one offence. Ages in completed years. -/
structure Trial where
  ageAtOffence : Nat
  /-- 'u vrijeme pokretanja postupka' -/
  ageAtStart : Nat
  /-- 'u vrijeme … suđenja' -/
  ageAtTrial : Nat
  /-- the case was joined with that of an adult who took part in the offence, under čl. 79 st. 2 -/
  joinedWithAdult : Bool

/-- What the court does as regards this person. -/
structure Conduct where
  /-- it applies čl. 111, and so excludes the public by that article -/
  appliesArt111 : Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article }

/-- The persons of čl. 72 st. 1 (with čl. 2 st. 3): 16 or 17 at the time of the offence, under 23 at the start and at the trial. -/
def Governed (s : Trial) : Prop :=
  16 ≤ s.ageAtOffence ∧ s.ageAtOffence < 18 ∧ s.ageAtStart < 23 ∧ s.ageAtTrial < 23

/-- Čl. 72 st. 2 (quoted above). Conditions: a person of čl. 72 st. 1; turned 21 at the start or at the trial. Čl. 111 is not applied. -/
def notFrom21 : Norm Trial Conduct :=
  { source := src "čl. 72 st. 2"
    scope := fun s => Governed s ∧ (21 ≤ s.ageAtStart ∨ 21 ≤ s.ageAtTrial)
    deontic := .duty fun _ c => c.appliesArt111 = false }

/-- Čl. 79 st. 6 (quoted above). Conditions: a person of čl. 72 st. 1; one joined proceeding with an adult. Čl. 111 is always applied. -/
def alwaysIfJoined : Norm Trial Conduct :=
  { source := src "čl. 79 st. 6"
    scope := fun s => Governed s ∧ s.joinedWithAdult = true
    deontic := .duty fun _ c => c.appliesArt111 = true }

/-- The offence at 17, 21 years old at the start and at the trial, joined with an adult accomplice's case. -/
def witness : Trial := ⟨17, 21, 21, true⟩

/-- The witness committed the offence at 17 and is 21 when the proceedings start and at the trial, held together with that of an adult accomplice.
Čl. 72 st. 2 takes čl. 111 away because of the age; čl. 79 st. 6 has it applied because of the joinder. One act; each paragraph reaches cases the other
does not (21 and tried alone; 17 and tried jointly), so neither is the special one. -/
theorem conflict : GenuineConflict notFrom21 alwaysIfJoined := by
  refine ⟨witness, ⟨⟨?_, by intro e he; cases he⟩, ⟨?_, by intro e he; cases he⟩, ?_⟩, ?_⟩
  · exact ⟨⟨by decide, by decide, by decide, by decide⟩, Or.inl (by decide)⟩
  · exact ⟨⟨by decide, by decide, by decide, by decide⟩, rfl⟩
  · intro c ⟨h₁, h₂⟩
    exact Bool.false_ne_true (h₁.symm.trans h₂)
  · refine unsettled_within_act_of_incomparable (a := notFrom21) (b := alwaysIfJoined) rfl ?_ ?_ ?_ ?_ ?_ ?_
    · exact not_moreSpecific_of (t := ⟨17, 21, 21, false⟩)
        ⟨⟨by decide, by decide, by decide, by decide⟩, Or.inl (by decide)⟩
        (fun h => Bool.false_ne_true h.2)
    · refine not_moreSpecific_of (t := ⟨17, 17, 17, true⟩)
        ⟨⟨by decide, by decide, by decide, by decide⟩, rfl⟩ ?_
      intro h
      exact h.2.elim (by decide) (by decide)
    all_goals exact fun _ h => h

/-- The reading not taken: 'maloljetnik' in čl. 79 st. 6 as a person still under 21 at both times. Then nothing collides. -/
theorem no_collision_if_under_21 (s : Trial) :
    ¬ Collide notFrom21
      { alwaysIfJoined with
        scope := fun s => alwaysIfJoined.scope s ∧ s.ageAtStart < 21 ∧ s.ageAtTrial < 21 } s := by
  intro ⟨ha, hb, _⟩
  have h₁ := ha.1.2
  have h₂ := hb.1.2
  omega

end BihLaw.Findings.Bih2156
