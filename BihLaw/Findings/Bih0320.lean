import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0320: Applicants for practical-training teacher posts without a 240-ECTS degree

The law lets persons with another level of qualification hold practical-training teacher posts, as the rulebook on
teachers' professional profiles provides (Zakon o srednjem obrazovanju i vaspitanju čl. 104 st. 4); the hiring rulebook
makes every applicant submit a diploma of a four-year first cycle with at least 240 ECTS, and an incomplete application
is not considered (Правилник о поступку за пријем у радни однос у средњој школи 24/19, čl. 6 st. 1-2 tač. 1, čl. 7
st. 3).

Formalized in MH-586 (candidate of MH-146; the qualifications rulebook for technical and vocational schools ingested in
MH-580).

Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26; the
amending acts applied by hand), GLAVA IX - RADNICI ŠKOLE. čl. 104 st. 1 tač. 1: a teacher 'ima završen najmanje prvi
ciklus studijskog programa u četvorogodišnjem trajanju, sa ostvarenih najmanje 240 ECTS bodova ili ekvivalent i
stručno zvanje u određenoj oblasti'; čl. 4 tač. 18: 'ekvivalent podrazumijeva zvanja stečena prema propisima iz
oblasti visokog obrazovanja koja su važila do 2006. godine'. čl. 104 st. 4: 'Izuzetno od stava 1. tačka 1) ovog
člana, poslove nastavnika praktične nastave mogu izvoditi i lica sa drugim stepenom stručne spreme, u skladu sa
pravilnikom kojim se definišu stručni profili i zvanja nastavnika i stručnih saradnika.' čl. 104 st. 12: the minister
makes the rulebook on the professional profiles and titles of teachers in technical and vocational schools; čl. 173
tač. 16 names it among the rulebooks to be made; čl. 175: 'Do donošenja propisa iz čl. 172, 173. i 174. ovog zakona,
primjenjivaće se podzakonski propisi doneseni na osnovu Zakona o srednjem obrazovanju i vaspitanju („Službeni glasnik
Republike Srpske“, br. 74/08, 106/09, 104/11 i 33/14), koji nisu u suprotnosti sa odredbama ovog zakona.' čl. 106
st. 1, čl. 108 st. 2-3: competition, rank list of candidates 'koji ispunjavaju uslove konkursa', the director employs
the first.

Правилник о врсти стручне спреме наставника и стручних сарадника у средњим техничким и средњим стручним школама
(Službeni glasnik Republike Srpske 29/12, 80/14, 83/15; made under the law 74/08 čl. 76 st. 7). No rulebook under čl. 104
st. 12 has been made (meta.json of that act: the Ministry's page and the gazette's act lists 2012-2026), so this one
applies under čl. 175, as the rulebook čl. 104 st. 4 refers to; it is not contrary to the law on this point, since
čl. 104 st. 4 itself admits other levels for practical training. čl. 9: for mechanical engineering and metalworking
'наставу и друге облике образовно-васпитног рада из стручних предмета могу изводити наставници који имају стручну
спрему као што је утврђено Прилогом број 5'. Prilog 5, row of the occupations АУТОМЕХАНИЧАР … ПРЕЦИЗНИ МЕХАНИЧАР,
subject Практична настава: 'За занимање ауто-механичар: - пети степен стручне спреме – ауто-механичар;'.

Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем (Službeni glasnik
Republike Srpske 24/19, made under law čl. 108 st. 5; the Ministry's copy). čl. 2: it governs the hiring of teachers,
professional associates, secretaries and accountants. čl. 6 st. 1: 'Уз потписану пријаву и документацију из члана 5.
овог правилника, потребно је доставити документацију на основу које се доказује испуњеност посебних услова …'. st. 2:
'Документација из става 1. овог члана подразумијева: 1) овјерену фото-копију дипломе о завршеном првом циклусу
студијског програма у четверогодишњем трајању са најмање остварених 240 ECTS бодова у којој је наведено стручно звање
у одређеној области или еквивалент,' (other items are conditional: 'уколико …', 'које је дужан доставити кандидат
за наставника који …'; item 1 is not). čl. 7 st. 3: 'Неблаговремене и непотпуне пријаве кандидата на јавни конкурс
Комисија не разматра, … а након тога предлаже директору школе доношење закључка којим се пријава одбацује.' The
rulebook has no rule for practical-training posts.

Modelling choices.
* Situation: a candidate for a vacant teacher's post in an RS public technical or vocational school, filled by
  competition: whether the post is one of practical training, whether the qualifications rulebook admits his
  qualification for it, whether he holds a 240-ECTS diploma or the equivalent, whether he meets the other conditions
  (general conditions, medical certificate, examination or an intern's post), and the čl. 102 st. 4 bar. Conduct:
  whether the school employs him on the post through the competition.
* Law čl. 104 st. 4 is read as a permission: a person with another level of qualification that the profiles rulebook
  admits may do the work of a practical-training teacher, so the school may employ him. 'Drugi stepen' in the witness
  is lower (the fifth level, a specialist worker's secondary qualification). čl. 102 st. 4 is its `Exception`.
* Rulebook čl. 6 st. 1-2 tač. 1 with čl. 7 st. 3: an application without the 240-ECTS diploma (or the pre-2006
  equivalent title) is incomplete and rejected unconsidered, so the candidate cannot be ranked or employed (law čl. 108
  st. 3). Encoded as a duty: he is not employed. The reading taken is the words: item 1 names the 240-ECTS diploma for
  every applicant, while the items the rulebook means only for some applicants say so. The other reading (the item
  asks for the diploma the post requires) is doubt (1) of the candidate, not taken; under it nothing collides
  (`no_collision_as_applicable`).
* Priority: a bylaw against its law, one legal order; neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0320

/-- A candidate for a vacant teacher's post in an RS public technical or vocational school. -/
structure Candidate where
  /-- A vacant teacher's post in a public secondary school, filled by public competition (law čl. 106 st. 1;
  rulebook čl. 1-2). -/
  vacancyByCompetition : Bool
  /-- The post is one of a practical-training teacher (law čl. 104 st. 4). -/
  practicalTraining : Bool
  /-- The qualifications rulebook (29/12, 80/14, 83/15, applied under law čl. 175) admits his qualification for the
  subject and occupation of the post. -/
  admittedByProfilesRulebook : Bool
  /-- He holds a diploma of a four-year first cycle with at least 240 ECTS and a professional title, or the pre-2006
  equivalent (law čl. 104 st. 1 tač. 1, čl. 4 tač. 18; rulebook čl. 6 st. 2 tač. 1). -/
  degree240 : Bool
  /-- He meets the other conditions: the general conditions of the labour law, the medical certificate, the
  professional examination (or the competition is for an intern) (law čl. 104 st. 1 tač. 2-3). -/
  meetsOtherConditions : Bool
  /-- He falls under the bar of law čl. 102 st. 4. -/
  barredByCl102 : Bool
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем",
    gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- Law čl. 102 st. 4: 'Rad u školi ne može obavljati lice koje je pravosnažnom presudom osuđivano ili ako je protiv
njega pokrenut krivični postupak za krivična djela …'. -/
def criminalBar : Exception Candidate :=
  { source := lawSrc "čl. 102 st. 4"
    holds := fun c => c.barredByCl102 = true }

/-- Law čl. 104 st. 4: 'Izuzetno od stava 1. tačka 1) ovog člana, poslove nastavnika praktične nastave mogu izvoditi i
lica sa drugim stepenom stručne spreme, u skladu sa pravilnikom kojim se definišu stručni profili i zvanja nastavnika i
stručnih saradnika.'

Conditions encoded: a vacant post filled by competition; a practical-training post; a qualification the profiles
rulebook admits for it; the other conditions of čl. 104 st. 1 (tač. 2-3) and the labour law. Exception: čl. 102 st. 4.
Allowed: the school employs him on the post. -/
def lawPracticalTraining : Norm Candidate Bool :=
  { source := lawSrc "čl. 104 st. 4"
    scope := fun c => c.vacancyByCompetition = true ∧ c.practicalTraining = true ∧
      c.admittedByProfilesRulebook = true ∧ c.meetsOtherConditions = true
    exceptions := [criminalBar]
    deontic := .permission fun _ employed => employed = true }

/-- Rulebook čl. 6 st. 2 tač. 1 with st. 1 and čl. 7 st. 3: 'овјерену фото-копију дипломе о завршеном првом циклусу
студијског програма у четверогодишњем трајању са најмање остварених 240 ECTS бодова у којој је наведено стручно звање
у одређеној области или еквивалент,'; 'Неблаговремене и непотпуне пријаве кандидата на јавни конкурс Комисија не
разматра, … предлаже директору школе доношење закључка којим се пријава одбацује.'

Conditions encoded: a vacant post filled by competition; the candidate has no 240-ECTS diploma or equivalent.
Compliant: he is not employed through the competition. -/
def rulebookDiploma : Norm Candidate Bool :=
  { source := rulebookSrc "čl. 6 st. 2 tač. 1"
    enacted := 20190330
    scope := fun c => c.vacancyByCompetition = true ∧ c.degree240 = false
    deontic := .duty fun _ employed => employed = false }

/-- Witness: a public vocational school advertises a vacant post of practical-training teacher for the occupation car
mechanic, for a person with work experience. A car mechanic of the fifth level (Prilog 5 admits 'пети степен стручне
спреме – ауто-механичар' for that occupation's practical training), who earlier worked as a practical-training teacher
on a fixed-term contract and passed the professional examination, applies with a medical certificate. He has no
higher education and is not barred by čl. 102 st. 4. -/
def witness : Candidate :=
  { vacancyByCompetition := true, practicalTraining := true, admittedByProfilesRulebook := true, degree240 := false,
    meetsOtherConditions := true, barredByCl102 := false }

theorem law_applies : lawPracticalTraining.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [lawPracticalTraining, List.mem_singleton] at he
  subst he
  simp [criminalBar, witness]

theorem collide : Collide lawPracticalTraining rulebookDiploma witness :=
  ⟨law_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨true, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a fifth-level car mechanic, whose qualification the qualifications rulebook admits for
practical training in car mechanics, applies for such a post. The law lets him do that work and so lets the school
employ him (čl. 104 st. 4); the hiring rulebook requires a 240-ECTS diploma in every application and rejects his,
lacking it, as incomplete (čl. 6 st. 2 tač. 1, čl. 7 st. 3), so he cannot be ranked or employed. Bylaw against its
law, neither yields: no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict lawPracticalTraining rulebookDiploma :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a candidate for practical training who holds a 240-ECTS degree (a graduate mechanical engineer, also in
Prilog 5) meets the rulebook; nothing collides. -/
theorem no_collision_graduate :
    ¬ Collide lawPracticalTraining rulebookDiploma { witness with degree240 := true } :=
  fun ⟨_, ⟨⟨_, h⟩, _⟩, _⟩ => Bool.noConfusion h

/-- Control: a post that is not one of practical training (a vocational-theory subject) gets no exception from the
degree; the law does not let the school employ him; nothing collides. -/
theorem no_collision_theory_post :
    ¬ Collide lawPracticalTraining rulebookDiploma { witness with practicalTraining := false } :=
  fun ⟨⟨⟨_, h, _⟩, _⟩, _⟩ => Bool.noConfusion h

/-- The other reading of rulebook čl. 6 st. 2 tač. 1 (doubt 1 of the candidate, not taken): the item asks for the
diploma the post requires, so a candidate the law admits to practical training without a degree is not required to
submit one. -/
def rulebookAsApplicable : Norm Candidate Bool :=
  { rulebookDiploma with
    scope := fun c => c.vacancyByCompetition = true ∧ c.degree240 = false ∧
      ¬ (c.practicalTraining = true ∧ c.admittedByProfilesRulebook = true) }

/-- Control: on that reading nothing collides anywhere. -/
theorem no_collision_as_applicable : ∀ c, ¬ Collide lawPracticalTraining rulebookAsApplicable c :=
  fun _ ⟨⟨⟨_, hp, ha, _⟩, _⟩, ⟨⟨_, _, hn⟩, _⟩, _⟩ => hn ⟨hp, ha⟩

end BihLaw.Findings.Bih0320
