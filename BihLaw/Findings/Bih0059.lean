import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0059: attendance records: a daily record with the start and end of each worker's daily work (RS Zakon o radu čl. 67 st. 4–5) vs for remote workers and domestic staff a record with the total daily working time only (Pravilnik o vođenju evidencija o prisustvu radnika na radu čl. 6 st. 1, čl. 7)

Zakon o radu (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21, 119/21, 112/23, 39/24, 28/26, 59/26;
the corpus's hand consolidation, MH-256) and the Minister's Правилник о вођењу евиденција о присуству
радника на раду (Službeni glasnik Republike Srpske 40/16), adopted under čl. 67 st. 8 of the law.
Formalized in MH-279.

The law obliges every employer to keep 'dnevnu evidenciju o prisustvu radnika na radu' (čl. 67 st. 4) and
to state in it 'vrijeme početka i završetka dnevnog rada radnika' (st. 5); the minister regulates 'Bliže
uređenje načina vođenja evidencije' (st. 8). The rulebook requires, for workers in general, a record with
the start and the end of work in hours and minutes (čl. 3 st. 1 tač. 4 podtač. 1–2). For workers employed
under a contract for work outside the employer's premises or as domestic staff (law čl. 44, 46) it sets a
different record (čl. 6 st. 1), which 'мора да садржи најмање' the name, the date, 'укупно дневно радно
вријеме' and the times of field work, stand-by and absence (čl. 7), with no start and end of work.

Witness: a worker employed to work from home (law čl. 44 st. 2). The employer keeps a daily record with
the worker's name, the date and the total daily working time, as čl. 7 lists, and no start or end time.
The rulebook allows it: the record has every item čl. 7 requires, and čl. 7 replaces the start and end
times of čl. 3 with the total. The law forbids it: the record does not state the start and end of the
worker's daily work (čl. 67 st. 5; failing to keep the record 'u smislu člana 67. stav 4.' is an offence,
čl. 264 st. 1 tač. 10).

Modelling choices.
* The situation type is a worker with the kind of employment contract (at the employer's premises,
  outside them under čl. 44, domestic staff under čl. 46). Conduct: the daily record kept, as which items
  it states.
* Čl. 7's list is read as what makes the record of a čl. 6 worker lawful under the rulebook: a permission
  to keep a record with those items. The contrast with čl. 3, which names start and end for everyone else,
  shows the omission is meant.
* Rulebook čl. 6 st. 1 opens 'Ако посебним прописом, колективним уговором или уговором о раду није друкчије
  уређено': encoded as `yields` to regulations other than the law it implements and itself (the Zakon o
  radu is the parent law, not a 'poseban propis'; the same reading as BIH-0050 gave the Uredba's 'osim ako
  posebnim propisom'). A collective agreement or contract providing otherwise is not modelled; it could
  only widen what the rulebook allows.
* Whether čl. 67 st. 4–5 reach work outside the employer's premises is the doubt: the law makes no
  exception for it (čl. 44 st. 3 tač. 1 and 3 have the contract fix the working time and the manner of
  supervision, not the record), and the rulebook, adopted under čl. 67 st. 8, itself treats these workers'
  attendance record as one of čl. 67.
-/

namespace BihLaw.Findings.Bih0059

/-- The kind of employment contract. -/
inductive Contract where
  /-- Work at the employer's premises. -/
  | premises
  /-- Work outside the employer's premises: remote work and work from home (law čl. 44). -/
  | outside
  /-- Domestic staff (law čl. 46). -/
  | domestic
  deriving Repr, DecidableEq

/-- A worker. -/
structure Worker where
  contract : Contract
  deriving Repr

/-- The daily attendance record the employer keeps for the worker, by the items it states. -/
structure Record where
  kept : Bool
  nameAndDate : Bool
  startAndEnd : Bool
  totalDaily : Bool
  /-- Times of field work, stand-by and absence (rulebook čl. 7 tač. 4–6). -/
  otherTimes : Bool
  deriving Repr

def lawAct : String := "Zakon o radu"

def rulebookAct : String := "Правилник о вођењу евиденција о присуству радника на раду"

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := lawAct,
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21, 119/21, 112/23, 39/24, 28/26, 59/26",
    article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := rulebookAct,
    gazette := "Službeni glasnik Republike Srpske 40/16", article }

/-- Law čl. 67 st. 4: "Poslodavac je dužan da … vodi dnevnu evidenciju o prisustvu radnika na radu." St. 5:
"U evidenciji iz stava 4. ovog člana poslodavac je dužan da navede vrijeme početka i završetka dnevnog rada
radnika."

Conditions encoded: every worker (čl. 2 st. 1: all workers working in the Republic). Compliant: a daily
record is kept and states the start and end of daily work. -/
def dailyRecord : Norm Worker Record :=
  { source := lawSource "čl. 67 st. 4–5"
    scope := fun _ => True
    deontic := .duty fun _ r => r.kept = true ∧ r.startAndEnd = true }

/-- Rulebook čl. 6 st. 1: "Ако посебним прописом, колективним уговором или уговором о раду није друкчије
уређено, послодавац води податке о радном времену потребне за остваривање права из радног односа и за
раднике са којима има закључене уговоре о раду за обављање послова ван просторија послодавца или уговоре о
раду кућног помоћног особља." Čl. 7: "Евиденција о присуству радника на раду за раднике из члана 6. мора
да садржи најмање сљедеће податке: 1) име и презиме радника; 2) датум у мјесецу; 3) укупно дневно радно
вријеме; 4) вријеме теренског рада; 5) вријеме приправности; 6) вријеме одсуства радника са рада: …"

Priority: 'Ако посебним прописом … није друкчије уређено': yields to regulations other than the parent law
and itself.

Conditions encoded: a worker under a contract for work outside the premises or as domestic staff.
Allowed: a kept record with the items of čl. 7. -/
def remoteRecord : Norm Worker Record :=
  { source := rulebookSource "čl. 6 st. 1, čl. 7"
    scope := fun w => w.contract = .outside ∨ w.contract = .domestic
    yields := fun src => src.act ≠ lawAct ∧ src.act ≠ rulebookAct
    deontic := .permission fun _ r =>
      r.kept = true ∧ r.nameAndDate = true ∧ r.totalDaily = true ∧ r.otherTimes = true }

/-- Witness: a worker employed to work from home. -/
def witness : Worker := { contract := .outside }

/-- The record of čl. 7: name, date, total daily working time and the other times, no start or end. -/
def minimalRecord : Record :=
  { kept := true, nameAndDate := true, startAndEnd := false, totalDaily := true, otherTimes := true }

theorem collide : Collide remoteRecord dailyRecord witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl trivial,
    minimalRecord, ⟨rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩

/-- The rulebook's reservation does not reach its parent law, the law yields to nothing, and their ranks
differ, so no rule reconciles them: the collision is genuine. -/
theorem conflict : GenuineConflict remoteRecord dailyRecord :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h.1 rfl) (fun h => h)⟩

/-- *Lex superior* decides which norm to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (w : Worker) (ha : dailyRecord.applies w) (hb : remoteRecord.applies w) :
    Prevails dailyRecord remoteRecord w :=
  (superior_beats_posterior (a := dailyRecord) (b := remoteRecord) rfl (by decide) (fun h => h)
    (fun h => h) ha hb).2

end BihLaw.Findings.Bih0059
