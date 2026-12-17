import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0169: a doctor of medicine may lead a family medicine team in a dom zdravlja without time limit (ZZZ čl. 58 st. 6) vs doctors of medicine may work in family medicine teams in a dom zdravlja only until 31 December 2030 (ZZZ čl. 224 st. 1)

Zakon o zdravstvenoj zaštiti (RS; Službeni glasnik Republike Srpske 57/22, 62/25, 59/26; not an official
consolidated text, the corpus's consolidation). Čl. 58 st. 6 is the text 62/25 (its čl. 8) gave it; čl. 224 st. 1
has 'u domu zdravlja' from 62/25 (its čl. 70, which replaced 'u zdravstvenim ustanovama' and deleted st. 3).
Formalized in MH-432.

Čl. 58: the family medicine team is led by a specialist of family medicine (st. 2); 'Izuzetno od stava 2. ovog
člana, tim porodične medicine može voditi i doktor medicine i doktor medicine specijalista druge grane medicine u
skladu sa aktom o unutrašnjoj organizaciji i sistematizaciji radnih mjesta u domu zdravlja' (st. 6). No date.

Čl. 224 (transitional and final provisions): 'Do potpunog sprovođenja modela porodične medicine na području
Republike, poslove u timu porodične medicine u domu zdravlja mogu obavljati doktori medicine najkasnije do 31.
decembra 2030. godine' (st. 1); 'Doktori medicine iz stava 1. ovog člana obavezni su da završe specijalizaciju iz
porodične medicine najkasnije do 31. decembra 2030. godine' (st. 2).

Reading. Čl. 224 st. 1 is worded as a permission with an end ('mogu … najkasnije do'). Read *a contrario*, after
31 December 2030 (or earlier, once the model is fully implemented) doctors of medicine may not do the work of a
family medicine team in a dom zdravlja; st. 2, which obliges them to specialise by the same day, and the opening
words ('Do potpunog sprovođenja modela') show the end is meant to bind. The prohibition is cited as
'čl. 224 st. 1 (a contrario)'. Leading a team is work in the team.

Modelling choices.
* Situation: a post in a family medicine team of a dom zdravlja: the year, the doctor's qualification, whether
  the post is the team's leader, whether the dom zdravlja's act on internal organisation and job classification
  provides for it, and whether the family medicine model is fully implemented in the Republic (a state of
  affairs, not an open term: it widens only the prohibition, and the witness does not use it).
* Conduct: the doctor does the work of the post (`true`) or not.
* No priority clause between the two: 'Izuzetno od stava 2.' in čl. 58 st. 6 departs from st. 2 only. Both
  provisions are in one act and owe their wording to the same amending law, so *posterior* does not order them;
  their conditions cross (čl. 58 st. 6 also allows specialists of another branch and has no date; čl. 224 also
  covers team members who do not lead), so *specialis* does not either.
-/

namespace BihLaw.Findings.Bih0169

/-- The qualification of the doctor. -/
inductive Qualification where
  /-- Specialist of family medicine (čl. 58 st. 2). -/
  | familyMedicineSpecialist
  /-- Doctor of medicine without specialisation (čl. 58 st. 6, čl. 224 st. 1 'doktori medicine'). -/
  | doctorOfMedicine
  /-- Specialist of another branch of medicine (čl. 58 st. 6). -/
  | otherSpecialist
  deriving Repr, DecidableEq

/-- A post in a family medicine team of a dom zdravlja. -/
structure Post where
  /-- The calendar year in which the work is done. -/
  year : Nat
  qualification : Qualification
  /-- The post is that of the team's leader ('voditi', čl. 58 st. 6); otherwise another post in the team. -/
  leader : Bool
  /-- The dom zdravlja's act on internal organisation and job classification provides for the post so filled
  (čl. 58 st. 6 'u skladu sa aktom o unutrašnjoj organizaciji i sistematizaciji radnih mjesta u domu zdravlja'). -/
  jobActProvides : Bool
  /-- The family medicine model is fully implemented in the Republic (čl. 224 st. 1 'Do potpunog sprovođenja
  modela porodične medicine na području Republike'). -/
  modelImplemented : Bool
  deriving Repr

/-- Conduct: the doctor does the work of the post. -/
abbrev Works := Bool

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službeni glasnik Republike Srpske 57/22, 62/25, 59/26", article }

/-- Čl. 58 st. 6: "Izuzetno od stava 2. ovog člana, tim porodične medicine može voditi i doktor medicine i doktor
medicine specijalista druge grane medicine u skladu sa aktom o unutrašnjoj organizaciji i sistematizaciji radnih
mjesta u domu zdravlja."

Conditions encoded: the post of team leader, a doctor of medicine or a specialist of another branch, as the dom
zdravlja's job classification act provides. No date. Allowed: the doctor leads the team. -/
def mayLead : Norm Post Works :=
  { source := source "čl. 58 st. 6"
    scope := fun s => s.leader = true ∧
      (s.qualification = .doctorOfMedicine ∨ s.qualification = .otherSpecialist) ∧ s.jobActProvides = true
    deontic := .permission fun _ w => w = true }

/-- Čl. 224 st. 1 (a contrario): "Do potpunog sprovođenja modela porodične medicine na području Republike, poslove
u timu porodične medicine u domu zdravlja mogu obavljati doktori medicine najkasnije do 31. decembra 2030. godine."
With st. 2: "Doktori medicine iz stava 1. ovog člana obavezni su da završe specijalizaciju iz porodične medicine
najkasnije do 31. decembra 2030. godine."

Conditions encoded (of the prohibition read from st. 1): a doctor of medicine without specialisation, any post in
the team, after 2030 or once the model is fully implemented. Compliant: the doctor does not do the work. -/
def notAfter2030 : Norm Post Works :=
  { source := source "čl. 224 st. 1 (a contrario)"
    scope := fun s => s.qualification = .doctorOfMedicine ∧ (2030 < s.year ∨ s.modelImplemented = true)
    deontic := .duty fun _ w => w = false }

/-- Witness: in 2031, with the family medicine model not yet fully implemented, a dom zdravlja's job
classification act assigns the leadership of a family medicine team to a doctor of medicine who has not
specialised. -/
def witness : Post :=
  { year := 2031, qualification := .doctorOfMedicine, leader := true, jobActProvides := true,
    modelImplemented := false }

theorem collide : Collide mayLead notAfter2030 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (by decide)⟩,
    true, rfl, Bool.noConfusion⟩

/-- Until the end of 2030, while the model is not fully implemented, there is no collision. -/
theorem no_collision_until_2030 (s : Post) (hy : s.year ≤ 2030) (hm : s.modelImplemented = false) :
    ¬ Collide mayLead notAfter2030 s := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  rcases h with h | h
  · exact absurd hy (Nat.not_le_of_gt h)
  · rw [hm] at h; exact Bool.noConfusion h

/-- A specialist of another branch leading a team in 2029: čl. 58 st. 6 only. -/
def otherSpecialistLeads : Post :=
  { year := 2029, qualification := .otherSpecialist, leader := true, jobActProvides := true,
    modelImplemented := false }

/-- A doctor of medicine working in a team, not as its leader, in 2031: čl. 224 st. 1 only. -/
def doctorMember : Post :=
  { year := 2031, qualification := .doctorOfMedicine, leader := false, jobActProvides := true,
    modelImplemented := false }

/-- The witness in words: in 2031 a dom zdravlja's job classification puts a doctor of medicine without
specialisation at the head of a family medicine team. Čl. 58 st. 6 allows it, with no time limit; čl. 224 st. 1
allows doctors of medicine to work in family medicine teams of a dom zdravlja only until 31 December 2030 and,
read *a contrario* with st. 2, not after. Both are provisions of one act with no clause on priority, whose
conditions cross: neither is strictly narrower, and *posterior* does not order provisions of one act. The collision
is genuine. -/
theorem conflict : GenuineConflict mayLead notAfter2030 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherSpecialistLeads) ⟨rfl, Or.inr rfl, rfl⟩
        (fun ⟨h, _⟩ => Qualification.noConfusion h))
      (not_moreSpecific_of (t := doctorMember) ⟨rfl, Or.inl (by decide)⟩
        (fun ⟨h, _⟩ => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0169
