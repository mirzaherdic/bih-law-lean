import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1718, cross-check (MH-1540)

Second formalization, written without reading `BihLaw.Findings.Bih1718` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts of the cantonal law
(`corpus/canton-zenicko-dobojski/zakon-o-naucnoistrazivackoj-djelatnosti/`), the state instruction on the minimum conditions for
research activity (Službeni glasnik BiH 17/15) and the state framework law on research (43/09).

**Cantonal law.** With the application for the check of the conditions for starting work the founder of a research institute
as an institution submits (čl. 23 st. 1) "d) dokaz da ima najmanje deset zaposlenika iz reda naučnoistraživačkog
osoblja od kojih najmanje 30% zaposlenika sa stepenom doktora nauka i izborom u zvanje iz odgovarajuće naučne
oblasti i najmanje 30% zaposlenika sa stepenom magistra i izborom u zvanje …" and "e) dokaz da su izvršeni izbori u naučna
i istraživačka zvanja". St. 6: "Na osnovu rješenja o ispunjenosti uslova za početak rada, koje donosi ministar,
novoosnovani naučnoistraživački institut kao ustanova upisuje se u Registar". čl. 43 st. 3 leaves procedures begun
under the earlier law to that law, st. 9 postpones the check for institutes founded before this one.

**State instruction.** čl. 2 st. 1: the competent ministries "u entitetima i kantonima … provode postupak upisa u
odgovarajuće registre naučnoistraživačkih organizacija". St. 2: "Uz zahtjev za upis u registar dostavlja se sljedeće: …
d) dokaze o osiguranom potrebnom broju naučnih radnika u skladu sa članom 5." čl. 5 st. 1: these proofs contain "a)
ugovore o radu naučnih radnika sa naučnom organizacijom ili iskaze namjere o zasnivanju radnog odnosa sa naučnom
organizacijom; b) biografije i bibliografije naučnih radnika". It binds the canton: čl. 12 st. 2 of the framework law
("Entiteti, kantoni … dužni su, sukladno naputcima …, donijeti svoje pravilnike") and čl. 6 of the instruction (the
cantonal ministries adopt or align "propise o uvjetima za obavljanje naučne djelatnosti, u skladu sa ovim uputstvom").

**The collision.** A new institute whose ten researchers have signed statements of intent and are not employed yet: the
instruction lets the ministry take the number as proved, the cantonal law forbids the entry.

**Readings.**

* The conduct is what the ministry does with the file: enter the institute in the register or not.
* The instruction fixes no number ("potrebnom broju") and does not say that the canton may ask for nothing else. So the
  permission is read as narrowly as the text allows: the canton's number, shares of degrees and every other document
  stay required, and only the way of proving the number differs ("ugovore … ili iskaze namjere").
* "ili" gives the choice to the applicant: the instruction lists what the proofs contain, not options of which the
  authority may strike one out. Were it only a menu for the cantonal rules, there would be no collision.
* The cantonal law has one application, for the check of the conditions; the entry follows from its decision. It is the
  procedure of entry of čl. 2 of the instruction, which asks for the same proofs.
* Tač. d names no document. Any proof that the person is employed is accepted here (a contract or another proof). A statement
  of intent to enter employment ("o zasnivanju radnog odnosa") is no such proof: it says that the employment does not
  exist yet, while tač. d asks that the institute has ("ima") ten employees.
* An institute that is an organisational unit of a university is left out: the entry rule names only the institution.

**Priority.** Two legal orders. No clause of either act gives way: čl. 21 of the framework law leaves to the cantons
"pitanja koja nisu propisana ovim Zakonom", and the instruments under čl. 12 are prescribed by it. A bylaw of the state
against a law of the canton: no reconciling rule applies, and which one prevails is not claimed here.
-/

namespace BihLaw.Findings.Bih1718CrossCheck

open BihLaw

inductive Degree where
  | other
  | master
  | doctor
  deriving Repr, DecidableEq

/-- A member of the research staff named in the file, and what the file holds on the person. -/
structure Researcher where
  degree : Degree
  /-- elected to a title in the field concerned (izbor u zvanje iz odgovarajuće naučne oblasti) -/
  elected : Bool
  /-- the employment contract with the institute is in the file -/
  contract : Bool
  /-- another proof that the person is employed at the institute is in the file -/
  otherProof : Bool
  /-- a signed statement of intent to enter employment with the institute is in the file -/
  intent : Bool
  /-- the biography and bibliography are in the file -/
  biography : Bool
  deriving Repr, DecidableEq

/-- A research organisation on its way to the register. -/
structure Institute where
  /-- it asks to be entered in a register of research organisations in Bosnia and Herzegovina -/
  seeksEntry : Bool
  /-- the register is that of Zeničko-dobojski kanton -/
  inCanton : Bool
  /-- an institution (ustanova), not an organisational unit of a university -/
  asInstitution : Bool
  /-- newly founded (novoosnovani) -/
  newlyFounded : Bool
  /-- the founding procedure was begun before the cantonal law entered into force (čl. 43 st. 3) -/
  begunBefore : Bool
  /-- the institute was founded before the cantonal law entered into force (čl. 43 st. 9) -/
  foundedBefore : Bool
  deriving Repr, DecidableEq

/-- What the ministry does, and the file it does it on. -/
structure Decision where
  entered : Bool
  staff : List Researcher
  /-- tač. a, b, c: the consent to the elaborat, the founder's decision, the adopted statute -/
  foundingDocs : Bool
  /-- tač. e: the elections to scientific and research titles have been carried out -/
  elections : Bool
  /-- tač. f: premises, equipment and funds according to the elaborat -/
  premises : Bool
  /-- tač. g: the costs of the expert commission are paid -/
  costsPaid : Bool
  /-- čl. 2 st. 2 tač. a, b, c of the instruction: founding act, elaborat (čl. 3), premises and equipment (čl. 4) -/
  instructionDocs : Bool
  deriving Repr, DecidableEq

/-- Shown to be employed, by the contract or by any other proof of an existing employment: tač. d names no document. -/
def employed (r : Researcher) : Bool := r.contract || r.otherProof

/-- Secured as čl. 5 st. 1 of the instruction asks: contract or statement of intent, with biography and bibliography. -/
def secured (r : Researcher) : Bool := (r.contract || r.intent) && r.biography

/-- The cantonal conditions, with the persons counted who satisfy `counts`: at least ten, at least 30 % of them doctors
and at least 30 % masters, both elected to a title in the field, and every other document of st. 1. -/
def meets (counts : Researcher → Bool) (f : Decision) : Prop :=
  10 ≤ f.staff.countP counts ∧
  3 * f.staff.countP counts ≤ 10 * f.staff.countP (fun r => counts r && r.elected && r.degree == .doctor) ∧
  3 * f.staff.countP counts ≤ 10 * f.staff.countP (fun r => counts r && r.elected && r.degree == .master) ∧
  f.foundingDocs = true ∧ f.elections = true ∧ f.premises = true ∧ f.costsPaid = true

/-- Entry on the instruction's documents, the number proved as čl. 5 allows, all else as the canton asks. -/
def stateAllows (f : Decision) : Prop :=
  f.entered = true ∧ f.instructionDocs = true ∧ meets secured f

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o naučnoistraživačkoj djelatnosti",
    gazette := "Službene novine Zeničko-dobojskog kantona 11/17, 16/22", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Uputstvo o metodološkim okvirima i principima za izradu pravilnika o minimalnim uvjetima za obavljanje naučnoistraživačke djelatnosti i bavljenje naučnoistraživačkim radom",
    gazette := "Službeni glasnik BiH 17/15", article }

/-- čl. 5 st. 1 tač. a with čl. 2 st. 2 tač. d: in the procedure of entry in a register of an entity, a canton or Brčko
(čl. 2 st. 1) the number of researchers may be proved by contracts or by statements of intent. Condition: a research
organisation asks for the entry. In force on 3 March 2015 (čl. 7). -/
def stateEntry : Norm Institute Decision :=
  { source := stateSrc "čl. 5 st. 1 tač. a, čl. 2 st. 2 tač. d",
    enacted := 20150303,
    scope := fun s => s.seeksEntry = true,
    deontic := .permission fun _ f => stateAllows f }

/-- čl. 23 st. 1 tač. d, st. 6: the ministry enters the institute only on proof that it has ten employed researchers, with the
shares of degrees and the other documents of st. 1. Conditions: entry in this canton's register; a newly founded
institute; as an institution. Exceptions: a procedure begun under the earlier law (čl. 43 st. 3) and an institute founded before this one (st. 9).
(11/17 of 29 September 2017, in force on the eighth day after publication (čl. 45); 16/22 changed only čl. 14.) -/
def cantonEntry : Norm Institute Decision :=
  { source := cantonSrc "čl. 23 st. 1 tač. d, st. 6",
    enacted := 20171007,
    scope := fun s => s.seeksEntry = true ∧ s.inCanton = true ∧ s.asInstitution = true ∧ s.newlyFounded = true,
    exceptions := [{ source := cantonSrc "čl. 43 st. 3", holds := fun s => s.begunBefore = true },
      { source := cantonSrc "čl. 43 st. 9", holds := fun s => s.foundedBefore = true }],
    deontic := .duty fun _ f => f.entered = true → meets employed f }

/-- A new institute, founded as an institution under the law in force, asks for entry in the canton's register. -/
def witness : Institute :=
  { seeksEntry := true, inCanton := true, asInstitution := true, newlyFounded := true, begunBefore := false, foundedBefore := false }

/-- A researcher elected to a title who has signed a statement of intent and is not employed yet. -/
def willJoin (degree : Degree) : Researcher :=
  { degree, elected := true, contract := false, otherProof := false, intent := true, biography := true }

/-- Entry on a complete file whose five doctors and five masters have signed statements of intent. -/
def intentFile : Decision :=
  { entered := true, staff := List.replicate 5 (willJoin .doctor) ++ List.replicate 5 (willJoin .master),
    foundingDocs := true, elections := true, premises := true, costsPaid := true, instructionDocs := true }

theorem allowed : stateAllows intentFile := by
  unfold stateAllows meets
  decide

theorem forbidden : ¬ (intentFile.entered = true → meets employed intentFile) := by
  intro h
  exact absurd (h rfl).1 (by decide)

theorem unsettled : ¬ Settled stateEntry cantonEntry ∧ ¬ Settled cantonEntry stateEntry :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The new institute of `witness`, its file complete but for the employment: five doctors and five masters, all elected,
have signed statements of intent. Under čl. 5 of the instruction the number is proved and the ministry may enter the
institute; under the cantonal law it may not, because the institute has no employee. -/
theorem conflict : GenuineConflict stateEntry cantonEntry := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ?_⟩, unsettled⟩
  · show ∀ e ∈ cantonEntry.exceptions, ¬ e.holds witness
    intro e he
    rcases List.mem_cons.1 he with h | h
    · subst h
      intro h
      cases h
    · cases List.mem_singleton.1 h
      intro h
      cases h
  · exact ⟨intentFile, allowed, forbidden⟩

/-- Control: the same file with contracts instead of the statements of intent honours both norms. -/
def employedFile : Decision :=
  { intentFile with staff := intentFile.staff.map fun r => { r with contract := true, otherProof := true, intent := false } }

theorem employed_file_honours_both : stateAllows employedFile ∧ meets employed employedFile := by
  unfold stateAllows meets
  decide

/-! ## Added after the comparison with the first module

The first module states the collision between two rules on the **file** and not on the entry, because no article of the
instruction says that an institute filing these documents must or may be entered. `conflict` above reads that permission
into the instruction, for a file complete in all else. The definitions above, unchanged, prove the collision without it. -/

/-- The instruction on the file alone: the number may be proved as čl. 5 st. 1 allows. Nothing is said of the entry. -/
def stateFile : Norm Institute Decision :=
  { stateEntry with deontic := .permission fun _ f => f.instructionDocs = true ∧ meets secured f }

/-- The cantonal rule on the file alone: it must hold the proofs of st. 1. -/
def cantonFile : Norm Institute Decision :=
  { cantonEntry with deontic := .duty fun _ f => meets employed f }

/-- The two rules on the file collide in the same situation and on the same file, whatever follows for the entry. -/
theorem conflict_on_file : GenuineConflict stateFile cantonFile := by
  have hb : cantonFile.applies witness := by
    refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
    show ∀ e ∈ cantonEntry.exceptions, ¬ e.holds witness
    intro e he
    rcases List.mem_cons.1 he with h | h
    · subst h
      intro h
      cases h
    · cases List.mem_singleton.1 h
      intro h
      cases h
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, hb, intentFile, allowed.2, fun h => forbidden fun _ => h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1718CrossCheck
