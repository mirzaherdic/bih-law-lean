import BihLaw.Defeasible

/-!
# BIH-1845: urgent travel document after a death in the family: the applicant must enclose proof of the death and of kinship (state instruction 86/14 čl. 2 st. 2), and the body must obtain recorded facts itself (state Zakon o upravnom postupku čl. 127 st. 3)

Formalized in MH-1345. Uputstvo o postupku, cijeni i nadležnosti organa za izdavanje putnih isprava u roku kraćem od propisanog (Službeni glasnik BiH
86/14, published 4. 11. 2014, in force 12. 11. 2014) and Zakon o upravnom postupku (ZUP; 29/02 … 53/16, in force 20. 10. 2002).

* Instruction čl. 2 st. 2: 'U slučajevima kad se radi o liječenju u inozemstvu, bolesti i smrti člana uže porodice nadležni organi izdaju putnu ispravu
  u roku do 72 sata …, odnosno u roku do 7 dana ako se zahtjev podnosi u diplomatsko konzularnim predstavništvima Bosne i Hercegovine u inozemstvu.
  Podnosilac zahtjeva je dužan prilikom podnošenja zahtjeva priložiti potrebne dokaze (dokaz o smrti i dokaz o srodstvu ili uputnicu …).'
* ZUP čl. 127 st. 3: 'Službena osoba koja vodi postupak obavezna je pribaviti po službenoj dužnosti podatke o činjenicama o kojima službenu evidenciju
  vodi organ nadležan za rješavanje. Na isti način postupit će službena osoba u pogledu činjenica o kojima službenu evidenciju vodi drugi organ …'

**They collide**, on the reading of 'po službenoj dužnosti' taken in BIH-1701, BIH-1729 and BIH-1740: a body that makes the applicant bring the proof has
not taken the burden on itself. Death and kinship are facts of the registers of births and deaths.

**Why not settled, unlike BIH-1729.** There the applicant's burden stood in a *law*, the Zakon o putnim ispravama (ZPI) čl. 19 st. 1, and ZUP čl. 3 gives
way 'po odredbama tog zakona' where a law prescribes a special procedure. Here it stands in a bylaw:
* ZUP čl. 2 lets questions of procedure be regulated differently only 'posebnim zakonom'; čl. 3 applies the ZUP 'u svim pitanjima koja nisu uređena
  posebnim zakonom'. The ZPI does not say who proves a death or kinship; its čl. 19 st. 1 and 3 list other documents.
* ZPI čl. 19 st. 5 lets the Ministry of Civil Affairs prescribe 'postupak, cijenu i nadležnost organa' for the shorter time limit. It authorizes the
  instruction, but does not say that it may depart from the ZUP. Read as lending the instruction the place of a special law, it would settle the
  pair (`settled_if_delegation_counts_as_law`); that reading is not taken.

The ranks differ, so *specialis* and *posterior* do not reach the pair.

**Scope.** The state ZUP binds the institutions of BiH (čl. 1 st. 1), so the case is an application decided by a diplomatic or consular mission (ZPI
čl. 15), not one decided by an entity's body. The fact must be in an official record; a death abroad may be in none (`apart_without_record`).
Without the proof the applicant may still get the document in the shorter time, but for a fee (instruction čl. 2 st. 4, čl. 4 st. 3: 250 €), so the
burden matters. Illness and treatment abroad are left out.

Modelling choices. A situation is one application on the ground of a death in the close family and one of the two facts to be proved, with no proof in
the file.
-/

namespace BihLaw.Findings.Bih1845

open BihLaw

/-- The fact to be proved. -/
inductive Fact where
  | death
  | kinship
  deriving DecidableEq, Repr

/-- An application for a travel document in the shorter time, on the ground of the death of a member of the close family. -/
structure Application where
  fact : Fact
  /-- decided by an institution of BiH, such as an embassy, and not by an entity's body -/
  decidedByStateInstitution : Bool
  /-- a body or institution in BiH keeps an official record of the fact -/
  officiallyRecorded : Bool
  deriving DecidableEq, Repr

/-- What the body does about the missing proof. -/
structure Handling where
  requiresOfApplicant : Bool
  obtainsItself : Bool
  deriving DecidableEq, Repr

def instructionAct : String :=
  "Uputstvo o postupku, cijeni i nadležnosti organa za izdavanje putnih isprava u roku kraćem od propisanog"

/-- Instruction čl. 2 st. 2 (quoted above). Condition encoded: the urgent procedure on the ground of a death in the close family (every situation).
Compliant: the body requires the proof of the applicant. -/
def applicantEncloses : Norm Application Handling :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := instructionAct, gazette := "Službeni glasnik BiH 86/14", article := "čl. 2 st. 2" }
    enacted := 20141112
    scope := fun _ => True
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 127 st. 3 with čl. 1 st. 1 (quoted above). Conditions encoded: an institution of BiH conducts the procedure; the fact is in an official
record. Compliant: the body obtains the data and does not put the proof on the party. `asLaw`: whether the instruction counts as the special
law to which čl. 3 gives way. -/
def exOfficio (asLaw : Bool) : Norm Application Handling :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article := "čl. 127 st. 3" }
    enacted := 20021020
    scope := fun a => a.decidedByStateInstitution = true ∧ a.officiallyRecorded = true
    yields := fun src => asLaw = true ∧ src.act = instructionAct
    deontic := .duty fun _ h => h.obtainsItself = true ∧ h.requiresOfApplicant = false }

/-- An application at an embassy; the father died in Zenica, and his death is in the register there. -/
def witness : Application := { fact := .death, decidedByStateInstitution := true, officiallyRecorded := true }

/-- The witness in words: a citizen living abroad applies to an embassy for an urgent passport because their father died in Zenica, and encloses no
proof of the death. The instruction makes the applicant enclose it; the procedure law makes the official obtain the data from the register. The
embassy cannot both require the proof of the applicant and take it on itself. ZUP čl. 3 gives way to laws, not to this instruction. -/
theorem conflict : GenuineConflict applicantEncloses (exOfficio false) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.2.2.symm.trans h.1)⟩,
    unsettled_of_rank_ne (by simp [applicantEncloses, exOfficio]) (fun h => h) (fun h => Bool.noConfusion h.1)⟩

/-- The reading **not** taken: ZPI čl. 19 st. 5 gives the instruction the place of a special law under ZUP čl. 3. Then it prevails. -/
theorem settled_if_delegation_counts_as_law : Settled applicantEncloses (exOfficio true) := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by simp [SameRank, applicantEncloses, exOfficio])
  | posterior => exact absurd hp.2.1 (by simp [SameRank, applicantEncloses, exOfficio])
  | superior => exact hp.2 ⟨rfl, rfl⟩
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- ZUP čl. 127 st. 3 under a reading **not** taken: the body obtains the data, whatever it asks of the applicant besides. -/
def exOfficioBeside : Norm Application Handling :=
  { exOfficio false with deontic := .duty fun _ h => h.obtainsItself = true }

theorem apart_if_both_may_be_done (a : Application) : ¬ Collide applicantEncloses exOfficioBeside a :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := true, obtainsItself := true } ⟨rfl, rfl⟩

/-- Control: a fact in no official record is for the applicant to prove. -/
theorem apart_without_record (b : Bool) (a : Application) (h : a.officiallyRecorded = false) :
    ¬ Collide applicantEncloses (exOfficio b) a :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2)

end BihLaw.Findings.Bih1845
