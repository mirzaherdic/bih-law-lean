import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0200: a job of particularly increased risk may be established on the two conditions of RS Zakon o PIO čl. 31 st. 1, but the Pravilnik o postupku 57/13 čl. 2 also requires the decline of physiological functions of st. 2

Zakon o penzijskom i invalidskom osiguranju (RS; Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka
Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS);
not an official consolidated text, the corpus's consolidation; čl. 30, 31 and 36 the 134/11 text, unchanged) and the
Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са увећаним трајањем (Službeni
glasnik Republike Srpske 57/13, 45/14; čl. 2 and 11 as published in 57/13, 45/14 only inserted čl. 12a), adopted by the
minister of labour under Zakon čl. 34 st. 8 (its preamble). Formalized in MH-134.

The law. Insurance periods count with increased duration for time worked 'na naročito teškom, opasnom i po zdravlje
štetnom radnom mjestu, odnosno poslu, kao i na radnom mjestu, odnosno poslu na kojem osiguranik poslije navršenja
određenih godina života ne može uspješno da obavlja svoju profesionalnu djelatnost' (čl. 30 st. 1): two kinds of job,
joined by 'kao i'. Čl. 31 gives each its own conditions: st. 1 the job of particularly increased risk, 'na kojem
postoje sljedeći uslovi: a) da u vezi s obavljanjem posla postoje štetni uticaji … i pored toga što su primijenjene
sve opšte i posebne mjere zaštite … i b) da se posao obavlja u uslovima štetnih uticaja u neprekidnom toku procesa
rada'; st. 2 the job on which the insured cannot successfully work after a certain age, 'u onim zanimanjima u kojima,
zbog prirode i težine posla, fiziološke funkcije organizma opadaju u toj mjeri da onemogućavaju dalje uspješno
obavljanje te profesionalne djelatnosti'. The minister establishes such jobs by decision (čl. 34 st. 1), on the
Commission's proposal (st. 3), which rests on the Analysis and opinion of an authorised organisation (st. 4, 7).

The bylaw. 'Као радно мјесто, односно посао на којем је рад нарочито тежак, опасан и штетан по здравље, радно мјесто,
односно посао са нарочито повећаним ризиком може се утврдити радно мјесто, односно посао ако: а) … у непрекидном
току процеса рада постоје штетни утицаји на здравље и радну способност радника и поред тога што су примијењене све
опште и посебне мјере заштите … и б) … због природе и тежине посла физиолошке функције организма опадају у тој
мјери да радник послије навршених одређених година живота не може успјешно да обавља своју професионалну
дјелатност' (čl. 2). Point а) merges the two conditions of Zakon čl. 31 st. 1; point б) is the condition of st. 2.

Modelling choices.
* Situation: a job for which the procedure has run (a request, the Analysis and opinion, the Commission's proposal:
  Zakon čl. 34 st. 2–4, bylaw čl. 3–7), with three facts the Analysis and opinion finds: harmful influences persist
  despite all protective measures; the work runs in a continuous process under those influences; physiological
  functions decline with age so far that the work cannot be carried on successfully.
* Conduct: whether the minister establishes the job as one of particularly increased risk (čl. 34 st. 1).
* The law's 'može se utvrditi … na kojem postoje sljedeći uslovi' (st. 1) is a permission on both conditions of
  st. 1. The bylaw's 'може се утврдити … ако: а) … и б)' is read as the list of conditions without which the minister
  may not establish the job (*a contrario*, cited so): that is how a bylaw that governs the decision lists its
  conditions, and čl. 11 st. 1 makes review a new assessment of 'услова из члана 2.' (where Zakon čl. 36 st. 2 says
  'uslova iz člana 31.'). 'И' between а) and б) is read as joining them, as the law's 'i' between its own points a)
  and b) does, and as the bylaw's 'и' before the last point of čl. 8 (conditions an authorised organisation 'мора да
  испуњава') does. The bylaw's other 'и' that closes a list (čl. 9 'а) опасности на раду, б) штетности на раду и в)
  напори') enumerates kinds of risk, not conditions after 'ако'; the alternative reading is proved free of the
  collision below (`no_collision_if_alternatives`).
* The witness is a job of the st. 1 kind, the one the bylaw names by the law's own words ('нарочито тежак, опасан и
  штетан по здравље … са нарочито повећаним ризиком'). The mirror case (a job of the st. 2 kind, with no harmful
  influence in a continuous process) collides too if čl. 2 is the only provision on such jobs, but the bylaw does not
  name that kind, so it is left out.
* No priority clause: čl. 34 st. 8 lets the minister regulate the procedure, the kinds of risk, the documentation and
  the authorised organisations, not the conditions čl. 31 sets; neither text yields to the other.
-/

namespace BihLaw.Findings.Bih0200

/-- A job on which the procedure for establishing increased duration has run, with the facts the Analysis and
opinion finds. -/
structure Job where
  /-- A request was filed, the Analysis and opinion given and the Commission proposed the job (Zakon čl. 34 st. 2–4;
  bylaw čl. 3–7). -/
  procedureRun : Bool
  /-- Harmful influences on health and working capacity persist in connection with the work despite all general and
  special protective measures (Zakon čl. 31 st. 1 tač. a; bylaw čl. 2 tač. а, first part). -/
  harmfulDespiteMeasures : Bool
  /-- The work runs under harmful influences in a continuous work process (Zakon čl. 31 st. 1 tač. b; bylaw čl. 2
  tač. а, 'у непрекидном току процеса рада'). -/
  continuousProcess : Bool
  /-- Because of the nature and weight of the work, physiological functions decline so far that the worker cannot
  successfully carry on the occupation after a certain age (Zakon čl. 31 st. 2; bylaw čl. 2 tač. б). -/
  physiologicalDecline : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

def bylawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са увећаним трајањем",
    gazette := "Službeni glasnik Republike Srpske 57/13, 45/14", article }

/-- Zakon čl. 31 st. 1: "Kao radno mjesto, odnosno posao na kojem je rad naročito težak, opasan i štetan po zdravlje
(radno mjesto sa naročito povećanim rizikom) može se utvrditi radno mjesto, odnosno posao na kojem postoje sljedeći
uslovi: a) da u vezi s obavljanjem posla postoje štetni uticaji na zdravstveno stanje i radnu sposobnost osiguranika,
i pored toga što su primijenjene sve opšte i posebne mjere zaštite i zdravlja na radu utvrđene propisima, kao i druge
preventivne mjere koje mogu uticati na otklanjanje i smanjivanje štetnih uticaja i b) da se posao obavlja u uslovima
štetnih uticaja u neprekidnom toku procesa rada.", with čl. 34 st. 1–4 (the minister's decision on the Commission's
proposal, based on the Analysis and opinion).

Conditions encoded: the procedure has run; points a) and b), both. Allows: establishing the job. -/
def lawMayEstablish : Norm Job Bool :=
  { source := lawSource "čl. 31 st. 1"
    enacted := 20120101
    scope := fun j => j.procedureRun = true ∧ j.harmfulDespiteMeasures = true ∧ j.continuousProcess = true
    deontic := .permission fun _ establish => establish = true }

/-- Bylaw čl. 2, read *a contrario*: "Као радно мјесто, односно посао на којем је рад нарочито тежак, опасан и
штетан по здравље, радно мјесто, односно посао са нарочито повећаним ризиком може се утврдити радно мјесто, односно
посао ако: а) на радном мјесту, односно послу у непрекидном току процеса рада постоје штетни утицаји на здравље и
радну способност радника и поред тога што су примијењене све опште и посебне мјере заштите и здравља на раду
утврђене прописима, као и друге мјере које могу утицати на отклањање и смањивање штетних утицаја и б) на радном
мјесту, односно послу, због природе и тежине посла физиолошке функције организма опадају у тој мјери да радник
послије навршених одређених година живота не може успјешно да обавља своју професионалну дјелатност."

Conditions encoded: the procedure has run, and not all of а) (harmful influences despite all measures, in a
continuous work process) and б) (the decline of physiological functions) hold. Compliant: not establishing the job. -/
def bylawMayNotEstablish : Norm Job Bool :=
  { source := bylawSource "čl. 2 (a contrario)"
    enacted := 20130716
    scope := fun j => j.procedureRun = true ∧
      ¬ (j.harmfulDespiteMeasures = true ∧ j.continuousProcess = true ∧ j.physiologicalDecline = true)
    deontic := .duty fun _ establish => establish = false }

/-- Witness: a job in a foundry where, despite every general and special protective measure, the workers are
exposed to harmful fumes and heat throughout a continuous work process, but whose demands do not make physiological
functions decline with age so far that the work cannot be carried on. -/
def witness : Job :=
  { procedureRun := true, harmfulDespiteMeasures := true, continuousProcess := true, physiologicalDecline := false }

theorem collide : Collide lawMayEstablish bylawMayNotEstablish witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, fun ⟨_, _, h⟩ => Bool.noConfusion h⟩,
    true, rfl, fun h => Bool.noConfusion h⟩

/-- The witness in words: the Analysis and opinion finds that on a job harmful influences persist despite all
protective measures and that the work runs in a continuous process under them, and that physiological functions do
not decline with age so far as to stop the work. Both conditions of Zakon čl. 31 st. 1 hold, so the minister may
establish the job as one of particularly increased risk. Bylaw čl. 2 also requires point б), which fails, so under
the bylaw he may not. Establishing the job honours the law's permission and breaks the bylaw. The bylaw is the law's
implementing act; neither yields to the other, and specialis and posterior do not reach across ranks: the collision
is genuine. -/
theorem conflict : GenuineConflict lawMayEstablish bylawMayNotEstablish :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the bylaw, wherever both govern. -/
theorem law_prevails (j : Job) (ha : lawMayEstablish.applies j) (hb : bylawMayNotEstablish.applies j) :
    Prevails lawMayEstablish bylawMayNotEstablish j :=
  (superior_beats_posterior (a := lawMayEstablish) (b := bylawMayNotEstablish) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

/-- Control: on the other reading of 'и' (points а) and б) as two grounds, either sufficient), the bylaw forbids
only a job on which neither ground holds, and nothing the law's st. 1 permits collides with it. The finding rests
on reading 'и' as joining the points. -/
def bylawAlternatives : Norm Job Bool :=
  { bylawMayNotEstablish with
    scope := fun j => j.procedureRun = true ∧
      ¬ ((j.harmfulDespiteMeasures = true ∧ j.continuousProcess = true) ∨ j.physiologicalDecline = true) }

theorem no_collision_if_alternatives (j : Job) : ¬ Collide lawMayEstablish bylawAlternatives j :=
  fun ⟨⟨⟨_, h₁, h₂⟩, _⟩, ⟨⟨_, hn⟩, _⟩, _⟩ => hn (Or.inl ⟨h₁, h₂⟩)

end BihLaw.Findings.Bih0200
