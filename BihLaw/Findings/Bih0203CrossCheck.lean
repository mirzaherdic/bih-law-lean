import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0203, cross-check (MH-463)

Second formalization, written without reading `BihLaw.Findings.Bih0203` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-463 and the text in
`corpus/rs/zakon-o-penzijskom-i-invalidskom-osiguranju/`,
`corpus/rs/pravilnik-o-postupku-utvrdjivanja-radnih-mjesta-na-kojima-se-staz-osiguranja-racuna-sa-uvecanim-trajanjem/`
and, for the meaning of "plaćeno odsustvo", `corpus/rs/zakon-o-radu/`.

**The law.** Zakon o penzijskom i invalidskom osiguranju (Službeni glasnik Republike Srpske 134/11,
82/13, 96/13, 103/15, 111/21, 15/22, 132/22, 43/23, 105/24; čl. 30, 33 and 34 st. 1 are not changed
by the amending laws):

* čl. 33 st. 1: "Osiguraniku iz čl. 30. i 32. ovog zakona staž osiguranja računa se sa uvećanim
  trajanjem samo za vrijeme koje je radio puno radno vrijeme, tj. koje je efektivno proveo na radu."
* čl. 33 st. 2: shortened hours of čl. 25 st. 2 count as full-time.
* čl. 33 st. 3: "Kao vrijeme efektivno provedeno na radu smatra se i vrijeme koje je osiguranik
  proveo na godišnjem odmoru i plaćenom odsustvu, u skladu sa zakonom."
* čl. 30 st. 1: increased duration for work on a particularly hard, dangerous or harmful job (or one
  a worker cannot do successfully past a certain age) "za koje je, pored doprinosa za staž osiguranja
  sa efektivnim trajanjem, plaćen doprinos srazmjerno stepenu uvećanja staža"; čl. 34 st. 1: the
  minister establishes those jobs by a rješenje; čl. 36 st. 5: the counting stops if no review is
  started in time; čl. 35 st. 1: the employer and the Fund keep the records of those jobs and insured
  persons.

**The bylaw.** Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са
увећаним трајањем (Službeni glasnik Republike Srpske 57/13, 45/14; čl. 10, 13 and 15 not amended):

* čl. 15 st. 1: the record of insured persons on those jobs contains "д) трајање рада у ефективном
  трајању, без урачунавања времена проведеног на боловању (уколико није посљедица повреде на раду
  или професионалне болести) и неплаћеном одсуству."
* čl. 13 st. 2: the employer and the Fund keep it; čl. 15 st. 2: the employer agrees the data with the
  Fund's representative by 31 March for the previous year.
* čl. 10: "за сваких 12 мјесеци ефективно проведених на раду на одређеном радном мјесту, односно
  послу може рачунати 13, 14, 15, 16, 17. или 18 мјесеци стажа осигурања."

**The collision.** A worker on a job the minister established as one with increased duration, full
time, with the contribution for the increase paid, spends part of a year on sick leave after an
injury at work. The law counts the increase only for the time effectively at work, with annual leave
and paid leave; sick leave is neither. The bylaw has the effective duration recorded without
deducting that sick leave. The effective time counted for the year cannot be both. A bylaw against
its law, neither yielding: genuine (`conflict`); the law is applied (`law_prevails`).

**Readings.**

* *Both fix the same figure.* The record's "трајање рада у ефективном трајању" is the effective time on
  which the increase is reckoned: čl. 10 of the bylaw counts the increase per "12 мјесеци ефективно
  проведених на раду", the record is kept by the employer and the Fund (bylaw čl. 13 st. 2, law čl. 35
  st. 1) and agreed with the Fund (čl. 15 st. 2). The Fund, which counts the staž, is bound by both.
* *"samo" in čl. 33 st. 1 is exclusive*, and st. 3 adds only annual leave and paid leave.
* *Sick leave is not "plaćeno odsustvo".* The Zakon o radu RS (1/16 …) keeps them apart: čl. 89 is
  paid leave (marriage, birth of a child, blood donation, illness or death in the family, other cases
  of the general act), and čl. 83 st. 2 lists "odsustvo sa rada uz naknadu plate i privremena
  spriječenost za rad u skladu sa propisima o zdravstvenom osiguranju" as two things. That sick leave
  after an injury at work is paid at 100% (čl. 131 st. 1) does not make it paid leave.
* *Conditions kept apart.* The law's norm has its own conditions (an established job, the contribution
  paid, the counting not stopped, full time); the bylaw's record covers every insured person on a job
  on which staž counts with increased duration. Their ranks differ, so neither condition set orders
  them.
* *The year's days* fall into the kinds both texts name (work, annual leave, paid leave, sick leave
  after an injury at work or a professional disease, other sick leave, unpaid leave); other absences
  (maternity leave, for one) are left out of the situation type, for both norms alike.
* *No yields:* čl. 34 st. 8 delegates the procedure of establishing and reviewing jobs, the kinds of
  risk, the documentation and the conditions for authorised organisations, not what counts as time
  effectively at work; neither text says which prevails.
* Both govern since the bylaw entered into force (eighth day after 8 July 2013, its čl. 16); čl. 33 has
  not changed since 134/11. Not dated in Lean.
-/

namespace BihLaw.Findings.Bih0203CrossCheck

open BihLaw

/-- One calendar year of an insured person's work on one job, in days. -/
structure WorkYear where
  /-- the job is established by the minister's rješenje as one on which staž counts with increased
  duration (law čl. 30 st. 1, čl. 34 st. 1; bylaw čl. 6) -/
  establishedJob : Bool
  /-- the contribution for the increase is paid (law čl. 30 st. 1) -/
  increaseContributionPaid : Bool
  /-- the counting with increased duration stopped for want of a review in time (law čl. 36 st. 5) -/
  countingStopped : Bool
  /-- the person works full time, or shortened hours equal to full time (law čl. 33 st. 1–2, čl. 25
  st. 2) -/
  fullTime : Bool
  /-- days at work -/
  atWork : Nat
  /-- days of annual leave ("godišnji odmor") -/
  annualLeave : Nat
  /-- days of paid leave ("plaćeno odsustvo", Zakon o radu čl. 89) -/
  paidLeave : Nat
  /-- days of sick leave caused by an injury at work or a professional disease -/
  sickWorkRelated : Nat
  /-- days of other sick leave -/
  sickOther : Nat
  /-- days of unpaid leave ("neplaćeno odsustvo") -/
  unpaidLeave : Nat
  deriving Repr, DecidableEq

/-- The days counted as effective work on the job for the year, on which the increase is reckoned. -/
structure Counted where
  effectiveDays : Nat
  deriving Repr, DecidableEq

def zpio (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са увећаним трајањем",
    gazette := "Službeni glasnik Republike Srpske 57/13, 45/14", article }

/-- Law čl. 33 st. 1 and 3 (with čl. 30 st. 1, čl. 36 st. 5). Conditions: an established job, the
contribution for the increase paid, the counting not stopped, full time. Duty: only the time
"efektivno proveo na radu" counts, and as such "i vrijeme … na godišnjem odmoru i plaćenom
odsustvu". -/
def lawCounts : Norm WorkYear Counted :=
  { source := zpio "čl. 33 st. 1; čl. 33 st. 3"
    scope := fun y => y.establishedJob = true ∧ y.increaseContributionPaid = true ∧
      y.countingStopped = false ∧ y.fullTime = true
    deontic := .duty fun y c => c.effectiveDays = y.atWork + y.annualLeave + y.paidLeave }

/-- Bylaw čl. 15 st. 1 tač. d (with čl. 10, 13). Conditions: an insured person on a job on which staž
counts with increased duration. Duty: the effective duration is recorded "без урачунавања времена
проведеног на боловању (уколико није посљедица повреде на раду или професионалне болести) и
неплаћеном одсуству": everything but other sick leave and unpaid leave. -/
def bylawRecords : Norm WorkYear Counted :=
  { source := pravilnik "čl. 15 st. 1"
    scope := fun y => y.establishedJob = true ∧ y.countingStopped = false
    deontic := .duty fun y c =>
      c.effectiveDays = y.atWork + y.annualLeave + y.paidLeave + y.sickWorkRelated }

/-- The witness: a full-time worker on an established job, contribution paid, with 220 days at work,
20 of annual leave, 3 of paid leave and 30 of sick leave after an injury at work. -/
def witness : WorkYear :=
  { establishedJob := true, increaseContributionPaid := true, countingStopped := false,
    fullTime := true, atWork := 220, annualLeave := 20, paidLeave := 3, sickWorkRelated := 30,
    sickOther := 0, unpaidLeave := 0 }

/-- A law and its bylaw, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled bylawRecords lawCounts ∧ ¬ Settled lawCounts bylawRecords :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem collide : Collide lawCounts bylawRecords witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun c ⟨h1, h2⟩ => by
      have h3 : c.effectiveDays = 243 := h1
      have h4 : c.effectiveDays = 273 := h2
      omega⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawCounts bylawRecords witness :=
  (superior_beats_posterior (a := lawCounts) (b := bylawRecords) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- A full-time worker on an established job, contribution paid, spends 30 days of the year on sick
leave after an injury at work. The law counts 243 days of effective work (work, annual and paid
leave); the bylaw's record counts 273. No figure meets both; a bylaw against its law, neither
yielding, is a genuine conflict. -/
theorem conflict : GenuineConflict lawCounts bylawRecords :=
  ⟨witness, collide, unsettled.symm⟩

/-- Wherever the law's conditions hold and there is any sick leave after an injury at work, they
collide. -/
theorem collide_of_sick {y : WorkYear}
    (hl : lawCounts.scope y) (hs : 0 < y.sickWorkRelated) : Collide lawCounts bylawRecords y :=
  ⟨Norm.applies_of_no_exceptions rfl hl,
    Norm.applies_of_no_exceptions rfl ⟨hl.1, hl.2.2.1⟩,
    fun c ⟨h1, h2⟩ => by
      have h1' : c.effectiveDays = y.atWork + y.annualLeave + y.paidLeave := h1
      have h2' : c.effectiveDays = y.atWork + y.annualLeave + y.paidLeave + y.sickWorkRelated := h2
      omega⟩

/-- Without such sick leave they agree. -/
theorem agree_of_no_sick {y : WorkYear} (hs : y.sickWorkRelated = 0) :
    ¬ Deontic.Clash lawCounts.deontic bylawRecords.deontic y :=
  fun h => h ⟨y.atWork + y.annualLeave + y.paidLeave⟩ ⟨rfl, by
    show y.atWork + y.annualLeave + y.paidLeave = y.atWork + y.annualLeave + y.paidLeave + y.sickWorkRelated
    rw [hs]; rfl⟩

end BihLaw.Findings.Bih0203CrossCheck
