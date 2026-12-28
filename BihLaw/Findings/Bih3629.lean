import BihLaw.Findings.Bih3625

/-!
# BIH-3629: grievous bodily injury of one's own child: one to five years as domestic violence (Brčko Krivični zakon čl. 218 st. 4) vs six months to five or one to ten years (čl. 169 st. 1, 3); its death, two to 15 (čl. 218 st. 5) vs one to 12 years (čl. 169 st. 5)

Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2649; ranges, mitigation and concurrence as in
`BihLaw.Findings.Bih3625`.

The law: 'Ko nasiljem, drskim ili bezobzirnim ponašanjem ugrožava mir, tjelesnu cjelovitost ili duševno zdravlje člana svoje porodice, ili mu nanosi ekonomsku štetu …'
(čl. 218 st. 1). 'Ako je krivičnim djelom iz stavova od 1 do 3 ovoga člana član porodice teško tjelesno ozlijeđen ili mu je zdravlje teško narušeno, ili ako je krivično djelo
iz stavova od 1 do 3 ovoga člana počinjeno prema djetetu, učinilac će se kazniti kaznom zatvora od jedne do pet godina.' (st. 4). 'Ako je krivičnim djelom iz stavova od 1
do 4 ovoga člana prouzrokovana smrt člana porodice … od dvije do petnaest godina.' (st. 5). 'Ko drugog teško tjelesno povrijedi ili mu zdravlje teško naruši … od šest
mjeseci do pet godina.' (čl. 169 st. 1). St. 3, the graver kind ('… ili trajno i u znatnoj mjeri oslabljen koji važan dio njegovog tijela …'): '… od jedne do deset
godina.' 'Ako povrijeđeni umre zbog ozljede iz stavova od 1 do 4 ovoga člana … od jedne do dvanaest godina.' (st. 5).

Modelling choices.
* **Which article is special: neither.** Čl. 169 covers any victim, čl. 218 only the family; čl. 218 st. 4 covers violence against a child without any injury. This holds on
  every reading of the words on injury, since for a child st. 4 applies already because the victim is a child: `conflict_child_alternative`. (In the FBiH law čl. 172 st. 4
  names the family member and the child; the Brčko čl. 169 names neither, so an injury counted always as violence would not make it the narrower rule.)
* **One offence or two is the main doubt**, and stronger than in the FBiH twin. Čl. 169 leaves out the family tie and the childhood. If the words of čl. 218 st. 4 on injury
  reach an intended one, čl. 218 names every harm of the case, čl. 169 adds none, and it is one offence described twice. If they reach only an injury not intended,
  čl. 218 leaves the intended injury out, each article takes in something the other leaves out, and it is two (`no_collision_if_two`).
  For the first: 'teško tjelesno ozlijeđen' has no limit; čl. 282 st. 2 and 283 st. 2 use the formula with 's namjerom', so the plain one is not confined
  to one form of guilt. For the second: 's namjerom' is written where intent is meant, and čl. 217 st. 2 uses the plain formula for harm that comes of neglect.
* **Death** (`conflict_death`): both paragraphs name the death, so neither leaves that harm out. This pair depends less on the doubt.
* **Spouse**: čl. 169 st. 2 has its own range for a partner (one to five years); it takes such victims out of st. 1. A child is none.
* Exceptions of čl. 169: provocation (st. 7), and negligence (st. 6), which the condition of intent leaves out. Hatred (st. 4) has the range of st. 3; left out.
-/

namespace BihLaw.Findings.Bih3629

open Bih3625

/-- The bodily injury (or harm to health) that came of the act. -/
inductive Injury where
  | none
  /-- 'teško tjelesno povrijedi ili mu zdravlje teško naruši' (čl. 169 st. 1). -/
  | grievous
  /-- The graver kind: danger to life, an important part of the body destroyed or lastingly weakened, disfigurement (čl. 169 st. 3). -/
  | graver
  deriving DecidableEq, Repr

/-- An act against one person. -/
structure Case where
  /-- The victim is a member of the perpetrator's family (čl. 2 st. 26). -/
  family : Bool
  /-- The victim is under 18 (čl. 2 st. 13). -/
  child : Bool
  /-- The victim is a spouse, an unmarried partner or the other parent of the perpetrator's child (čl. 169 st. 2). -/
  partner : Bool := false
  /-- Violence, insolent or reckless behaviour that endangers the victim's peace, body or mental health, or economic harm (čl. 218 st. 1). -/
  violence : Bool
  injury : Injury
  /-- The perpetrator intended the injury (čl. 35, 37). -/
  injuryIntended : Bool
  /-- Done in a rage the victim provoked (čl. 169 st. 7). -/
  provoked : Bool := false
  /-- The victim died of it (čl. 169 st. 5, čl. 218 st. 5). -/
  death : Bool := false

/-- Čl. 169 st. 1 (quoted above). Conditions: a grievous injury, intended, not of the graver kind. Exceptions: a partner (st. 2), death (st. 5), provocation (st. 7). -/
def injury1 : Penalty Case :=
  { article := "čl. 169 st. 1"
    scope := fun s => s.injury = .grievous ∧ s.injuryIntended
    exceptions := [⟨kz "čl. 169 st. 2", fun s => s.partner⟩, ⟨kz "čl. 169 st. 5", fun s => s.death⟩, ⟨kz "čl. 169 st. 7", fun s => s.provoked⟩]
    min := 6, max := 60 }

/-- Čl. 169 st. 3 (quoted above). Conditions: the graver injury, intended. Exceptions: death (st. 5), provocation (st. 7). -/
def injury3 : Penalty Case :=
  { article := "čl. 169 st. 3"
    scope := fun s => s.injury = .graver ∧ s.injuryIntended
    exceptions := [⟨kz "čl. 169 st. 5", fun s => s.death⟩, ⟨kz "čl. 169 st. 7", fun s => s.provoked⟩]
    min := 12, max := 120 }

/-- Čl. 169 st. 5 (quoted above). Conditions: an intended grievous injury in either degree, of which the victim died. -/
def injury5 : Penalty Case :=
  { article := "čl. 169 st. 5"
    scope := fun s => s.injury ≠ .none ∧ s.injuryIntended ∧ s.death
    min := 12, max := 144 }

/-- Čl. 218 st. 4 (quoted above). Conditions: an act of st. 1 against a family member that grievously injures them, or whose victim is a child. Exception: death (st. 5).
Range: one to five years. -/
def domestic4 : Penalty Case :=
  { article := "čl. 218 st. 4"
    scope := fun s => s.violence ∧ s.family ∧ (s.injury ≠ .none ∨ s.child)
    exceptions := [⟨kz "čl. 218 st. 5", fun s => s.death⟩]
    min := 12, max := 60 }

/-- Čl. 218 st. 5 (quoted above). Conditions: an act of st. 1 to 4 that caused the family member's death. Range: two to 15 years. -/
def domestic5 : Penalty Case :=
  { article := "čl. 218 st. 5"
    scope := fun s => s.violence ∧ s.family ∧ s.death
    min := 24, max := 180 }

/-- A father beats his son of ten and breaks his arm on purpose, so that it stays weak. -/
def witness : Case := { family := true, child := true, violence := true, injury := .graver, injuryIntended := true }

/-- The same injury done by a stranger: čl. 169 only. -/
def strangerDoes : Case := { witness with family := false }

/-- The father threatens the boy and does not touch him: čl. 218 st. 4 only. -/
def threatened : Case := { witness with injury := .none, injuryIntended := false }

/-- The arm heals. -/
def lighter : Case := { witness with injury := .grievous }

/-- The boy dies of the injury. -/
def dies : Case := { witness with death := true }

/-- The father pushes the boy, who falls and dies; no injury was intended: čl. 218 st. 5 only. -/
def pushed : Case := { dies with injuryIntended := false }

/-- A father breaks the arm of his son of ten on purpose, so that it stays weak. That is the graver injury of čl. 169 st. 3, for which the court may impose seven years, and
violence in the family against a child (čl. 218 st. 4), for which it may not go above five. The first also covers a stranger, the second a threat without injury. -/
theorem conflict : GenuineConflict injury3.allows domestic4.binds :=
  Penalty.genuine (s := witness) (t := strangerDoes) (u := threatened) 84
    (by simp [Norm.applies, Penalty.allows, injury3, witness]) (by simp [Norm.applies, Penalty.binds, domestic4, witness])
    (by simp [Penalty.Within, injury3]) (by simp [Penalty.Within, domestic4])
    (by simp [injury3, domestic4, strangerDoes, witness]) (by simp [injury3, domestic4, threatened, witness])

/-- For the lighter grievous injury čl. 169 st. 1 allows eight months, čl. 218 st. 4 no less than a year (no ground for mitigation supposed). -/
theorem conflict_lighter : GenuineConflict injury1.allows domestic4.binds :=
  Penalty.genuine (s := lighter) (t := { lighter with family := false }) (u := threatened) 8
    (by simp [Norm.applies, Penalty.allows, injury1, lighter, witness]) (by simp [Norm.applies, Penalty.binds, domestic4, lighter, witness])
    (by simp [Penalty.Within, injury1]) (by simp [Penalty.Within, domestic4])
    (by simp [injury1, domestic4, lighter, witness]) (by simp [injury1, domestic4, threatened, witness])

/-- The boy dies of the injury. Čl. 218 st. 5 allows 14 years, čl. 169 st. 5 no more than 12. The first also covers a death that came of violence without an intended grievous
injury, the second a stranger. -/
theorem conflict_death : GenuineConflict domestic5.allows injury5.binds :=
  Penalty.genuine (s := dies) (t := pushed) (u := { dies with family := false }) 168
    (by simp [Norm.applies, Penalty.allows, domestic5, dies, witness]) (by simp [Norm.applies, Penalty.binds, injury5, dies, witness])
    (by simp [Penalty.Within, domestic5]) (by simp [Penalty.Within, injury5])
    (by simp [injury5, domestic5, pushed, dies, witness]) (by simp [injury5, domestic5, dies, witness])

/-! ## Controls -/

/-- Čl. 218 st. 4, only its alternative of a child victim. -/
def domesticChild : Penalty Case := { domestic4 with scope := fun s => s.violence ∧ s.family ∧ s.child }

/-- The conflict does not rest on how the words on the injury are read: with the alternative of a child victim alone it stands. -/
theorem conflict_child_alternative : GenuineConflict injury3.allows domesticChild.binds :=
  Penalty.genuine (s := witness) (t := strangerDoes) (u := threatened) 84
    (by simp [Norm.applies, Penalty.allows, injury3, witness]) (by simp [Norm.applies, Penalty.binds, domesticChild, domestic4, witness])
    (by simp [Penalty.Within, injury3]) (by simp [Penalty.Within, domesticChild, domestic4])
    (by simp [injury3, domesticChild, strangerDoes, witness]) (by simp [injury3, domesticChild, threatened, witness])

/-- Čl. 218 st. 4, only its alternative of an injury, if that had to be the intended injury of čl. 169 st. 3. -/
def domesticIntended : Penalty Case :=
  { domestic4 with scope := fun s => s.violence ∧ s.family ∧ s.injury = .graver ∧ s.injuryIntended }

/-- Not taken: then čl. 218 st. 4 would be the narrower rule and prevail. It leaves out the child victim the paragraph names. -/
theorem settled_if_only_intended_injury : Settled domesticIntended.binds injury3.allows :=
  Penalty.settled (t := strangerDoes) (fun _ h => ⟨h.2.2.1, h.2.2.2⟩) (by simp [domesticIntended, injury3, strangerDoes, witness])

/-- Two offences: each range bounds its own sentence, and nothing collides. -/
theorem no_collision_if_two (s : Case) :
    ¬ Collide injury3.allowsIfTwo domestic4.bindsIfTwo s ∧ ¬ Collide injury1.allowsIfTwo domestic4.bindsIfTwo s ∧
      ¬ Collide domestic5.allowsIfTwo injury5.bindsIfTwo s :=
  ⟨Penalty.not_collide_if_two (by decide) s, Penalty.not_collide_if_two (by decide) s, Penalty.not_collide_if_two (by decide) s⟩

end BihLaw.Findings.Bih3629
