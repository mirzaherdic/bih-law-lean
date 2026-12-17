import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0319, cross-check (MH-504)

Second formalization, written without reading `BihLaw.Findings.Bih0319` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20, 55/23, 59/26 applied by
hand) and
`corpus/rs/pravilnik-o-postupku-za-prijem-u-radni-odnos-u-srednjoj-skoli-i-nacinu-bodovanja-kriterijuma-za-prijem/`
(24/19, the Ministry's copy).

**The law.** Zakon o srednjem obrazovanju i vaspitanju:

* čl. 106 st. 1: "Direktor raspisuje javni konkurs za upražnjeno radno mjesto nastavnika, stručnog
  saradnika, sekretara i računovođe …"; st. 4: "Prilikom raspisivanja konkursa, u konkursu je potrebno
  navesti da li se prima pripravnik ili lice sa radnim iskustvom."
* čl. 108 st. 2: the hiring commission "dužna je da … sačini i predloži direktoru listu kandidata koji
  ispunjavaju uslove konkursa"; st. 3: "Direktor je dužan da primi u radni odnos prvog kandidata sa
  rang-liste za izbor kandidata."
* čl. 108 st. 5: "Ministar donosi pravilnik o postupku za prijem u radni odnos u srednjoj školi i načinu
  bodovanja kriterijuma za prijem."
* čl. 108 st. 6: "U pravilniku iz stava 5. ovog člana, kriterijumi za prijem radnika su: 1) vrijeme
  provedeno na evidenciji nezapolenih lica, … 2) prosjek ocjena tokom studiranja, 3) rezultati ostvareni
  na intervjuu i testu, 4) radni staž kandidata."
* čl. 111 st. 3: "Pripravnik je lice koje se prvi put zapošljava u struci."; st. 4: "Lice koje ima manje od
  šest mjeseci radnog iskustva u struci i nije ostvarilo uslove za polaganje stručnog ispita ima status
  pripravnika." So a trainee may have service outside the profession.

**The bylaw.** Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања
критеријума за пријем (24/19), adopted under čl. 108 st. 5:

* čl. 1: "… процедура пријема радника у јавним средњим школама (у даљем тексту: школа)."; čl. 2: schools
  hire "наставника, стручних сарадника, секретара и рачуновођа" under the law and the bylaw.
* čl. 9 st. 1: the scoring criteria for the list include "5) дужина радног стажа."
* čl. 9 st. 2: "Критеријум из става 1. тачка 5) овог члана бодује се ако је објављен конкурс за пријем у
  радни однос лица са радним искуством."
* čl. 16 st. 3: "Кандидат који је радни стаж остварио … ван васпитно-образовног рада … на основу тог
  радног стажа остварује за годину дана радног стажа 0,25 бодова." So service outside the profession is
  worth points where the criterion is scored.

**The collision.** A public secondary school announces a competition for a trainee teacher (čl. 106 st. 4).
A candidate who meets its conditions has three years of service in a job outside education and none in the
profession (so is a trainee, čl. 111 st. 3). The law makes the candidate's service one of the four criteria
of every ranking (čl. 108 st. 6 t. 4); the bylaw scores it only in competitions for persons with work
experience (čl. 9 st. 2), so not here. No ranking scores the service and leaves it unscored. A bylaw against
its law, neither yielding: genuine (`unsettled_of_rank_ne`).

**Readings.**

* čl. 108 st. 6 is read as binding for every competition of čl. 106 st. 1: it names the four criteria
  with no distinction between competitions for trainees and for persons with experience, though the law
  knows the distinction (čl. 106 st. 4, st. 5). St. 5 leaves the bylaw the manner of scoring, not the
  choice of criteria.
* čl. 9 st. 2 is read *a contrario* ('бодује се ако'): service is scored only in competitions for persons
  with experience. Read otherwise (scored at least there), it adds nothing to st. 1.
* The conduct is whether the candidate's service is scored on the ranking list (the commission's list of
  čl. 108 st. 2, from which the director must hire the first, st. 3).
-/

namespace BihLaw.Findings.Bih0319CrossCheck

open BihLaw

/-- The posts filled by competition (law čl. 106 st. 1; bylaw čl. 2), and the rest. -/
inductive Post where
  | teacher | associate | secretary | accountant | other
  deriving Repr, DecidableEq

def Post.byCompetition : Post → Bool
  | .other => false
  | _ => true

/-- A candidate in a competition for a post in a secondary school. -/
structure Situation where
  /-- a public secondary school (bylaw čl. 1) -/
  publicSchool : Bool
  post : Post
  /-- the competition says it hires a trainee ('prima se pripravnik', čl. 106 st. 4); otherwise a person
  with work experience -/
  traineeCompetition : Bool
  /-- the candidate meets the competition's conditions and is on the commission's list (čl. 108 st. 2) -/
  meetsConditions : Bool
  /-- months of service in the profession sought -/
  serviceInProfession : Nat
  /-- months of service outside education (bylaw čl. 16 st. 3) -/
  serviceOutside : Nat
  deriving Repr, DecidableEq

/-- Whether the candidate's length of service is scored on the ranking list. -/
structure Conduct where
  serviceScored : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def bylawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем",
    gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- Law čl. 108 st. 6 t. 4 (with čl. 106 st. 1, čl. 108 st. 2, 3, 5): "kriterijumi za prijem radnika su:
… 4) radni staž kandidata." Conditions: a candidate who meets the conditions of a competition for a post of
čl. 106 st. 1. Duty: the candidate's service is scored. -/
def serviceAlwaysCriterion : Norm Situation Conduct :=
  { source := lawSrc "čl. 108 st. 6",
    scope := fun s => s.post.byCompetition = true ∧ s.meetsConditions = true,
    deontic := .duty fun _ c => c.serviceScored = true }

/-- Bylaw čl. 9 st. 2 (with st. 1, čl. 1, 2): "Критеријум из става 1. тачка 5) овог члана бодује се ако је
објављен конкурс за пријем у радни однос лица са радним искуством." Conditions: a candidate who meets the
conditions of a competition of a public school for one of the bylaw's posts. Duty: score the service only in
a competition for persons with experience. -/
def serviceOnlyForExperienced : Norm Situation Conduct :=
  { source := bylawSrc "čl. 9 st. 2",
    scope := fun s => s.publicSchool = true ∧ s.post.byCompetition = true ∧ s.meetsConditions = true,
    deontic := .duty fun s c => c.serviceScored = true → s.traineeCompetition = false }

/-- A trainee-teacher competition in a public school; the candidate has 36 months of service outside
education and none in the profession (a trainee, čl. 111 st. 3). -/
def witness : Situation :=
  { publicSchool := true, post := .teacher, traineeCompetition := true, meetsConditions := true,
    serviceInProfession := 0, serviceOutside := 36 }

theorem collide : Collide serviceAlwaysCriterion serviceOnlyForExperienced witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have := h2 h1
  simp [witness] at this

/-- In a trainee competition the candidate's three years of outside service must be scored under the law
(čl. 108 st. 6 t. 4) and may not be under the bylaw (čl. 9 st. 2). A bylaw against its law, neither
yielding: genuine. -/
theorem conflict : GenuineConflict serviceAlwaysCriterion serviceOnlyForExperienced :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails serviceAlwaysCriterion serviceOnlyForExperienced witness :=
  (superior_beats_posterior (a := serviceAlwaysCriterion) (b := serviceOnlyForExperienced) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Control: in a competition for persons with work experience both norms are met by scoring the service. -/
theorem no_collision_experienced :
    ¬ Collide serviceAlwaysCriterion serviceOnlyForExperienced
      { witness with traineeCompetition := false } := by
  intro ⟨_, _, h⟩
  exact h ⟨true⟩ ⟨rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih0319CrossCheck
