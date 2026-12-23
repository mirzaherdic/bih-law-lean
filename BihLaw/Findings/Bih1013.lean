import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1013: who decides on the salary of the ZDK police commissioner: the minister (Zakon o unutrašnjim poslovima čl. 20 st. 2 tač. o) vs the police commissioner (Zakon o plaćama i naknadama policijskih službenika čl. 12 st. 2, as amended by 4/22)

Formalized in MH-908.

Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona (ZUP; Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19,
21/20, 10/21, 8/23; 13/18 published on 27. 9. 2018, in force on the eighth day, 5. 10. 2018, applied from 1. 1. 2019: čl. 90;
no amending law touches čl. 20), čl. 20 st. 2: '… ministar: … o) odlučuje o sljedećim pravima iz radnog odnosa policijskog
komesara: plaći, naknadama, godišnjem odmoru i drugim odsustvima u skladu sa zakonom'.

Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona (pay law; 13/17, 4/22, 4/24, 16/25), čl. 12 st. 2:
'Plaća iz stava (1) ovog člana utvrđuje se rješenjem koje donosi policijski komesar.' St. 1 names 'Plaća policijskog
službenika'. 4/22 čl. 3 (in force 5. 2. 2022) replaced 'ministar' by 'policijski komesar' here, in čl. 31 st. 2 and in čl. 33.

**The commissioner is a police officer of the pay law.** Its čl. 2 tač. a: 'policijski službenik zaposlen u Upravi policije
Ministarstva'. ZUP čl. 22 st. 1: the commissioner heads the Uprava policije; čl. 39 st. 1: he is appointed and given the rank
generalni inspektor policije. Zakon o policijskim službenicima ZDK čl. 71 st. 1: that rank 'stiče isključivo policijski
službenik koji je imenovan za policijskog komesara'. The pay law's čl. 9 has a pay grade for that rank (I, 6,95) and čl. 35
st. 2 a supplement: both can only be about him.

Modelling choices.
* Situation: an employee of the Ministry whose monthly salary is to be set. Conduct: who issues the decision.
* 'u skladu sa zakonom' (tač. o) says by which rules the minister decides; it does not hand the decision to another body, so
  it is no `yields` clause. The pay law's čl. 36 st. 1 ends provisions of the Zakon o policijskim službenicima and of a decree,
  as they stood in 2017; it does not reach the ZUP. ZUP čl. 89 names the acts it ends; the pay law is not among them. So
  no express clause orders the two norms.
* Priority: one legal order, one rank, two acts. *Lex specialis* points to the ZUP (the commissioner alone), *lex posterior* to
  the pay law, dated by the amending law that wrote who decides (5. 2. 2022). An earlier special rule against a later
  general one is not settled (`unsettled_specialis_posterior`). `agreed_before_2022`: with the words of 13/17 there was no
  collision, so 4/22 made it.
* ZUP čl. 22 st. 1 tač. e (the commissioner decides on the employment rights of police officers) is general beside tač. o of
  the same act, and is settled for tač. o; it is not a party here.
-/

namespace BihLaw.Findings.Bih1013

/-- An employee of the Ministry whose monthly salary is to be set. -/
inductive Employee where
  /-- the police commissioner: a police officer with the rank generalni inspektor policije -/
  | commissioner
  /-- any other police officer of the Uprava policije -/
  | otherOfficer
  /-- a civil servant or namještenik, outside the pay law -/
  | civilian
  deriving Repr, DecidableEq

/-- 'policijski službenik zaposlen u Upravi policije Ministarstva' (pay law čl. 2 tač. a). -/
def Employee.isPoliceOfficer : Employee → Prop
  | .commissioner => True
  | .otherOfficer => True
  | .civilian => False

/-- Who issues the decision that sets the salary. -/
inductive Decider where
  | minister
  | policeCommissioner
  deriving Repr, DecidableEq

/-- ZUP čl. 20 st. 2 tač. o (quoted above).

Conditions encoded: the employee is the police commissioner; the matter is the salary (every situation). Compliant: the minister
issues the decision. -/
def internalAffairs : Norm Employee Decider :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
        act := "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona",
        gazette := "Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23",
        article := "čl. 20 st. 2 tač. o" }
    enacted := 20181005
    scope := fun e => e = .commissioner
    deontic := .duty fun _ d => d = .minister }

/-- Pay law čl. 12 st. 2, with the body it names and the date of the act that named it as parameters.

Conditions encoded: the salary is that of a police officer ('Plaća iz stava (1)': 'Plaća policijskog službenika', čl. 2 tač. a).
Compliant: the body named issues the decision. -/
def payLawNaming (body : Decider) (date : Nat) : Norm Employee Decider :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
        act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona",
        gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25",
        article := "čl. 12 st. 2" }
    enacted := date
    scope := Employee.isPoliceOfficer
    deontic := .duty fun _ d => d = body }

/-- čl. 12 st. 2 in force: the police commissioner, by 4/22 čl. 3, in force 5. 2. 2022. -/
def payLaw : Norm Employee Decider := payLawNaming .policeCommissioner 20220205

/-- The ZUP rule is the more special: the commissioner is a police officer, and other police officers are outside tač. o. -/
theorem internalAffairs_special : PrevailsBy .specialis internalAffairs payLaw :=
  ⟨rfl, rfl, fun e (h : e = .commissioner) => h ▸ trivial,
    .otherOfficer, trivial, fun h => Employee.noConfusion h⟩

/-- The pay law's words are the later. -/
theorem payLaw_later : PrevailsBy .posterior payLaw internalAffairs :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Witness: the monthly salary of the police commissioner is to be set. He is the employee tač. o names, and a police officer
whose salary čl. 12 st. 2 has the police commissioner, himself, set. One decision has one author: the minister under the
ZUP, the commissioner under the pay law. -/
theorem conflict : GenuineConflict internalAffairs payLaw :=
  ⟨.commissioner,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      fun _ h => Decider.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_specialis_posterior internalAffairs_special payLaw_later⟩

/-- Control: with the words of 13/17 (the minister sets every officer's salary; in force 8. 12. 2017) nothing collides. -/
theorem agreed_before_2022 (e : Employee) :
    ¬ Collide internalAffairs (payLawNaming .minister 20171208) e :=
  fun h => h.2.2 .minister ⟨rfl, rfl⟩

/-- Control: no collision for any other employee. -/
theorem only_commissioner {e : Employee} (h : Collide internalAffairs payLaw e) : e = .commissioner :=
  h.1.1

end BihLaw.Findings.Bih1013
