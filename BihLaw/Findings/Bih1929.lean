import BihLaw.Defeasible

/-!
# BIH-1929: closing the Book of the use of the facsimile at the end of a head's term in Zapadnohercegovački kanton: after the term, by a commission (FBiH Pravilnik o kancelarijskom poslovanju čl. 60 st. 2) vs just before it ends, by the head (ŽZH Pravilnik o uredskom poslovanju čl. 73 st. 2)

Proved in MH-1400. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

Modelling choices.
* Situation: a head in the canton whose body has a facsimile and its Book, and whose term and duty end together on a day known beforehand. A duty that ends
  without notice (death, removal) is left out: the cantonal rule cannot then be met at all.
* Conduct: the closing of the Book: who closes it, and whether before or after the end of the term. It is one act. Both rulebooks use the same word ('zaključivanje',
  'zaključuje') for the same Book (its printed form has the same columns in both: federal form 13, cantonal form 15). For the registers they show what closing is:
  a signed note under the last number that ends the entries made so far (federal čl. 34 st. 3, 4, cantonal čl. 11 st. 3). The Book of a head whose term is over
  gets no entries after it, so there is one set of entries to close, and one closing.
* The commission of the cantonal čl. 73 st. 3 destroys the facsimile; it does not close the Book.
* If the Book could be closed twice, by the head before and by the commission after, both would be met (`no_collision_if_closed_twice`). Neither text provides for a
  second closing or for a confirmation of the first.
* Whether the Federation may prescribe the office work of cantonal and municipal bodies is the doubt of BIH-1455; it is not modelled. Cantonal čl. 108 ends
  the application of other office-work regulations in the canton; a cantonal minister cannot do that to a federal one, so it decides nothing here.
-/

namespace BihLaw.Findings.Bih1929

open BihLaw

inductive Closer where
  /-- 'rukovoditelj' -/
  | head
  /-- 'za to posebno osnovana komisija' -/
  | commission
  deriving DecidableEq, Repr

/-- The end of a term of the head of an administrative body in the canton that has a facsimile and its Book. -/
structure TermEnd where
  /-- the term ends ('prestanak mandata') -/
  mandateEnds : Bool
  /-- the head also stops performing the duty ('prestanak obavljanja dužnosti'), and is not appointed again -/
  dutyEnds : Bool
  deriving DecidableEq, Repr

/-- The closing of the Book. -/
structure Closing where
  closedBy : Closer
  /-- after the end of the term; otherwise immediately before it -/
  afterEnd : Bool
  deriving DecidableEq, Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 60 st. 2: "Nakon prestanka mandata rukovodioca organa iz člana 1. ovog pravilnika, obavezno se vrši zaključivanje Knjige upotrebe faksimila putem
za to posebno osnovane komisije." -/
def fbihClosing : Norm TermEnd Closing :=
  { source := fbih "čl. 60 st. 2"
    enacted := 20191228
    scope := fun t => t.mandateEnds = true
    deontic := .duty fun _ c => c.closedBy = .commission ∧ c.afterEnd = true }

/-- Cantonal čl. 73 st. 2: "Neposredno prije prestanka obavljanja dužnosti rukovoditelj zaključuje Knjigu uporabe faksimila, faksimil se uništava o čemu se
sačinjava zapisnik …" -/
def cantonClosing : Norm TermEnd Closing :=
  { source := canton "čl. 73 st. 2"
    enacted := 20210214
    scope := fun t => t.dutyEnds = true
    deontic := .duty fun _ c => c.closedBy = .head ∧ c.afterEnd = false }

/-- The rules collide whenever the term and the duty end together. -/
theorem collide_iff (t : TermEnd) : Collide fbihClosing cantonClosing t ↔ t.mandateEnds = true ∧ t.dutyEnds = true :=
  ⟨fun h => ⟨h.1.1, h.2.1.1⟩, fun h => ⟨Norm.applies_of_no_exceptions rfl h.1, Norm.applies_of_no_exceptions rfl h.2,
    fun _ hc => Bool.noConfusion (hc.1.2.symm.trans hc.2.2)⟩⟩

/-- The witness in words: a minister of the canton whose term ends on a known day and who is not appointed again. The cantonal rulebook has the minister close the
Book just before that day; the federal one has a commission close it afterwards. The Book is closed once. The rulebooks belong to two legal orders and neither
yields to the other. -/
theorem conflict : GenuineConflict fbihClosing cantonClosing :=
  ⟨⟨true, true⟩, (collide_iff _).mpr ⟨rfl, rfl⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## The reading not taken: the Book may be closed more than once -/

/-- The set of closings made. -/
abbrev Closings := Closing → Prop

def fbihAmongClosings : Norm TermEnd Closings :=
  { source := fbihClosing.source, scope := fbihClosing.scope, deontic := .duty fun _ k => k ⟨.commission, true⟩ }

def cantonAmongClosings : Norm TermEnd Closings :=
  { source := cantonClosing.source, scope := cantonClosing.scope, deontic := .duty fun _ k => k ⟨.head, false⟩ }

theorem no_collision_if_closed_twice (t : TermEnd) : ¬ Collide fbihAmongClosings cantonAmongClosings t :=
  fun h => h.2.2 (fun _ => True) ⟨trivial, trivial⟩

end BihLaw.Findings.Bih1929
