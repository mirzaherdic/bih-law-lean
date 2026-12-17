import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0319: work experience as a hiring criterion: the four statutory criteria include the candidate's length of service, without condition (RS Zakon o srednjem obrazovanju i vaspitanju čl. 108 st. 6) vs service is scored only in competitions for persons with work experience (Pravilnik o postupku za prijem u radni odnos u srednjoj školi čl. 9 st. 2)

Zakon o srednjem obrazovanju i vaspitanju (Republika Srpska; Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied by hand in `corpus/`, not an official consolidated text; čl. 108 st. 5 and 6 as in
41/18) and the Minister's Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за
пријем (Službeni glasnik Republike Srpske 24/19, the Ministry's own copy; not amended), adopted under čl. 108 st. 5.
Formalized in MH-498.

Law čl. 108 st. 5: 'Ministar donosi pravilnik o postupku za prijem u radni odnos u srednjoj školi i načinu bodovanja
kriterijuma za prijem.' St. 6: 'U pravilniku iz stava 5. ovog člana, kriterijumi za prijem radnika su: 1) vrijeme
provedeno na evidenciji nezapolenih lica, …, 2) prosjek ocjena tokom studiranja, 3) rezultati ostvareni na intervjuu i
testu, 4) radni staž kandidata.' St. 3: 'Direktor je dužan da primi u radni odnos prvog kandidata sa rang-liste za
izbor kandidata.'
Law čl. 106 st. 4: 'Prilikom raspisivanja konkursa, u konkursu je potrebno navesti da li se prima pripravnik ili lice
sa radnim iskustvom.' Law čl. 111 st. 3: 'Pripravnik je lice koje se prvi put zapošljava u struci.'
Rulebook čl. 9 st. 1 tač. 5: 'дужина радног стажа'. St. 2: 'Критеријум из става 1. тачка 5) овог члана бодује се ако
је објављен конкурс за пријем у радни однос лица са радним искуством.'
Rulebook čl. 16 st. 3: service in the school on other posts, outside educational work, or as an unverified worker
'остварује за годину дана радног стажа 0,25 бодова'; čl. 17 st. 3: service 'у школи на другим пословима са истим
степеном стручне спреме'.

Modelling choices.
* Situation: a competition for a teacher's post and one candidate on the list: whether the competition is for a
  person with work experience or for a trainee (law čl. 106 st. 4), and the candidate's service that the rulebook
  counts (čl. 16, čl. 17), in months. Conduct: whether the candidate's service is scored on the ranking.
* Law čl. 108 st. 6 tač. 4 is a duty on the ranking the rulebook sets up: service is one of the four criteria, with no
  condition on the kind of competition. Encoded only where the candidate has service (scoring service of zero changes
  nothing).
* Rulebook čl. 9 st. 2 is read a contrario as a prohibition: service is scored 'ако је објављен конкурс за пријем у
  радни однос лица са радним искуством', so in a competition for a trainee it is not scored. The a contrario reading is
  in the citation.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`. Both govern since the rulebook entered into force (2019).
-/

namespace BihLaw.Findings.Bih0319

/-- A competition for a teacher's post and one candidate who meets its conditions. -/
structure Application where
  /-- The competition is for a person with work experience, not for a trainee (law čl. 106 st. 4). -/
  forExperienced : Bool
  /-- The candidate's service of a kind the rulebook counts (čl. 16, čl. 17), in months. -/
  serviceMonths : Nat
  deriving Repr

/-- How the hiring committee builds the ranking for this candidate. -/
structure Scoring where
  /-- The candidate's length of service is scored. -/
  serviceScored : Bool
  deriving DecidableEq, Repr

def lawSrc : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article := "čl. 108 st. 6 tač. 4" }

def rulebookSrc : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем",
    gazette := "Službeni glasnik Republike Srpske 24/19", article := "čl. 9 st. 2 (a contrario)" }

/-- Law čl. 108 st. 6: "U pravilniku iz stava 5. ovog člana, kriterijumi za prijem radnika su: … 4) radni staž
kandidata."

Conditions encoded: a candidate with service (no condition on the kind of competition). Compliant: his service is
scored. -/
def serviceCriterion : Norm Application Scoring :=
  { source := lawSrc
    scope := fun a => 0 < a.serviceMonths
    deontic := .duty fun _ s => s.serviceScored = true }

/-- Rulebook čl. 9 st. 2: "Критеријум из става 1. тачка 5) овог члана бодује се ако је објављен конкурс за пријем у
радни однос лица са радним искуством." Read a contrario.

Conditions encoded: a competition for a trainee. Compliant: service is not scored. -/
def notScoredForTrainees : Norm Application Scoring :=
  { source := rulebookSrc
    enacted := 20190330
    scope := fun a => a.forExperienced = false
    deontic := .duty fun _ s => s.serviceScored = false }

/-- Witness: a competition for a trainee mathematics teacher; the candidate worked three years as the school's
accountant (service in the school on another post, rulebook čl. 16 st. 3, čl. 17 st. 3). -/
def witness : Application := { forExperienced := false, serviceMonths := 36 }

theorem collide : Collide serviceCriterion notScoredForTrainees witness :=
  ⟨Norm.applies_of_no_exceptions rfl (by decide : 0 < 36), Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩

/-- The witness in words: a secondary school advertises a mathematics teacher's post for a trainee (law čl. 106
st. 4). A candidate who holds a degree in economics worked three years as the school's accountant, then took a degree in
mathematics; as a teacher he is employed in the profession for the first time (čl. 111 st. 3). In a competition for
persons with experience the rulebook would score that service (čl. 16 st. 3: 0,25 points a year). Law čl. 108 st. 6
makes the candidate's service one of the four criteria in every competition; rulebook čl. 9 st. 2 scores it only in
competitions for persons with experience, so here it is not scored. The ranking decides who is hired (čl. 108 st. 3).
The bylaw departs from its law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict serviceCriterion notScoredForTrainees :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0319
