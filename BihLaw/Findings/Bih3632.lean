import BihLaw.Findings.Bih3625

/-!
# BIH-3632: ill-treatment of a child by a parent: three months to three years, or to five with grievous injury (Brčko Krivični zakon čl. 216 st. 2, 3) vs one to five years as domestic violence against a child (čl. 218 st. 4)

Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2649; ranges, mitigation and concurrence as in
`BihLaw.Findings.Bih3625`.

The law: 'Kaznom iz stava 1 ovoga člana kaznit će se roditelj, usvojilac, staralac ili drugo lice koje zlostavi dijete …' (čl. 216 st. 2; st. 1: 'od tri mjeseca do tri
godine'). 'Ako je krivičnim djelom iz stavova 1 i 2 ovoga člana dijete teško tjelesno ozlijeđen, ili mu je teško narušeno zdravlje … od tri mjeseca do pet godina.' (st. 3).
'Ko nasiljem, drskim ili bezobzirnim ponašanjem ugrožava mir, tjelesnu cjelovitost ili duševno zdravlje člana svoje porodice, ili mu nanosi ekonomsku štetu …' (čl. 218
st. 1). '… ili ako je krivično djelo iz stavova od 1 do 3 ovoga člana počinjeno prema djetetu … od jedne do pet godina.' (st. 4).

Modelling choices.
* **Who.** Čl. 216 st. 2 names 'roditelj, usvojilac, staralac ili drugo lice', so also a teacher; čl. 218 only the perpetrator's family. If 'drugo lice' meant only one who
  cares for or brings up the child (st. 1: 'svoje dužnosti zbrinjavanja ili odgoja'), a teacher or carer outside the family is still covered.
* **What.** 'Zlostavi' and 'nasilje' are two words: čl. 356 st. 1 lists 'grubim zlostavljanjem, vršenjem nasilja'. Čl. 218 st. 1 also takes insolent or reckless behaviour and
  economic harm. So čl. 218 st. 4 has cases without ill-treatment. If it had none it would be narrower (family only) and prevail: `settled_if_violence_is_ill_treatment`.
* The other acts of čl. 216 (neglect, forced work, begging, st. 1 and 2) are left out of the situation, as are st. 3's begging, prostitution and delinquency.
* **One offence or two.** Read as one: the same person, act and child, one chapter (XX), and both ranges set the sentence for hurting a child. The family tie is only something
  čl. 218 adds, and čl. 216 names the parent. `no_collision_if_two` proves the other reading.
-/

namespace BihLaw.Findings.Bih3632

open Bih3625

/-- An act against one person. -/
structure Case where
  /-- The victim is under 18 (čl. 2 st. 13). -/
  child : Bool
  /-- The victim is a member of the perpetrator's family (čl. 2 st. 26). -/
  family : Bool
  /-- The perpetrator ill-treats the victim ('zlostavi', čl. 216 st. 2). -/
  illTreats : Bool
  /-- Violence, insolent or reckless behaviour that endangers the victim's peace, body or mental health, or economic harm (čl. 218 st. 1). -/
  violence : Bool
  /-- The victim is grievously injured by it, or their health gravely impaired (čl. 216 st. 3, čl. 218 st. 4). -/
  grievous : Bool := false
  /-- The victim died of it (čl. 218 st. 5). -/
  death : Bool := false

/-- Čl. 216 st. 2 (quoted above). Conditions: anyone who ill-treats a child. Exception: grievous injury (st. 3). Range: three months to three years (st. 1). -/
def illTreatment2 : Penalty Case :=
  { article := "čl. 216 st. 2"
    scope := fun s => s.child ∧ s.illTreats
    exceptions := [⟨kz "čl. 216 st. 3", fun s => s.grievous⟩]
    min := 3, max := 36 }

/-- Čl. 216 st. 3 (quoted above). Conditions: the ill-treatment of st. 2 with grievous injury. Range: three months to five years. -/
def illTreatment3 : Penalty Case :=
  { article := "čl. 216 st. 3"
    scope := fun s => s.child ∧ s.illTreats ∧ s.grievous
    min := 3, max := 60 }

/-- Čl. 218 st. 4 (quoted above). Conditions: an act of st. 1 against a family member that grievously injures them, or whose victim is a child. Exception: death (st. 5).
Range: one to five years. -/
def domestic : Penalty Case :=
  { article := "čl. 218 st. 4"
    scope := fun s => s.violence ∧ s.family ∧ (s.grievous ∨ s.child)
    exceptions := [⟨kz "čl. 218 st. 5", fun s => s.death⟩]
    min := 12, max := 60 }

/-- A mother beats and humiliates her daughter of eight. -/
def witness : Case := { child := true, family := true, illTreats := true, violence := true }

/-- A teacher ill-treats a pupil: čl. 216 only. -/
def teacher : Case := { witness with family := false }

/-- A father keeps from his son of 17 the wages the boy has earned: economic harm that is no ill-treatment, čl. 218 only. -/
def economic : Case := { witness with illTreats := false }

/-- A mother beats and humiliates her daughter of eight. That is violence in the family against a child (čl. 218 st. 4), for which the court may impose four years, and
ill-treatment of a child by a parent (čl. 216 st. 2), for which it may not go above three. The first also covers economic harm, the second a teacher. -/
theorem conflict : GenuineConflict domestic.allows illTreatment2.binds :=
  Penalty.genuine (s := witness) (t := economic) (u := teacher) 48
    (by simp [Norm.applies, Penalty.allows, domestic, witness]) (by simp [Norm.applies, Penalty.binds, illTreatment2, witness])
    (by simp [Penalty.Within, domestic]) (by simp [Penalty.Within, illTreatment2])
    (by simp [domestic, illTreatment2, economic, witness]) (by simp [domestic, illTreatment2, teacher, witness])

/-- With a grievous injury čl. 216 st. 3 allows six months, čl. 218 st. 4 no less than one year (no ground for mitigation supposed). -/
theorem conflict_grievous : GenuineConflict illTreatment3.allows domestic.binds :=
  Penalty.genuine (s := { witness with grievous := true }) (t := { teacher with grievous := true }) (u := economic) 6
    (by simp [Norm.applies, Penalty.allows, illTreatment3, witness]) (by simp [Norm.applies, Penalty.binds, domestic, witness])
    (by simp [Penalty.Within, illTreatment3]) (by simp [Penalty.Within, domestic])
    (by simp [domestic, illTreatment3, teacher, witness]) (by simp [domestic, illTreatment3, economic, witness])

/-! ## Controls: the other readings -/

/-- Čl. 218 st. 4, only its alternative of a child victim. -/
def domesticChild : Penalty Case := { domestic with scope := fun s => s.violence ∧ s.family ∧ s.child }

/-- Compared only with that alternative the conditions still cross. -/
theorem conflict_child_alternative : GenuineConflict domesticChild.allows illTreatment2.binds :=
  Penalty.genuine (s := witness) (t := economic) (u := teacher) 48
    (by simp [Norm.applies, Penalty.allows, domesticChild, domestic, witness]) (by simp [Norm.applies, Penalty.binds, illTreatment2, witness])
    (by simp [Penalty.Within, domesticChild, domestic]) (by simp [Penalty.Within, illTreatment2])
    (by simp [domesticChild, illTreatment2, economic, witness]) (by simp [domesticChild, illTreatment2, teacher, witness])

/-- Čl. 216 st. 2 if every act of čl. 218 st. 1 against a child were ill-treatment. -/
def illTreatmentOrViolence : Penalty Case := { illTreatment2 with scope := fun s => s.child ∧ (s.illTreats ∨ s.violence) }

/-- Not taken: then čl. 218 st. 4 (family only) would be the narrower rule and prevail. -/
theorem settled_if_violence_is_ill_treatment : Settled domesticChild.binds illTreatmentOrViolence.allows :=
  Penalty.settled (t := teacher) (fun _ h => ⟨h.2.2, Or.inr h.1⟩) (by simp [domesticChild, illTreatmentOrViolence, teacher, witness])

/-- Two offences: each range bounds its own sentence, and nothing collides. -/
theorem no_collision_if_two (s : Case) :
    ¬ Collide domestic.allowsIfTwo illTreatment2.bindsIfTwo s ∧ ¬ Collide illTreatment3.allowsIfTwo domestic.bindsIfTwo s :=
  ⟨Penalty.not_collide_if_two (by decide) s, Penalty.not_collide_if_two (by decide) s⟩

end BihLaw.Findings.Bih3632
