import BihLaw.Findings.Bih3545

/-!
# BIH-3528: grievous bodily injury of one's own child: one to five years (RS Krivični zakonik čl. 132 st. 1) vs two to ten years as domestic violence (čl. 190 st. 3)

Krivični zakonik Republike Srpske (64/17 with the amending acts to 78/26 applied in corpus/). Formalized in MH-2463; ranges, mitigation and concurrence as in
`BihLaw.Findings.Bih3545`.

The law: 'Ko drugog teško tjelesno povrijedi ili mu zdravlje teško naruši, kazniće se kaznom zatvora od jedne do pet godina.' (čl. 132 st. 1). 'Ko primjenom nasilja, prijetnjom da će
napasti na život ili tijelo, drskim ili bezobzirnim ponašanjem ugrožava spokojstvo, tjelesni integritet ili duševno zdravlje člana svoje porodice ili porodične zajednice …' (čl. 190
st. 1). 'Ako je usljed djela iz st. 1. i 2. ovog člana nastupila teška tjelesna povreda ili teško narušavanje zdravlja ili su djela učinjena prema djetetu ili u prisustvu djeteta,
učinilac će se kazniti kaznom zatvora od dvije do deset godina.' (st. 3).

Modelling choices.
* **The witness is a child** of the offender (čl. 190 st. 6: 'njihova djeca'), so čl. 190 st. 3 applies because of the victim. It does not matter whether 'usljed djela … nastupila teška
  tjelesna povreda' also means an injury the offender intended; the code leaves that open.
* Čl. 132 st. 1 is the intended injury; negligence has its own paragraph (st. 4).
* **One offence or two.** Taken here: one. Čl. 190 st. 3 names the grievous injury and the harm to the body, so čl. 132 takes in no harm it leaves out. Against it: čl. 190 stands among
  the offences against marriage and the family and also protects 'spokojstvo'. `no_collision_if_two` proves that reading.
* **Specialty.** The conditions cross, also with the child alternative alone (`conflict_child_alternative`). If čl. 190 st. 3 is cut to its alternative of a grievous injury and that has to be
  intended, it is the narrower and prevails (`settled_if_intended_injury_alone`): the usual reading of a special offence, but not what st. 3 says.
-/

namespace BihLaw.Findings.Bih3528

open Bih3545

/-- An act against one person. -/
structure Case where
  /-- The victim is a member of the family or family community (čl. 190 st. 6). -/
  family : Bool := false
  /-- The victim is under 18 (čl. 123 st. 1 tač. 7). -/
  child : Bool := false
  /-- Done in the presence of a child (čl. 190 st. 3). -/
  childPresent : Bool := false
  /-- By violence, a threat to attack life or body, or insolent or reckless conduct the act endangers the victim's peace, bodily integrity or mental health (čl. 190 st. 1). -/
  endangers : Bool := false
  /-- A grievous bodily injury or grave harm to health came of the act (čl. 132 st. 1, čl. 190 st. 3). -/
  grievousInjury : Bool := false
  /-- The offender intended it. -/
  intended : Bool := false
  /-- The injury is of the graver kind or the act is done out of hatred (čl. 132 st. 2). -/
  graverForm : Bool := false
  /-- In a rage provoked by the victim (čl. 132 st. 5). -/
  provoked : Bool := false
  /-- The victim died of the act (čl. 132 st. 3, čl. 190 st. 4). -/
  death : Bool := false

/-- Čl. 132 st. 1 (quoted above). Conditions: a grievous injury, intended. Exceptions: the graver form (st. 2), death (st. 3), provoked rage (st. 5). Range: one to five years. -/
def injury : Penalty Case :=
  { article := "čl. 132 st. 1"
    scope := fun s => s.grievousInjury ∧ s.intended
    exceptions := [⟨kzrs "čl. 132 st. 2", fun s => s.graverForm⟩, ⟨kzrs "čl. 132 st. 3", fun s => s.death⟩, ⟨kzrs "čl. 132 st. 5", fun s => s.provoked⟩]
    min := 12, max := 60 }

/-- Čl. 190 st. 3 (quoted above). Conditions: the act of st. 1 against a family member, and a grievous injury, a child victim or a child present. Exception: death (st. 4).
Range: two to ten years. -/
def domestic : Penalty Case :=
  { article := "čl. 190 st. 3"
    scope := fun s => s.endangers ∧ s.family ∧ (s.grievousInjury ∨ s.child ∨ s.childPresent)
    exceptions := [⟨kzrs "čl. 190 st. 4", fun s => s.death⟩]
    min := 24, max := 120 }

/-- A father beats his son of ten and means to break his arm, and does. -/
def son : Case := { family := true, child := true, endangers := true, grievousInjury := true, intended := true }

/-- He threatens the boy and does not touch him: čl. 190 st. 3 only. -/
def threatened : Case := { family := true, child := true, endangers := true }

/-- A stranger's arm is broken: čl. 132 st. 1 only. -/
def stranger : Case := { grievousInjury := true, intended := true }

/-- A father breaks the arm of his son of ten in a beating. It is violence against a child of the family, so čl. 190 st. 3 allows seven years. It is an intended grievous injury, so čl. 132
st. 1 forbids more than five. Neither is the special one: the first covers threats without an injury, the second any victim. -/
theorem conflict : GenuineConflict domestic.allows injury.binds :=
  ⟨son, Penalty.genuineAt (t := threatened) (u := stranger) (.prison 84)
    (by simp [Norm.applies, Penalty.allows, domestic, son]) (by simp [Norm.applies, Penalty.binds, injury, son])
    (by simp [Penalty.Within, domestic]) (by simp [Penalty.Within, injury])
    (by simp [domestic, injury, threatened]) (by simp [domestic, injury, stranger])⟩

/-- The other way round: čl. 132 st. 1 allows 18 months, čl. 190 st. 3 at least two years, without a ground of mitigation. -/
theorem conflict_below_floor : GenuineConflict injury.allows domestic.binds :=
  ⟨son, Penalty.genuineAt (t := stranger) (u := threatened) (.prison 18)
    (by simp [Norm.applies, Penalty.allows, injury, son]) (by simp [Norm.applies, Penalty.binds, domestic, son])
    (by simp [Penalty.Within, injury]) (by simp [Penalty.Within, domestic])
    (by simp [domestic, injury, stranger]) (by simp [domestic, injury, threatened])⟩

/-- Čl. 190 st. 3, only its alternative of a child victim. -/
def domesticChild : Penalty Case := { domestic with scope := fun s => s.endangers ∧ s.family ∧ s.child }

/-- With that alternative alone the conditions still cross. -/
theorem conflict_child_alternative : GenuineConflict domesticChild.allows injury.binds :=
  ⟨son, Penalty.genuineAt (t := threatened) (u := stranger) (.prison 84)
    (by simp [Norm.applies, Penalty.allows, domesticChild, domestic, son]) (by simp [Norm.applies, Penalty.binds, injury, son])
    (by simp [Penalty.Within, domesticChild, domestic]) (by simp [Penalty.Within, injury])
    (by simp [domesticChild, injury, threatened]) (by simp [domesticChild, injury, stranger])⟩

/-! ## Controls: the readings not taken -/

theorem no_collision_if_two (s : Case) : ¬ Collide domestic.allowsIfTwo injury.bindsIfTwo s :=
  Penalty.not_collide_if_two (by decide) s

/-- Čl. 190 st. 3, only its alternative of a grievous injury, and that intended. -/
def domesticIntendedInjury : Penalty Case :=
  { domestic with scope := fun s => s.endangers ∧ s.family ∧ s.grievousInjury ∧ s.intended }

/-- So cut, čl. 190 st. 3 is the narrower rule and its two to ten years prevail. -/
theorem settled_if_intended_injury_alone : Settled domesticIntendedInjury.binds injury.allows :=
  Penalty.settled (t := stranger) (fun _ h => h.2.2) (by simp [domesticIntendedInjury, injury, stranger])

end BihLaw.Findings.Bih3528
