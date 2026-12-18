import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0308: filling surplus hours before a competition: the rulebook makes the school give them first to a teacher of the school without a full norm (also on a fixed-term contract), to a redundant secondary teacher of the directors' area or to a redundant primary teacher (RS Pravilnik o 40-časovnoj radnoj sedmici u srednjoj školi čl. 21 st. 2) vs the law assigns only teachers on contracts of indefinite duration before a competition and otherwise requires a public competition (Zakon o srednjem obrazovanju i vaspitanju čl. 106 st. 1, čl. 107 st. 1, 2)

Formalized in MH-573, on witness 1 of the finding (the fixed-term teacher) and on a stated reading of law čl. 107
st. 2; the other reading is proved to remove the collision.

Правилник о 40-часовној радној седмици у средњој школи (Službeni glasnik Republike Srpske 82/21, 74/22, 70/23, 80/25;
the Ministry's copy with the amendments applied in corpus; čl. 21 not amended), made under law čl. 114 st. 4:
* čl. 20 st. 1: 'Чaсoвимa прeкo нoрмe смaтрajу сe oни чaсoви рeдoвнe нaстaвe кojи нису сaдржaни у 40-чaсoвнoj рaднoj
  седмици, пoд услoвoм дa нaстaвник бeз тих чaсoвa имa пуну 40-чaсoвну рaдну седмицу.'
* čl. 21 st. 2: 'Приje пoдjeлe чaсoвa прeкo нoрмe, шкoлa je oбaвeзнa вишaк чaсoвa распоредити наставнику који је остао
  без норме или има непуну норму часова за одређени наставни предмет у школи, наставнику средње школе са подручја
  актива директора за чијим радом је дјелимично или потпуно престала потреба у другој школи или наставнику основне
  школе за чијим радом је дјелимично или потпуно престала потреба у другој школи са подручја јединице локалне
  самоуправе на којој се средња школа налази, a aкo тaквих нaстaвникa нeмa, школа је обавезна рaсписaти jaвни кoнкурс
  зa упрaжњeнo мjeстo нaстaвникa прeкo Зaвoдa зa зaпoшљaвaњe Републике Српске и у днeвним нoвинaмa.'

Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26; the
amendments applied in corpus, not an official consolidated text; čl. 106 st. 1 and čl. 107 st. 2 of 2018, čl. 107
st. 1 as amended by 55/23):
* čl. 106 st. 1: 'Direktor raspisuje javni konkurs za upražnjeno radno mjesto nastavnika, stručnog saradnika,
  sekretara i računovođe, obavezno posredstvom Zavoda za zapošljavanje Republike Srpske.' st. 7: 'Konkurs za prijem
  radnika na određeno vrijeme može se raspisati i za manje od jedne četvrtine radnog vremena.'
* čl. 107 st. 1: 'Prije raspisivanja konkursa za popunu upražnjenog radnog mjesta za radnike iz člana 106. stav 1.
  ovog zakona, sa punim ili nepunim radnim vremenom, direktor je dužan rasporediti: 1) nastavnika koji je ostao bez
  norme ili ima nepunu normu časova za određeni nastavni predmet u školi, 2) nastavnika škole sa područja aktiva
  direktora za čijim radom je djelimično ili potpuno prestala potreba u drugoj školi.'
* čl. 107 st. 2: 'Raspoređivanje radnika iz stava 1. ovog člana vrši se za radnike koji imaju zaključen ugovor o radu
  na neodređeno vrijeme sa školom.'
* čl. 107 st. 4–5: if the post is still unfilled, the directors' area and then the primary schools of the local
  self-government unit exchange information on available teachers 'radi njihovog raspoređivanja'.
* čl. 109 st. 1–2 (exception): in a sudden absence of a teacher the director may, 'bez raspisivanja javnog konkursa',
  hire for at most 60 days, and assigns a teacher of the school with an incomplete norm.
* čl. 115 st. 1: over-norm hours may be given to the subject's teachers only 'Ako škola ne može da obezbijedi
  nastavnika'.

Modelling choices.
* Situation: a public secondary school in Republika Srpska has surplus hours of regular teaching in one subject, hours
  no teacher of the school has within his norm, which would otherwise be given out as over-norm hours (rulebook
  čl. 20–21). Such hours are a part-time vacancy of a teacher's post ('upražnjeno radno mjesto … sa nepunim radnim
  vremenom', law čl. 107 st. 1); the rulebook itself calls them so ('jaвни кoнкурс зa упрaжњeнo мjeстo нaстaвникa').
  Fields: whether a teacher of the school without a norm or with an incomplete norm in that subject is there, and
  whether he has a contract of indefinite duration with the school; whether a redundant teacher of a school of the
  directors' area is available, and whether on an indefinite contract; whether a redundant primary-school teacher of
  the local self-government unit is available; whether the hours arise from a sudden absence (law čl. 109).
* Conduct: who gets the hours: the school's teacher with an incomplete norm, the directors'-area teacher, the
  primary-school teacher, or a person hired by public competition. Giving them out as over-norm hours meets neither
  norm (the rulebook forbids it before the assignment; the law allows it only when no teacher can be secured, čl. 115),
  so leaving it out of the conduct type removes no lawful conduct.
* The rulebook: the three are alternatives ('или'); the school must give the hours to one who is there. It names no
  contract condition and no order.
* The law: čl. 106 st. 1 obliges the director to announce a public competition for a vacancy; čl. 107 st. 1 is the
  assignment that comes first. The reading of čl. 107 st. 2 (`Reading`), the finding's main doubt:
  - `.exclusive` (the reading the conflict rests on): st. 2 limits who may be assigned before a competition to workers
    on contracts of indefinite duration; čl. 107 is the only way the law lets a vacancy be filled without a competition
    outside a sudden absence (čl. 109), so where no worker of st. 1 (or of st. 4–5) on such a contract is there, the
    competition duty of čl. 106 st. 1 governs. A primary-school teacher of st. 5 is counted as an available assignee
    whatever his contract (st. 2 names the workers of st. 1).
  - `.rightOnly`: st. 2 says only who has a right to be assigned, not who may be; a fixed-term teacher may also be
    given the hours, and the competition is required only where no teacher of the three kinds is there.
    `no_collision_rightOnly` proves there is then no collision anywhere.
  A further doubt, not modelled: giving extra hours to a fixed-term teacher may be read as an annex to his contract,
  not as filling a vacancy; against it, the rulebook treats the surplus as a vacancy.
* Witness 2 of the finding (the rulebook lets the school prefer the primary-school teacher to the directors'-area
  teacher) is not a duty conflict: assigning the directors'-area teacher meets both. It is not formalized.
* Bylaw against its law: different ranks, no deferring clause (`unsettled_of_rank_ne`); *lex superior* names the law
  but does not settle.
-/

namespace BihLaw.Findings.Bih0308

/-- Surplus hours of regular teaching in one subject at a public secondary school in Republika Srpska, hours no teacher
of the school has within his norm (a part-time vacancy of a teacher's post). -/
structure Surplus where
  /-- A teacher of the school without a norm or with an incomplete norm in the subject is there. -/
  incompleteTeacher : Bool
  /-- That teacher has a contract of indefinite duration with the school. -/
  incompleteIndefinite : Bool
  /-- A redundant teacher of a secondary school of the directors' area is available. -/
  areaTeacher : Bool
  /-- That teacher has a contract of indefinite duration with his school. -/
  areaIndefinite : Bool
  /-- A redundant primary-school teacher of the local self-government unit is available. -/
  primaryTeacher : Bool
  /-- The hours arise from a teacher's sudden absence (law čl. 109). -/
  suddenAbsence : Bool
  deriving Repr

/-- Who gets the surplus hours. -/
inductive Filling where
  | incomplete
  | area
  | primary
  | competition
  deriving Repr, DecidableEq

/-- How law čl. 107 st. 2 'Raspoređivanje radnika iz stava 1. ovog člana vrši se za radnike koji imaju zaključen
ugovor o radu na neodređeno vrijeme sa školom' is read. -/
inductive Reading where
  /-- Only workers on contracts of indefinite duration may be assigned before a competition. -/
  | exclusive
  /-- They have a right to be assigned; others may be assigned too. -/
  | rightOnly
  deriving Repr, DecidableEq

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о 40-часовној радној седмици у средњој школи",
    gazette := "Službeni glasnik Republike Srpske 82/21, 74/22, 70/23, 80/25",
    article := article }

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26",
    article := article }

/-- Rulebook čl. 21 st. 2, first limb ('Приje пoдjeлe чaсoвa прeкo нoрмe, шкoлa je oбaвeзнa вишaк чaсoвa распоредити
наставнику који је остао без норме или има непуну норму … наставнику средње школе са подручја актива директора … или
наставнику основне школе …').

Conditions encoded: surplus hours (the situation type) and at least one of the three teachers there. Compliant: the
hours go to one of the teachers who is there. -/
def rulebook : Norm Surplus Filling :=
  ({ source := rulebookSource "čl. 21 st. 2"
     applies := fun s => s.incompleteTeacher = true ∨ s.areaTeacher = true ∨ s.primaryTeacher = true
     compliant := fun s c =>
       (c = .incomplete ∧ s.incompleteTeacher = true) ∨ (c = .area ∧ s.areaTeacher = true) ∨
       (c = .primary ∧ s.primaryTeacher = true) } : Duty Surplus Filling).toNorm

/-- The workers the law lets the director assign before a competition, on each reading of čl. 107 st. 2. -/
def Reading.assignable : Reading → Surplus → Prop
  | .exclusive, s => (s.incompleteTeacher = true ∧ s.incompleteIndefinite = true) ∨
      (s.areaTeacher = true ∧ s.areaIndefinite = true) ∨ s.primaryTeacher = true
  | .rightOnly, s => s.incompleteTeacher = true ∨ s.areaTeacher = true ∨ s.primaryTeacher = true

/-- Law čl. 109 st. 1–2: in a sudden absence the director may hire for at most 60 days 'bez raspisivanja javnog
konkursa'. -/
def suddenAbsenceException : Exception Surplus :=
  { source := lawSource "čl. 109 st. 1"
    holds := fun s => s.suddenAbsence = true }

/-- Law čl. 106 st. 1 ('Direktor raspisuje javni konkurs za upražnjeno radno mjesto nastavnika …'), with čl. 107
st. 1, 2, 4 and 5 ('Prije raspisivanja konkursa … direktor je dužan rasporediti …'; 'vrši se za radnike koji imaju
zaključen ugovor o radu na neodređeno vrijeme sa školom').

Conditions encoded: a part-time vacancy of a teacher's post (the situation type) and nobody the director may assign
before a competition (on the reading). Exception: a sudden absence (čl. 109). Compliant: a public competition. -/
def law (r : Reading) : Norm Surplus Filling :=
  { source := lawSource "čl. 106 st. 1"
    scope := fun s => ¬ r.assignable s
    exceptions := [suddenAbsenceException]
    deontic := .duty fun _ c => c = .competition }

/-- Witness (the finding's witness 1): a secondary school has 8 surplus chemistry hours a week for the school year
(a new class). Its chemistry teacher works 12 hours on a contract for a fixed term, that school year. No school of the
directors' area has a redundant chemistry teacher, no primary school of the municipality a redundant teacher of the
subject, and nobody is absent. -/
def witness : Surplus :=
  { incompleteTeacher := true, incompleteIndefinite := false, areaTeacher := false, areaIndefinite := false,
    primaryTeacher := false, suddenAbsence := false }

theorem law_applies : (law .exclusive).applies witness := by
  refine ⟨?_, ?_⟩
  · intro h
    simp [Reading.assignable, witness] at h
  · intro e he
    simp only [law, List.mem_cons, List.mem_nil_iff, or_false] at he
    subst he
    simp [suddenAbsenceException, witness]

/-- The witness in words: the rulebook obliges the school to give the 8 hours to its fixed-term chemistry teacher, the
only teacher of its list who is there; on the `.exclusive` reading the law does not let the director assign him
before a competition (čl. 107 st. 2), so the vacancy must go to public competition (čl. 106 st. 1). The hours go to one
or the other: no conduct honours both. Bylaw against its law, no deferring clause: genuine. -/
theorem conflict : GenuineConflict rulebook (law .exclusive) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), law_applies,
    fun c ⟨h1, h2⟩ => by
      change c = .competition at h2
      subst h2
      simp [witness] at h1⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `.rightOnly` reading there is no collision in any situation: the law then requires a competition only where
none of the rulebook's teachers is there, and there the rulebook's duty does not apply. -/
theorem no_collision_rightOnly (s : Surplus) : ¬ Collide rulebook (law .rightOnly) s := by
  intro ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩
  exact h2 h1

/-- Control: with a teacher of the school on an indefinite contract, the law also assigns him before any competition,
and giving him the hours meets both norms on either reading. -/
theorem no_collision_indefinite (r : Reading) :
    ¬ Collide rulebook (law r) { witness with incompleteIndefinite := true } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  cases r
  · exact h (Or.inl ⟨rfl, rfl⟩)
  · exact h (Or.inl rfl)

end BihLaw.Findings.Bih0308
