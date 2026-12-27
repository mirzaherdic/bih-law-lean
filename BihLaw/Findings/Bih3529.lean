import BihLaw.Findings.Bih3545

/-!
# BIH-3529: light bodily injury of one's own child: a fine or up to one year (RS Krivični zakonik čl. 131 st. 1) vs two to ten years as domestic violence (čl. 190 st. 3)

Krivični zakonik Republike Srpske (64/17 with the amending acts to 78/26 applied in corpus/). Formalized in MH-2463; ranges and concurrence as in `BihLaw.Findings.Bih3545`,
čl. 190 as in `BihLaw.Findings.Bih3528`.

The law: 'Ko drugoga tjelesno povrijedi ili mu naruši zdravlje, kazniće se novčanom kaznom ili kaznom zatvora do jedne godine.' (čl. 131 st. 1). Čl. 190 st. 1: 'Ko primjenom nasilja …
ugrožava spokojstvo, tjelesni integritet ili duševno zdravlje člana svoje porodice'; st. 3: '… ili su djela učinjena prema djetetu … kaznom zatvora od dvije do deset godina.'

Modelling choices.
* **Two duties**: no sentence lies in both ranges, so the court cannot honour both.
* **Mitigation.** With especially mitigating circumstances (čl. 53 st. 3) two years can go down to one (čl. 54 st. 1 tač. 5), and one year meets both ranges. Written as an exception of
  čl. 190 st. 3; the witness has none. `one_year_shared_if_mitigated` proves the control.
* The blow is violence that endangers the child's bodily integrity: it has injured it. No article asks for repetition ('trajni glagol': once is enough, čl. 123 st. 1 tač. 22).
* The injury is not so slight that čl. 25 (negligible danger, for offences of up to three years) takes it out of čl. 131. Čl. 131 st. 1 is prosecuted on a motion (st. 3); that is a matter
  of procedure and does not change the range.
* **One offence or two.** Taken here: one, since čl. 190 st. 1 names the 'tjelesni integritet' that čl. 131 protects, so čl. 131 takes in no harm čl. 190 leaves out. An intended
  grievous injury is different: čl. 34 leaves it to čl. 132 (BIH-3528, rejected). `no_collision_if_two` proves the other reading.
* **Is čl. 190 the special offence for the family?** It asks for no injury, so its conditions cross those of čl. 131. If it did, it would be the narrower and prevail
  (`settled_if_injury_required`).
-/

namespace BihLaw.Findings.Bih3529

open Bih3545

/-- An act against one person that causes no grievous injury and no death. -/
structure Case where
  /-- The victim is a member of the family or family community (čl. 190 st. 6). -/
  family : Bool := false
  /-- The victim is under 18 (čl. 123 st. 1 tač. 7). -/
  child : Bool := false
  /-- Done in the presence of a child (čl. 190 st. 3). -/
  childPresent : Bool := false
  /-- By violence, a threat to attack life or body, or insolent or reckless conduct the act endangers the victim's peace, bodily integrity or mental health (čl. 190 st. 1). -/
  endangers : Bool := false
  /-- The victim is injured or their health harmed, intentionally, though not grievously (čl. 131 st. 1). -/
  injured : Bool := false
  /-- With a weapon, dangerous tool or other means fit to injure grievously (čl. 131 st. 2). -/
  weapon : Bool := false
  /-- There is a ground for a milder sentence than the one laid down (čl. 53). -/
  mitigation : Bool := false

/-- Čl. 131 st. 1 (quoted above). Condition: an intended injury that is not grievous. Exception: a weapon (st. 2). Range: a fine, or three months (čl. 46 st. 1) to one year. -/
def injury : Penalty Case :=
  { article := "čl. 131 st. 1"
    scope := fun s => s.injured
    exceptions := [⟨kzrs "čl. 131 st. 2", fun s => s.weapon⟩]
    fine := true, min := 3, max := 12 }

/-- Čl. 190 st. 3 (quoted above). Conditions: the act of st. 1 against a family member who is a child, or in a child's presence; its alternative of a grievous injury is outside the
situation. Exception: a ground of mitigation (čl. 53). Range: two to ten years. -/
def domestic : Penalty Case :=
  { article := "čl. 190 st. 3"
    scope := fun s => s.endangers ∧ s.family ∧ (s.child ∨ s.childPresent)
    exceptions := [⟨kzrs "čl. 53", fun s => s.mitigation⟩]
    min := 24, max := 120 }

/-- A mother hits her child of ten and cuts its lip. -/
def ownChild : Case := { family := true, child := true, endangers := true, injured := true }

/-- She threatens the child and does not touch it: čl. 190 st. 3 only. -/
def threatened : Case := { family := true, child := true, endangers := true }

/-- She hits a stranger: čl. 131 st. 1 only. -/
def stranger : Case := { injured := true }

/-- No fine and no term of prison lies in both ranges. -/
theorem no_common_sentence (c : Sentence) : ¬ (injury.Within c ∧ domestic.Within c) := by
  cases c with
  | fine => simp [Penalty.Within, domestic]
  | prison m => simp only [Penalty.Within, injury, domestic]; omega

/-- A mother hits her child of ten and cuts its lip. It is a light injury, for which čl. 131 st. 1 has a fine or up to one year, and violence against a child of the family, for which čl. 190
st. 3 has at least two years. No sentence honours both. Neither is the special one: the first covers any victim, the second threats without an injury. -/
theorem conflict : GenuineConflict injury.binds domestic.binds :=
  Penalty.genuineApart (s := ownChild) (t := stranger) (u := threatened)
    (by simp [Norm.applies, Penalty.binds, injury, ownChild]) (by simp [Norm.applies, Penalty.binds, domestic, ownChild])
    no_common_sentence (by simp [injury, domestic, stranger]) (by simp [injury, domestic, threatened])

/-! ## Controls: the readings not taken -/

/-- Čl. 190 st. 3 with a ground of mitigation: from one year (čl. 54 st. 1 tač. 5). -/
def domesticMitigated : Penalty Case := { domestic with exceptions := [], min := 12 }

/-- With especially mitigating circumstances one year of prison meets both. -/
theorem one_year_shared_if_mitigated (s : Case) : ¬ Collide injury.binds domesticMitigated.binds s := by
  intro ⟨_, _, h⟩
  exact h (.prison 12) (by simp [Penalty.Within, injury, domesticMitigated, domestic])

/-- Two offences: each range bounds only its own sentence, and a sentence for each can be found. -/
theorem no_collision_if_two (s : Case) : ¬ Collide injury.bindsIfTwo domestic.bindsIfTwo s := by
  intro ⟨_, _, h⟩
  exact h ⟨"čl. 131 st. 1", .fine⟩ ⟨fun _ => rfl, fun h' => absurd h' (by decide)⟩

/-- Čl. 190 st. 3 if the violence had to injure. -/
def domesticInjury : Penalty Case := { domestic with scope := fun s => domestic.scope s ∧ s.injured }

/-- On that reading čl. 190 st. 3 is the special rule and its two to ten years prevail. -/
theorem settled_if_injury_required : Settled domesticInjury.binds injury.allows :=
  Penalty.settled (t := stranger) (fun _ h => h.2) (by simp [domesticInjury, domestic, injury, stranger])

end BihLaw.Findings.Bih3529
