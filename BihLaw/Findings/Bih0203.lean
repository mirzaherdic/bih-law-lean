import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0203: effective work for increased duration, only time effectively at work plus annual and paid leave (Zakon o PIO RS čl. 33 st. 1 and 3) vs sick leave from an injury at work or an occupational disease kept in the effective duration (Pravilnik o postupku čl. 15 st. 1 tač. д)

Zakon o penzijskom i invalidskom osiguranju (RS; Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog
suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS); not an
official consolidated text, the corpus's consolidation): čl. 30, 32, 33, 34 and 35 are the 134/11 text, unchanged.
Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са увећаним трајањем (Službeni
glasnik Republike Srpske 57/13, 45/14; the minister's bylaw under Zakon čl. 34 st. 8): čl. 13 and 15 the 57/13 text,
unchanged by 45/14 (which inserted čl. 12a only). Formalized in MH-460.

The norms. The law: 'Osiguraniku iz čl. 30. i 32. ovog zakona staž osiguranja računa se sa uvećanim trajanjem samo za
vrijeme koje je radio puno radno vrijeme, tj. koje je efektivno proveo na radu.' (čl. 33 st. 1); 'Kao vrijeme
efektivno provedeno na radu smatra se i vrijeme koje je osiguranik proveo na godišnjem odmoru i plaćenom odsustvu, u
skladu sa zakonom.' (st. 3). The employer and the Fund keep the record of the insured persons whose insurance period
counts with increased duration (čl. 35 st. 1). The bylaw: that record ('Евиденција о осигураницима који раде на радним
мјестима на којима се стаж осигурања рачуна са увећаним трајањем', čl. 13 st. 1 tač. б, kept by the employer and the
Fund, st. 2) 'садржи: … д) трајање рада у ефективном трајању, без урачунавања времена проведеног на боловању (уколико
није посљедица повреде на раду или професионалне болести) и неплаћеном одсуству.' (čl. 15 st. 1), agreed between
employer and Fund each year by 31 March (st. 2).

The readings the finding rests on.
* 'Трајање рада у ефективном трајању' in the record of the insured whose period counts with increased duration is the
  time of work on the job to which the increase applies, the quantity čl. 33 st. 1 limits ('vrijeme koje je …
  efektivno proveo na radu'); the record exists so that the period can be counted with increased duration (Zakon čl.
  35 st. 1, Pravilnik čl. 1 'вођење обавезних евиденција које се односе на радна мјеста на којима се стаж осигурања
  рачуна са увећаним трајањем'). The other reading, that the record only states data and the Fund applies čl. 33 when
  it counts, removes the collision; it leaves the parenthesis of tač. д with no purpose.
* The parenthesis '(уколико није посљедица повреде на раду или професионалне болести)' excepts such sick leave from
  the time not counted: read *a contrario*, that sick leave is counted in the effective duration.
* Sick leave is not 'plaćeno odsustvo' in the sense of čl. 33 st. 3. The Zakon o radu RS (1/16 …) calls 'plaćeno
  odsustvo' the leave of its čl. 89–91 (marriage, birth, a family member's illness or death, force majeure, a
  temporary drop in work) and names temporary incapacity for work apart from 'odsustvo sa rada uz naknadu plate' (čl.
  79 st. 3, čl. 83 st. 2). That such sick leave carries a wage compensation of 100% (čl. 131 st. 1) does not make it
  paid leave. A broad reading of 'plaćeno odsustvo' that took in compensated sick leave would remove the collision.

Modelling choices.
* Situation: a period of an insured person of čl. 30 or 32 on a job with increased duration, and what he did in it
  (work, annual leave, paid leave, sick leave from an injury at work or an occupational disease, other sick leave,
  unpaid leave). The short working time of čl. 33 st. 2 (čl. 25 st. 2) counts as full time and is work here.
* Conduct: whether the period is counted as effective work on that job (for the increase, and in the record's
  'трајање рада у ефективном трајању').
* Priority: a bylaw against the law it implements; neither yields to the other. Different ranks, so neither
  specialis nor posterior settles it; *lex superior* says which applies (the law) and does not reconcile.
-/

namespace BihLaw.Findings.Bih0203

/-- What the insured person did in a period on a job with increased duration. -/
inductive Activity where
  /-- Work, full working time (čl. 33 st. 1; the short working time of st. 2 included). -/
  | work
  /-- Annual leave ('godišnji odmor', čl. 33 st. 3). -/
  | annualLeave
  /-- Paid leave ('plaćeno odsustvo', čl. 33 st. 3; Zakon o radu RS čl. 89–91). -/
  | paidLeave
  /-- Sick leave that is the consequence of an injury at work or an occupational disease. -/
  | sickLeaveWorkInjury
  /-- Other sick leave. -/
  | sickLeaveOther
  /-- Unpaid leave. -/
  | unpaidLeave
  deriving Repr, DecidableEq

/-- A period of an insured person of čl. 30 or 32 on a job with increased duration. -/
structure Period where
  activity : Activity
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

def bylawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са увећаним трајањем",
    gazette := "Službeni glasnik Republike Srpske 57/13, 45/14",
    article }

/-- Time counted as effective work under the law: work, annual leave and paid leave. -/
def lawCounts : Activity → Bool
  | .work => true
  | .annualLeave => true
  | .paidLeave => true
  | _ => false

/-- Time counted in the record's effective duration under the bylaw: all but other sick leave and unpaid leave. -/
def bylawCounts : Activity → Bool
  | .sickLeaveOther => false
  | .unpaidLeave => false
  | _ => true

/-- Zakon čl. 33 st. 1: "Osiguraniku iz čl. 30. i 32. ovog zakona staž osiguranja računa se sa uvećanim trajanjem
samo za vrijeme koje je radio puno radno vrijeme, tj. koje je efektivno proveo na radu."; st. 3: "Kao vrijeme
efektivno provedeno na radu smatra se i vrijeme koje je osiguranik proveo na godišnjem odmoru i plaćenom odsustvu, u
skladu sa zakonom."

Conditions encoded: an insured person of čl. 30 or 32 on a job with increased duration (every `Period`). Compliant:
the period is counted as effective work exactly when it is work, annual leave or paid leave. -/
def lawEffective : Norm Period Bool :=
  { source := lawSrc "čl. 33 st. 1, 3"
    enacted := 20120101
    scope := fun _ => True
    deontic := .duty fun p counted => counted = lawCounts p.activity }

/-- Pravilnik čl. 15 st. 1: "Евиденција о осигураницима који раде на радним мјестима на којима се стаж осигурања
рачуна са увећаним трајањем садржи: … д) трајање рада у ефективном трајању, без урачунавања времена проведеног на
боловању (уколико није посљедица повреде на раду или професионалне болести) и неплаћеном одсуству."

Conditions encoded: an insured person working on a job with increased duration, whose period goes into the record
(every `Period`). Compliant: the period is counted in the effective duration unless it is sick leave not caused by an
injury at work or an occupational disease, or unpaid leave. -/
def bylawRecord : Norm Period Bool :=
  { source := bylawSrc "čl. 15 st. 1 tač. д"
    enacted := 20130716
    scope := fun _ => True
    deontic := .duty fun p counted => counted = bylawCounts p.activity }

/-- The candidate's witness: a worker on a job on which 12 months count as 15 is on sick leave for three months of 2025
after an injury at work. One such period. -/
def witness : Period := { activity := .sickLeaveWorkInjury }

theorem collide : Collide bylawRecord lawEffective witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h₁, h₂⟩ => Bool.noConfusion (h₁.symm.trans h₂)⟩

/-- The witness in words: the employer and the Fund must record the three months of sick leave after the injury at
work as effective work on the job (bylaw čl. 15 st. 1 tač. д), so that with the nine months worked the record shows
twelve months, counted as 15; under the law only the nine months worked count with increased duration, since sick
leave is neither time effectively at work nor annual or paid leave (čl. 33 st. 1, 3). The record cannot both count
and not count the three months. A bylaw against its law, neither yielding: no rule settles the collision; *lex
superior* applies the law. -/
theorem conflict : GenuineConflict bylawRecord lawEffective :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law prevails where they collide (*lex superior*, which decides but does not reconcile). -/
theorem law_prevails : Prevails lawEffective bylawRecord witness := by
  have h := superior_beats_posterior (a := lawEffective) (b := bylawRecord) (s := witness) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1
  exact h.2

/-- The two agree on every other activity: the collision is confined to sick leave from an injury at work or an
occupational disease. -/
theorem agree_elsewhere (p : Period) (h : p.activity ≠ .sickLeaveWorkInjury) :
    ¬ Collide bylawRecord lawEffective p := by
  intro ⟨_, _, hclash⟩
  apply hclash (lawCounts p.activity)
  refine ⟨?_, rfl⟩
  show lawCounts p.activity = bylawCounts p.activity
  cases hp : p.activity <;> simp_all [lawCounts, bylawCounts]

end BihLaw.Findings.Bih0203
