import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0200, cross-check (MH-453)

Second formalization, written without reading `BihLaw.Findings.Bih0200` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-453 and the text in
`corpus/rs/zakon-o-penzijskom-i-invalidskom-osiguranju/` and
`corpus/rs/pravilnik-o-postupku-utvrdjivanja-radnih-mjesta-na-kojima-se-staz-osiguranja-racuna-sa-uvecanim-trajanjem/`.

**The law.** Zakon o penzijskom i invalidskom osiguranju (Službeni glasnik Republike Srpske 134/11,
82/13, 96/13, 103/15, 111/21, 15/22, 132/22, 43/23, 105/24; čl. 30, 31 and 34 not amended):

* čl. 30 st. 1: staž with increased duration is counted for work "na naročito teškom, opasnom i po
  zdravlje štetnom radnom mjestu, odnosno poslu, kao i na radnom mjestu, odnosno poslu na kojem
  osiguranik poslije navršenja određenih godina života ne može uspješno da obavlja svoju profesionalnu
  djelatnost" (two kinds of job, "kao i").
* čl. 31 st. 1: "Kao radno mjesto, odnosno posao na kojem je rad naročito težak, opasan i štetan po
  zdravlje (radno mjesto sa naročito povećanim rizikom) može se utvrditi radno mjesto, odnosno posao
  na kojem postoje sljedeći uslovi: a) da u vezi s obavljanjem posla postoje štetni uticaji na
  zdravstveno stanje i radnu sposobnost osiguranika, i pored toga što su primijenjene sve opšte i
  posebne mjere zaštite … i b) da se posao obavlja u uslovima štetnih uticaja u neprekidnom toku
  procesa rada."
* čl. 31 st. 2: "Kao radno mjesto, odnosno posao na kojem osiguranik poslije navršenih određenih
  godina života ne može uspješno da obavlja svoju profesionalnu djelatnost može se utvrditi radno
  mjesto, odnosno posao u onim zanimanjima u kojima, zbog prirode i težine posla, fiziološke funkcije
  organizma opadaju u toj mjeri da onemogućavaju dalje uspješno obavljanje te profesionalne
  djelatnosti."
* čl. 34 st. 1: the minister establishes such jobs by a rješenje; st. 8: the minister regulates by a
  rulebook "postupak utvrđivanja i postupak revizije …, vrste rizika kod kojih se može uvećavati
  staž, neophodnu dokumentaciju … i uslove koje moraju ispunjavati ovlašćene organizacije".
* čl. 36 st. 2: review is "ponovna ocjena postojanja uslova iz člana 31. ovog zakona".

**The bylaw.** Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са
увећаним трајањем (Službeni glasnik Republike Srpske 57/13, 45/14; adopted under čl. 34 st. 8):

* čl. 2: "Као радно мјесто, односно посао на којем је рад нарочито тежак, опасан и штетан по
  здравље, радно мјесто, односно посао са нарочито повећаним ризиком може се утврдити радно мјесто,
  односно посао ако: а) на радном мјесту, односно послу у непрекидном току процеса рада постоје
  штетни утицаји на здравље и радну способност радника и поред тога што су примијењене све опште и
  посебне мјере заштите … и б) на радном мјесту, односно послу, због природе и тежине посла
  физиолошке функције организма опадају у тој мјери да радник послије навршених одређених година
  живота не може успјешно да обавља своју професионалну дјелатност."
* čl. 11 st. 1: review is "поновна оцјена постојања услова из члана 2. овог правилника".
* čl. 1, 6, 7: the procedure ends in the minister's rješenje on the Commission's proposal.

**The collision.** A job on which, by the nature and strain of the work, the body's physiological
functions decline so that a worker past a certain age cannot go on doing it (law čl. 31 st. 2), with
no harmful exposure in a continuous work process (not st. 1). The law allows the minister to
establish it as a job on which staž counts with increased duration. The bylaw allows establishing a
job only where both its point а) (the law's st. 1 a and b) **and** point б) (the law's st. 2) hold:
read *a contrario*, it forbids establishing this one. A bylaw against its law, neither yielding:
genuine (`conflict`); the law is applied (`law_prevails`).

**Readings.**

* *The law gives two grounds, each sufficient.* st. 1 and st. 2 each say "može se utvrditi" for its
  own kind of job, and čl. 30 st. 1 lists the two kinds with "kao i". st. 1's points a) and b) go
  together ("i").
* *The bylaw requires both.* Its points а) and б) are joined by "и", and б) is the law's st. 2 in
  almost the same words, so čl. 2 makes st. 2's ground an extra condition of st. 1's job rather than a
  job of its own; the bylaw has no other provision on which jobs may be established, and čl. 11 st. 1
  reviews jobs against "услова из члана 2." alone. Its prohibition is read *a contrario* from "може се
  утврдити … ако" (cited "(a contrario)"). *The other reading:* čl. 2 defines only st. 1's kind of job
  and leaves st. 2's to the law directly; it does not fit point б), which would then have no role but
  to narrow st. 1, nor čl. 11 st. 1.
* *Point а) of the bylaw is the law's st. 1 a) and b) together:* harmful influences despite all
  measures, in a continuous work process.
* *The conduct is establishing the job* (the minister's rješenje, čl. 34 st. 1; bylaw čl. 6). The
  procedural steps (analysis, Commission, contributions) are the same under both and not modelled.
* *No yields:* čl. 34 st. 8 delegates the procedure, the kinds of risk, the documentation and the
  authorised organisations, not the conditions of čl. 31; neither text says which prevails.
* Both govern from the bylaw's entry into force (eighth day after 8 July 2013, its čl. 16); čl. 31 has
  not changed since 134/11. Not dated in Lean.
-/

namespace BihLaw.Findings.Bih0200CrossCheck

open BihLaw

/-- A job (radno mjesto, odnosno posao) for which a request to establish increased duration is made. -/
structure Job where
  /-- harmful influences on the health and working capacity of the insured although all general and
  special protective measures are applied (law čl. 31 st. 1 a) -/
  harmfulDespiteMeasures : Bool
  /-- the work is done under harmful influences in a continuous work process (čl. 31 st. 1 b) -/
  continuousProcess : Bool
  /-- by the nature and strain of the work, physiological functions decline so that after a certain
  age the work cannot be done successfully (čl. 31 st. 2; bylaw čl. 2 б) -/
  physiologicalDecline : Bool
  deriving Repr, DecidableEq

/-- What the minister does: whether the job is established as one on which staž counts with increased
duration. -/
structure Ruling where
  establishes : Bool
  deriving Repr, DecidableEq

def zpio (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са увећаним трајањем",
    gazette := "Službeni glasnik Republike Srpske 57/13, 45/14", article }

/-- Law čl. 31 st. 1 and st. 2 (with čl. 30 st. 1, čl. 34 st. 1). Conditions: st. 1 a) and b), or
st. 2. Permission: the job "može se utvrditi" as one on which staž counts with increased duration. -/
def lawTwoGrounds : Norm Job Ruling :=
  { source := zpio "čl. 31 st. 1; čl. 31 st. 2"
    scope := fun j => (j.harmfulDespiteMeasures = true ∧ j.continuousProcess = true) ∨
      j.physiologicalDecline = true
    deontic := .permission fun _ r => r.establishes = true }

/-- Bylaw čl. 2 (a contrario), with čl. 11 st. 1. Conditions: any job a request concerns. Duty: a job
is established only if point а) (harmful influences despite all measures, in a continuous work
process) "и" point б) (physiological decline) both hold. -/
def bylawBothGrounds : Norm Job Ruling :=
  { source := pravilnik "čl. 2 (a contrario); čl. 11 st. 1"
    scope := fun _ => True
    deontic := .duty fun j r => r.establishes = true →
      (j.harmfulDespiteMeasures = true ∧ j.continuousProcess = true) ∧
        j.physiologicalDecline = true }

/-- The witness: a job with physiological decline and no harmful exposure in a continuous process. -/
def witness : Job := ⟨false, false, true⟩

/-- A law and its bylaw, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled lawTwoGrounds bylawBothGrounds ∧ ¬ Settled bylawBothGrounds lawTwoGrounds :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem collide : Collide lawTwoGrounds bylawBothGrounds witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), Norm.applies_of_no_exceptions rfl trivial,
    ⟨⟨true⟩, rfl, fun h => by have := (h rfl).1.1; cases this⟩⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawTwoGrounds bylawBothGrounds witness :=
  (superior_beats_posterior (a := lawTwoGrounds) (b := bylawBothGrounds) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- A job on which physiological functions decline with age, with no harmful exposure in a
continuous process: law čl. 31 st. 2 allows establishing it; bylaw čl. 2 allows it only with both
grounds, so establishing it is unlawful under the bylaw. -/
theorem conflict : GenuineConflict lawTwoGrounds bylawBothGrounds :=
  ⟨witness, collide, unsettled⟩

/-- Exactly where they collide: jobs that meet one of the law's grounds but not both. -/
theorem collide_iff (j : Job) :
    Collide lawTwoGrounds bylawBothGrounds j ↔
      ((j.harmfulDespiteMeasures = true ∧ j.continuousProcess = true) ∨ j.physiologicalDecline = true) ∧
        ¬ ((j.harmfulDespiteMeasures = true ∧ j.continuousProcess = true) ∧
          j.physiologicalDecline = true) := by
  constructor
  · intro ⟨⟨hl, _⟩, _, c, hc, hn⟩
    exact ⟨hl, fun hb => hn fun _ => hb⟩
  · intro ⟨hl, hb⟩
    exact ⟨Norm.applies_of_no_exceptions rfl hl, Norm.applies_of_no_exceptions rfl trivial,
      ⟨true⟩, rfl, fun h => hb (h rfl)⟩

/-- The other direction also collides: a job with harmful exposure in a continuous process and no
physiological decline (law st. 1 alone). -/
theorem collide_st1_only : Collide lawTwoGrounds bylawBothGrounds ⟨true, true, false⟩ :=
  (collide_iff _).2 ⟨Or.inl ⟨rfl, rfl⟩, fun h => by cases h.2⟩

/-- The conflict on the job of st. 1 alone (harmful exposure in a continuous process, no physiological
decline), the kind of job the bylaw's čl. 2 names in the law's own words. Added after the comparison
with the first module (MH-453), from `collide_st1_only` and `unsettled` of this module as written blind:
the first module proves the conflict on this witness only. -/
theorem conflict_st1_only : GenuineConflict lawTwoGrounds bylawBothGrounds :=
  ⟨⟨true, true, false⟩, collide_st1_only, unsettled⟩

/-- Control: a job meeting both grounds may be established under both. -/
theorem no_collision_both (j : Job) (h1 : j.harmfulDespiteMeasures = true)
    (h2 : j.continuousProcess = true) (h3 : j.physiologicalDecline = true) :
    ¬ Collide lawTwoGrounds bylawBothGrounds j :=
  fun hc => ((collide_iff j).1 hc).2 ⟨⟨h1, h2⟩, h3⟩

end BihLaw.Findings.Bih0200CrossCheck
