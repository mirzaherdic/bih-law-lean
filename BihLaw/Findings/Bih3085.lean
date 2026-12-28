import BihLaw.Defeasible

/-!
# BIH-3085: a fire service trainee may not be older than 25 (Srednjobosanski kanton fire protection law čl. 108 st. 2) vs no different treatment by age in access to employment (state Zakon o zabrani diskriminacije čl. 2, 3, 6)

Formalized in MH-2695.

**Modelling choices.**
* Who acts: the cantonal or municipal civil protection body that has a professional fire unit and takes trainees (čl. 108 st. 1), deciding on one
  applicant for a trainee post. The conduct is whether the applicant is taken.
* 'Može se primiti lice koje … nije starije od 25 godina' is read as a condition: whoever does not meet it may not be taken. Čl. 157 tač. p, which fines
  the head of the body for taking such a person, says the same.
* The general conditions of the civil service and employees laws (čl. 105 st. 2, lead-in) are one field with the special ones of tač. a to c: the state norm
  asks that the applicant meet them all and would be chosen but for the age.
* Ages are full years. Whether a person of 25 years and some months is 'stariji od 25' is left aside; the witness is 27.
* Čl. 5 of the state law: its first sentence, tač. a (temporary special measures, among others for 'omladina') and tač. b (a determining requirement of
  the occupation) are exceptions and open terms, so `conflict` assumes that none holds. Tač. d speaks of the age for ending employment and for a pension,
  not for beginning work, and is met by no case of the model; the other items name other grounds.
* Priority: a cantonal and a state law, two legal orders; the state law is no constitution, and neither norm has a clause that gives way. Čl. 24 st. 1 puts the
  state law before other laws 'u postupcima po ovom zakonu'; the choice of a trainee is no such proceeding. So nothing settles the pair.
-/

namespace BihLaw.Findings.Bih3085

open BihLaw

/-- An applicant for a trainee post in a body that is taking trainees. -/
structure Applicant where
  /-- full years -/
  age : Nat
  /-- meets čl. 105 st. 2: the general conditions, schooling, health, no criminal proceedings or listed conviction -/
  meetsArticle105 : Bool
  /-- a trainee post is open and this applicant would be chosen for it if age were left out -/
  chosenButForAge : Bool
  deriving Repr

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o zaštiti od požara i vatrogastvu Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 15/12", article := article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article := article }

/-- Čl. 108 st. 2: 'Za vatrogasca pripravnika može se primiti lice koje ispunjava uvjete iz stava (2) člana 105. ovoga zakona i koje nije starije od 25
godina života.' Čl. 157 tač. p: a fine 'ako za vatrogasca pripravnika primi lice koje ne ispunjava uvjete iz stava (2) člana 108.' So a person who fails
either condition may not be taken. In force on 15. 12. 2012 (čl. 165). -/
def ageLimit : Norm Applicant Bool :=
  { source := cantonSource "čl. 108 st. 2, čl. 157 tač. p"
    enacted := 20121215
    scope := fun p => p.meetsArticle105 = false ∨ 25 < p.age
    deontic := .duty fun _ taken => taken = false }

/-- Čl. 5, first sentence. `Holds`: the refusal rests on an objective and reasonable justification. -/
def justified : OpenTerm Applicant :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := stateSource "čl. 5"
    decidedBy := "the court in the suit of čl. 12, or the court reviewing the decision"
    why := "the law gives no measure of what is objective and reasonable, and the fire protection law states no reason for the age" }

/-- Čl. 5 tač. a, with the legitimate aim and the proportion its second sentence asks for. `Holds`: all of these are met. -/
def specialMeasure : OpenTerm Applicant :=
  { term := "proizilaze iz provođenja ili donošenja privremenih posebnih mjera"
    source := stateSource "čl. 5 tač. a"
    decidedBy := "the court in the suit of čl. 12, or the court reviewing the decision"
    why := "the item names 'omladina'; the age limit has no end date and names no such aim, but whether it is such a measure, in proportion to its aim, is a judgment" }

/-- Čl. 5 tač. b, with the same legitimate aim and proportion. `Holds`: all of these are met. -/
def determiningRequirement : OpenTerm Applicant :=
  { term := "takvo obilježje predstavlja stvarni i određujući uslov u pogledu izbora zvanja"
    source := stateSource "čl. 5 tač. b"
    decidedBy := "the court in the suit of čl. 12, or the court reviewing the decision"
    why := "whether the nature of the work makes the age decisive, for a legitimate aim and in proportion to it, is a judgment" }

/-- The refusal would be due to age: everything else is met, the applicant would be chosen, and only the age limit stands in the way. -/
def DueToAge (p : Applicant) : Prop :=
  p.meetsArticle105 = true ∧ p.chosenButForAge = true ∧ 25 < p.age

/-- Čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje … starosna dob'; st. 2: 'na sve javne organe'; čl. 3 st. 1:
'u nepovoljniji položaj za razliku od nekog drugog lica … u sličnim situacijama'; čl. 6: 'općinskih institucija i tijela', tač. a 'pristup zaposlenju,
zanimanju'. Such an applicant may not be refused. Exceptions: čl. 5. In force on 5. 8. 2009. -/
def equalTreatment : Norm Applicant Bool :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 3 st. 1, čl. 6 tač. a"
    enacted := 20090805
    scope := DueToAge
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => justified.Holds s },
      { source := stateSource "čl. 5 tač. a", holds := fun s => specialMeasure.Holds s },
      { source := stateSource "čl. 5 tač. b", holds := fun s => determiningRequirement.Holds s }]
    deontic := .duty fun _ taken => taken = true }

/-- One of the exceptions of čl. 5 covers the refusal of `p`. -/
def Excepted (p : Applicant) : Prop :=
  justified.Holds p ∨ specialMeasure.Holds p ∨ determiningRequirement.Holds p

/-- Every applicant refused because of age alone, whom no exception of čl. 5 covers, falls under both norms. -/
theorem collide (p : Applicant) (hp : DueToAge p) (h : ¬ Excepted p) : Collide ageLimit equalTreatment p := by
  refine ⟨Norm.applies_of_no_exceptions rfl (Or.inr hp.2.2), ⟨hp, ?_⟩, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩
  intro e he hh
  simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact h (Or.inl hh)
  · exact h (Or.inr (Or.inl hh))
  · exact h (Or.inr (Or.inr hh))

/-- A healthy person of 27 with the required schooling, the best applicant for the trainee post. -/
def applicant : Applicant := { age := 27, meetsArticle105 := true, chosenButForAge := true }

theorem applicant_due_to_age : DueToAge applicant := ⟨rfl, rfl, by decide⟩

/-- The witness in words: a person of 27, fit and with the required schooling, is the best applicant for a trainee post in a municipal fire unit. The
cantonal law has the municipal body refuse, because the person is over 25; the state law forbids it to refuse for age, unless čl. 5 excepts the refusal. -/
theorem conflict (h : ¬ Excepted applicant) : GenuineConflict ageLimit equalTreatment :=
  ⟨applicant, collide applicant applicant_due_to_age h,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: where čl. 5 excepts the refusal, on any of the three grounds, nothing collides. -/
theorem no_collision_if_excepted (p : Applicant) (h : Excepted p) : ¬ Collide ageLimit equalTreatment p := by
  rcases h with h | h | h
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_self .., h⟩
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)), h⟩

/-- Control: up to 25 nothing collides. -/
theorem no_collision_up_to_25 (p : Applicant) (h : p.age ≤ 25) : ¬ Collide ageLimit equalTreatment p :=
  fun hc => Nat.not_lt.mpr h hc.2.1.1.2.2

/-- Control: an applicant who fails a condition of čl. 105 st. 2 is refused for that, and nothing collides. -/
theorem no_collision_if_unqualified (p : Applicant) (h : p.meetsArticle105 = false) : ¬ Collide ageLimit equalTreatment p :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.1)

end BihLaw.Findings.Bih3085
