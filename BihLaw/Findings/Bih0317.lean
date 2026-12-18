import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0317: Citizenship as a condition for applying for a teacher's post in an RS public secondary school

The hiring rulebook makes citizenship of Republika Srpska or of BiH a general condition of applying (Правилник о
поступку за пријем у радни однос у средњој школи 24/19, čl. 5 st. 1 tač. 1); the law lets any person who meets the
general conditions of the labour law and its own special conditions perform a teacher's work (Zakon o srednjem
obrazovanju i vaspitanju čl. 104 st. 1, with Zakon o radu čl. 26 and čl. 31, and the Zakon o zapošljavanju stranih
državljana i lica bez državljanstva čl. 10 st. 2).

Formalized in MH-586 (candidate of MH-146; the foreigners' employment law ingested in MH-580).

Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26; the
amending acts applied by hand), GLAVA IX - RADNICI ŠKOLE. čl. 104 st. 1: 'Poslove nastavnika može da obavlja lice
koje, osim opštih uslova utvrđenih opštim propisom o radu, ispunjava i sljedeće posebne uslove: 1) ima završen
najmanje prvi ciklus studijskog programa u četvorogodišnjem trajanju, sa ostvarenih najmanje 240 ECTS bodova ili
ekvivalent i stručno zvanje u određenoj oblasti, 2) ima ljekarsko uvjerenje o psihičkoj i fizičkoj sposobnosti za rad
sa učenicima, 3) ima položen stručni ispit za rad u nastavi, osim ako se javni konkurs raspisuje za prijem
pripravnika.' čl. 102 st. 4 bars persons convicted of, or under criminal proceedings for, listed offences, and persons
in the register of sex offenders against children. čl. 103 st. 2: matters of employment the law does not regulate are
governed by 'opšti propis o radu'. čl. 106 st. 1: a vacant teacher's post is filled by public competition; čl. 108
st. 2-3: the committee lists the candidates 'koji ispunjavaju uslove konkursa' and the director 'dužan je da primi u
radni odnos prvog kandidata sa rang-liste'. čl. 108 st. 5: 'Ministar donosi pravilnik o postupku za prijem u radni
odnos u srednjoj školi i načinu bodovanja kriterijuma za prijem.' The law names no condition of citizenship for
teachers (its only words on foreigners are čl. 3, pupils, and čl. 145 st. 3, recognition of documents).

Zakon o radu (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21, 119/21, 112/23, 39/24, 28/26, 59/26), čl. 26:
'Radni odnos može da se zasnuje sa licem koje ima najmanje 15 godina, odgovarajuću zdravstvenu sposobnost i koje
ispunjava druge uslove utvrđene posebnim zakonom, opštim aktom poslodavca, aktom o sistematizaciji ili posebnom
odlukom poslodavca.' čl. 31: 'Strani državljanin ili lice bez državljanstva može da zasnuje radni odnos pod uslovima
utvrđenim ovim zakonom i posebnim zakonom.' čl. 2 st. 2: the law applies to employees of 'javnim službama'.

Zakon o zapošljavanju stranih državljana i lica bez državljanstva (Službeni glasnik Republike Srpske 24/09, 117/11,
56/22), the special law of Zakon o radu čl. 31: čl. 1 st. 2, a foreigner is 'svako lice koje nema državljanstvo
Republike Srpske, odnosno Bosne i Hercegovine'; čl. 4, a foreigner needs a work permit besides the general conditions;
čl. 10 st. 2: 'Stranci sa odobrenim stalnim boravkom u BiH … imaju pravo na rad u Republici Srpskoj kao i njeni
građani, bez obaveze pribavljanja radne dozvole.'

Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем (Službeni glasnik
Republike Srpske 24/19, made under law čl. 108 st. 5; in force on the eighth day after publication on 22. 3. 2019,
čl. 25; the Ministry's copy). čl. 1-2: hiring of teachers, professional associates, secretaries and accountants in
public secondary schools. čl. 5 st. 1: 'Општи услови које кандидат треба да испуњава приликом пријављивања на јавни
конкурс су: 1) да је држављанин Републике Српске или Босне и Херцеговине, а то се доказује увјерењем о држављанству,'.
čl. 7 st. 2: the committee 'констатује да ли кандидат формално-правно задовољава услове тражене јавним конкурсом';
čl. 20 st. 1: the rank list holds the 'кандидата који испуњавају услове конкурса'.

Modelling choices.
* Situation: a candidate for a vacant teacher's post in an RS public secondary school, filled by public competition
  (law čl. 106 st. 1; rulebook čl. 1-2). Conduct: whether the school employs him on that post through the competition.
* Law čl. 104 st. 1 is read as a permission: a person who meets its conditions may do a teacher's work, so the school
  may employ him on the vacant post. Its 'opšti uslovi utvrđeni opštim propisom o radu' are Zakon o radu čl. 26 (age,
  health, other conditions of a special law or of the employer's own acts), and for a foreigner čl. 31 with the
  foreigners' employment law (work permit, or none under its čl. 10 st. 2). The employer's own acts (čl. 26) are a
  field, so a school whose general act lawfully adds a condition he does not meet is outside the permission (doubt 2 of
  the candidate; control `no_collision_school_act`).
* Law čl. 102 st. 4 is an `Exception` of the permission (written in another article).
* Rulebook čl. 5 st. 1 tač. 1 with čl. 7 st. 2 and čl. 20 st. 1: a candidate who is not a citizen of RS or BiH does not
  meet the general conditions, is not on the rank list, and so cannot be employed through the competition (law
  čl. 108 st. 3 binds the director to the rank list). Encoded as a duty: he is not employed.
* The rulebook is none of the acts Zakon o radu čl. 26 lets add conditions: it is not a 'posebni zakon' (it is a bylaw
  of the minister), and not an 'opšti akt poslodavca', 'akt o sistematizaciji' or 'posebna odluka poslodavca' (the
  employer is the school, law čl. 103 st. 1). Whether the minister's mandate (čl. 108 st. 5: procedure and scoring)
  covers conditions of eligibility at all is a further legality question, not needed for the collision.
* Priority: a bylaw against its law, one legal order; neither yields: `unsettled_of_rank_ne` (*lex superior* names the
  law, which does not settle).
-/

namespace BihLaw.Findings.Bih0317

/-- A candidate for a vacant teacher's post in an RS public secondary school. -/
structure Candidate where
  /-- The post is a vacant teacher's post in a public secondary school, filled by public competition (law čl. 106
  st. 1; rulebook čl. 1-2). -/
  vacancyByCompetition : Bool
  /-- He is a citizen of Republika Srpska or of Bosnia and Herzegovina. -/
  citizenRsOrBih : Bool
  /-- He is at least 15 years old (Zakon o radu čl. 26). -/
  atLeast15 : Bool
  /-- He has the appropriate health capacity (Zakon o radu čl. 26) and the medical certificate of law čl. 104 st. 1
  tač. 2. -/
  health : Bool
  /-- He may work in RS under the special law on the employment of foreigners: a citizen, or a foreigner with a work
  permit (čl. 4) or needing none (čl. 10). -/
  mayWorkUnderForeignersLaw : Bool
  /-- He meets every other condition a special law, the school's general act, its systematisation act or a decision of
  the school sets for the post (Zakon o radu čl. 26). -/
  meetsEmployerConditions : Bool
  /-- A first cycle of four years with at least 240 ECTS or the equivalent, and a professional title in the field (law
  čl. 104 st. 1 tač. 1). -/
  degree240 : Bool
  /-- He has passed the professional examination, or the competition is for an intern (law čl. 104 st. 1 tač. 3). -/
  examOrIntern : Bool
  /-- He falls under the bar of law čl. 102 st. 4 (conviction or proceedings for the listed offences, or the
  register). -/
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
njega pokrenut krivični postupak za krivična djela …, niti lice koje se vodi u Registru …'. -/
def criminalBar : Exception Candidate :=
  { source := lawSrc "čl. 102 st. 4"
    holds := fun c => c.barredByCl102 = true }

/-- Law čl. 104 st. 1: 'Poslove nastavnika može da obavlja lice koje, osim opštih uslova utvrđenih opštim propisom o
radu, ispunjava i sljedeće posebne uslove: …'; with Zakon o radu čl. 26 ('najmanje 15 godina, odgovarajuću zdravstvenu
sposobnost i koje ispunjava druge uslove utvrđene posebnim zakonom, opštim aktom poslodavca, aktom o sistematizaciji
ili posebnom odlukom poslodavca') and čl. 31 (a foreigner 'pod uslovima utvrđenim ovim zakonom i posebnim zakonom').

Conditions encoded: a vacant teacher's post filled by competition; at least 15; health and the medical certificate;
may work under the foreigners' employment law; meets the employer's own conditions; the degree; the examination (or an
intern's post). Exception: čl. 102 st. 4. Allowed: the school employs him on the post. -/
def lawMayTeach : Norm Candidate Bool :=
  { source := lawSrc "čl. 104 st. 1"
    scope := fun c => c.vacancyByCompetition = true ∧ c.atLeast15 = true ∧ c.health = true ∧
      c.mayWorkUnderForeignersLaw = true ∧ c.meetsEmployerConditions = true ∧ c.degree240 = true ∧
      c.examOrIntern = true
    exceptions := [criminalBar]
    deontic := .permission fun _ employed => employed = true }

/-- Rulebook čl. 5 st. 1 tač. 1: 'Општи услови које кандидат треба да испуњава приликом пријављивања на јавни конкурс
су: 1) да је држављанин Републике Српске или Босне и Херцеговине, …'; with čl. 7 st. 2 and čl. 20 st. 1 (only the
candidates who meet the conditions are ranked) and law čl. 108 st. 3 (the director employs from the rank list).

Conditions encoded: a vacant teacher's post in a public secondary school filled by competition; the candidate is not
a citizen of RS or BiH. Compliant: he is not employed through the competition. -/
def rulebookCitizenship : Norm Candidate Bool :=
  { source := rulebookSrc "čl. 5 st. 1 tač. 1"
    enacted := 20190330
    scope := fun c => c.vacancyByCompetition = true ∧ c.citizenRsOrBih = false
    deontic := .duty fun _ employed => employed = false }

/-- Witness: a public grammar school in Bijeljina advertises a post of mathematics teacher for an intern (law čl. 104
st. 1 tač. 3, čl. 106 st. 4). A 26-year-old citizen of the Republic of Serbia only, who holds approved permanent
residence in BiH (so needs no work permit, foreigners' employment law čl. 10 st. 2) and a 240-ECTS degree in
mathematics with the title of professor of mathematics from the University of Banja Luka, applies with a medical
certificate. The school's general and systematisation acts set no condition he does not meet; he has no conviction or
pending proceedings. -/
def witness : Candidate :=
  { vacancyByCompetition := true, citizenRsOrBih := false, atLeast15 := true, health := true,
    mayWorkUnderForeignersLaw := true, meetsEmployerConditions := true, degree240 := true, examOrIntern := true,
    barredByCl102 := false }

theorem law_applies : lawMayTeach.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [lawMayTeach, List.mem_singleton] at he
  subst he
  simp [criminalBar, witness]

theorem collide : Collide lawMayTeach rulebookCitizenship witness :=
  ⟨law_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨true, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a foreign citizen with permanent residence in BiH, who meets the labour law's general
conditions (age, health, the foreigners' law, the school's own acts) and the education law's special conditions for an
intern's post, applies for it. The law lets him do a teacher's work and so lets the school employ him (čl. 104 st. 1);
the rulebook excludes him because he is not a citizen of RS or BiH (čl. 5 st. 1 tač. 1), so he cannot be ranked or
employed. The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names
the law). -/
theorem conflict : GenuineConflict lawMayTeach rulebookCitizenship :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a citizen of RS or BiH falls outside the rulebook's condition; nothing collides. -/
theorem no_collision_citizen :
    ¬ Collide lawMayTeach rulebookCitizenship { witness with citizenRsOrBih := true } :=
  fun ⟨_, ⟨⟨_, h⟩, _⟩, _⟩ => Bool.noConfusion h

/-- Control: where the school's own general or systematisation act lawfully makes citizenship a condition of the post
(Zakon o radu čl. 26, doubt 2 of the candidate), the law does not let the school employ him; nothing collides. -/
theorem no_collision_school_act :
    ¬ Collide lawMayTeach rulebookCitizenship { witness with meetsEmployerConditions := false } :=
  fun ⟨⟨⟨_, _, _, _, h, _⟩, _⟩, _⟩ => Bool.noConfusion h

/-- Control: a foreigner who needs a work permit and has none (foreigners' employment law čl. 4) is outside the
permission; nothing collides. -/
theorem no_collision_no_permit :
    ¬ Collide lawMayTeach rulebookCitizenship { witness with mayWorkUnderForeignersLaw := false } :=
  fun ⟨⟨⟨_, _, _, h, _⟩, _⟩, _⟩ => Bool.noConfusion h

end BihLaw.Findings.Bih0317
