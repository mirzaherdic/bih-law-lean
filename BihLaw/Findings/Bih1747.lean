import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1747: withdrawn authorisations in the registers of designers and contractors: the registers cover them (čl. 58 st. 1, 70 st. 1), and the Ministry must delete them from the register (čl. 74 st. 8)

FBiH Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju (Službene novine Federacije BiH
25a/22, 42/22, 93/22, 33/24, 59/25; not an official consolidated text). Formalized in MH-1274.

* Čl. 58 st. (1): "Ministarstvo vodi registar projektanata i fizičkih lica kojima je izdato, produženo, izmijenjeno ili dopunjeno i oduzeto
  ovlaštenje." St. (2): "Registar pravnih lica iz stava (1) ovog člana sadrži: a) naziv i sjedište pravnog lica, b) datum izdavanja
  ovlaštenja, c) vrstu stručnih poslova izrade projektne dokumentacije". St. (3): "Registar fizičkih lica iz stava (1) ovog člana sadrži:
  a) datum donošenja rješenja o izdavanju ovlaštenja, b) vrstu stručnih poslova izrade projektne dokumentacije".
* Čl. 70 st. (1): "Ministarstvo vodi registar izvođača i fizičkih lica za poslove građenja kojima je izdato, produženo, izmijenjeno i oduzeto
  ovlaštenje." St. (2) and (3): the same contents.
* Čl. 74 st. (8): "Ministarstvo je dužno oduzeta ovlaštenja brisati iz registra ovlaštenja."

**One register.** Čl. 1 names the subject once, "registar ovlaštenja izdanih pravnim i fizičkim osobama", and the decree sets up no register of
authorisations but those of čl. 58 and 70 (čl. 75 only publishes them; its list of experts is of other persons). So the "registar ovlaštenja" of
čl. 74 st. (8) is read as those two.

**What the registers must show.** Čl. 58 st. (1) and 70 st. (1) name the persons whose authorisation was *withdrawn* as persons the register
covers, beside those to whom one was issued, extended or changed. For the persons "iz stava (1)" the register contains the date and the kind of
the authorisation. For a natural person it contains nothing else. So an entry for a person whose authorisation was withdrawn shows the
withdrawn authorisation; with it deleted, nothing prescribed is left of the entry.

**Conditions.** Each of the four events of st. (1) brings a person into the register; the norm formalized is the one for a withdrawal, which
has the same condition as čl. 74 st. (8): the authorisation of a designer, a contractor or a natural person has been withdrawn.

**Priority.** One act; 33/24 and 59/25 changed other words of these articles. The conditions are the same, and no clause orders the two
(`unsettled_within_act`).

**The readings not taken.**

* Čl. 58 and 70 ask only that the *person* stay listed, and čl. 74 st. (8) deletes only the authorisation: then both can be met
  (`apart_if_person_only`). The register has no field that would then say anything of a natural person, and none for a withdrawal.
* Čl. 74 st. (8) is the special rule for withdrawals against a general duty to register authorisations (`settled_if_general`). That
  would leave the word "oduzeto" in čl. 58 st. (1) and 70 st. (1) without any case.
-/

namespace BihLaw.Findings.Bih1747

open BihLaw

/-- Which register the authorisation belongs to. -/
inductive Register where
  /-- čl. 58 -/
  | designers
  /-- čl. 70 -/
  | contractors
  deriving Repr, DecidableEq

/-- An authorisation the Ministry has issued under the decree. -/
structure Authorisation where
  register : Register
  /-- issued to a natural person -/
  naturalPerson : Bool
  /-- withdrawn by a decision of the Ministry (čl. 74) -/
  withdrawn : Bool
  deriving Repr

/-- How the Ministry keeps the register. -/
structure Entry where
  /-- the holder is listed -/
  personListed : Bool
  /-- the authorisation is shown (its date and the kind of work) -/
  authorisationShown : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju",
    gazette := "Službene novine Federacije BiH 25a/22, 42/22, 93/22, 33/24, 59/25", article }

/-- Čl. 58 st. 1 to 3 and čl. 70 st. 1 to 3 (quoted above), for a withdrawal. Condition encoded: the authorisation has been withdrawn, in either
register. Compliant: the register lists the holder and shows the date and kind of the authorisation. -/
def register : Norm Authorisation Entry :=
  { source := src "čl. 58 st. 1, čl. 70 st. 1"
    scope := fun a => a.withdrawn = true
    deontic := .duty fun _ e => e.personListed = true ∧ e.authorisationShown = true }

/-- Čl. 74 st. 8 (quoted above). Condition encoded: the authorisation has been withdrawn. Compliant: the register no longer shows it. -/
def deletion : Norm Authorisation Entry :=
  { source := src "čl. 74 st. 8"
    scope := fun a => a.withdrawn = true
    deontic := .duty fun _ e => e.authorisationShown = false }

/-- The norms collide on every withdrawn authorisation. -/
theorem collide_of (a : Authorisation) (h : a.withdrawn = true) : Collide register deletion a :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.symm.trans h1.2)⟩

/-- An architect's authorisation to design, withdrawn because the data it was issued on were untrue (čl. 74 st. 4 tač. b). -/
def witness : Authorisation := { register := .designers, naturalPerson := true, withdrawn := true }

/-- For the witness čl. 58 has the Ministry keep the architect in the register as a person whose authorisation was withdrawn, with its date and
kind; čl. 74 st. 8 has it delete that authorisation from the register. One act, the same condition, no clause that orders them. -/
theorem conflict : GenuineConflict register deletion :=
  ⟨witness, collide_of witness rfl,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: an authorisation in force is outside the duty to delete. -/
theorem apart_if_in_force (a : Authorisation) (h : a.withdrawn = false) : ¬ Collide register deletion a :=
  fun ⟨hr, _, _⟩ => Bool.noConfusion (h.symm.trans hr.1)

/-- Čl. 58 and 70 under a reading **not** taken: only the holder stays listed. -/
def registerPersonOnly : Norm Authorisation Entry :=
  { register with deontic := .duty fun _ e => e.personListed = true }

/-- Under that reading a register that lists the holder without the authorisation honours both. -/
theorem apart_if_person_only (a : Authorisation) : ¬ Collide registerPersonOnly deletion a :=
  fun ⟨_, _, h⟩ => h { personListed := true, authorisationShown := false } ⟨rfl, rfl⟩

/-- Čl. 58 and 70 under another reading **not** taken: one general duty to register every authorisation issued. -/
def registerGeneral : Norm Authorisation Entry :=
  { register with scope := fun _ => True }

/-- Under that reading čl. 74 st. 8 is the narrower norm of the same act and prevails. -/
theorem settled_if_general : Settled deletion registerGeneral :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨⟨.designers, true, false⟩, trivial, fun h => Bool.noConfusion h⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1747
