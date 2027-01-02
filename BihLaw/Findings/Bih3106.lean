import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3106 (rejected): parents' objections to a teacher's work: decided by the governing board (Zakon o osnovnoj školi čl. 73) vs found justified by the teachers' or class council, after which the director must act (rulebook on the assessment of primary school pupils čl. 6 st. 3)

Decided in MH-3031. Srednjobosanski kanton.

Zakon o osnovnoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; čl. 6 to 12 and 92 to 99 are missing in the source):
* čl. 73: the governing board 'odlučuje o prigovoru roditelja, odnosno staratelja učenika na rad nastavnika, stručnih saradnika i saradnika' and 'razmatra
  odluke i preporuke nastavničkog vijeća o preduzetim mjerama'.
* čl. 83 st. 2: the teachers' council 'analizira rad nastavnika, stručnih saradnika i saradnika te predlaže mjere za unapređivanje odgojno-obrazovnog rada';
  čl. 84: the class council does the same.
* čl. 77 st. 2: the director 'odgovoran je za svakodnevno rukovođenje školom i za vođenje pedagoških aktivnosti škole'.

Rulebook (5/10, 7/16, 7/20; Croatian edition), čl. 6:
* st. 2: if most parents at a parents' meeting hold that a teacher grades unfairly, the class teacher 'mora zatražiti da se takvi prigovori uvrste u dnevni red
  učiteljskoga/nastavničkoga odnosno razrednoga vijeća'.
* st. 3: 'Ako učiteljsko/nastavničko odnosno razredno vijeće nakon rasprave većinom glasova zaključi da su roditeljski prigovori … opravdani, ravnatelj škole obvezan
  je prema tome učitelju odnosno nastavniku poduzeti mjere i postupke u okviru svoje ovlasti, sukladno zakonskim propisima.'

**Both can be honoured.** St. 3 binds the director, and only to measures within the director's own powers and in line with the laws, so it leaves the board what
čl. 73 gives it. The council 'zaključi' after a debate; the rulebook does not say that it decides the objection, nor that its conclusion is final. That
is the analysis of teachers' work čl. 83 and 84 give the councils. The Ministry's later rulebook on governing boards (8/15) čl. 4 st. 1 g lists 'prigovori roditelja učenika
škole na rad nastavnika i stručnih saradnika' among what the board decides at first instance. BIH-1658 differs: there the rulebook has the minister
take the 'konačnu odluku' on the objection itself.

This is an inference from the words. The reading on which the council's conclusion disposes of the objection is kept as a control
(`conflict_if_conclusion_disposes`).
-/

namespace BihLaw.Findings.Bih3106

open BihLaw

/-- An objection of parents to a teacher's work in a primary school of the canton. -/
structure Objection where
  /-- most parents at a parents' meeting hold that the teacher grades unfairly or behaves improperly in assessment (čl. 6 st. 2) -/
  majorityOnAssessment : Bool
  /-- the teachers' or class council, by a majority after a debate, found it justified (čl. 6 st. 3) -/
  councilFoundJustified : Bool
  deriving DecidableEq, Repr

inductive Body where
  | governingBoard
  | council
  deriving DecidableEq, Repr

/-- How the school deals with it. -/
structure Handling where
  /-- the body whose decision disposes of the objection -/
  decidedBy : Body
  /-- the director takes measures within the director's own powers -/
  directorActs : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- the council's conclusion sets off the director's own measures and no more -/
  | directorsMeasures
  /-- the council's conclusion also disposes of the objection -/
  | conclusionDisposes
  deriving DecidableEq, Repr

/-- Čl. 73, eighth indent (quoted above). Conditions encoded: a parent's objection to a teacher's work (the type). Compliant: the board decides it. In force 1
September 2001. -/
def boardDecides : Norm Objection Handling :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o osnovnoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 73" }
    enacted := 20010901
    scope := fun _ => True
    deontic := .duty fun _ h => h.decidedBy = .governingBoard }

/-- Rulebook čl. 6 st. 3 with st. 2 (quoted above). Conditions encoded: the objection of most parents on assessment; the council found it justified. -/
def directorActs (r : Reading) : Norm Objection Handling :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
        act := "Pravilnik o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 5/10, 7/16, 7/20", article := "čl. 6 st. 3" }
    scope := fun o => o.majorityOnAssessment = true ∧ o.councilFoundJustified = true
    deontic := .duty fun _ h => h.directorActs = true ∧ (r = .conclusionDisposes → h.decidedBy = .council) }

/-- The board decides the objection and the director takes the measures of the director's own powers. -/
theorem no_collision (o : Objection) : ¬ Collide boardDecides (directorActs .directorsMeasures) o :=
  fun ⟨_, _, h⟩ => h ⟨.governingBoard, true⟩ ⟨rfl, rfl, fun e => Reading.noConfusion e⟩

theorem not_genuine : ¬ GenuineConflict boardDecides (directorActs .directorsMeasures) :=
  fun ⟨o, hg⟩ => no_collision o hg.1

/-! ## Control: the reading not taken -/

def witness : Objection := ⟨true, true⟩

/-- If the council's conclusion disposed of the objection, the claim as filed would hold. -/
theorem conflict_if_conclusion_disposes : GenuineConflict boardDecides (directorActs .conclusionDisposes) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h₁, _, h₂⟩ => Body.noConfusion (h₁.symm.trans (h₂ rfl))⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3106
