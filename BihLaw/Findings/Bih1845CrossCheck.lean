import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1845, cross-check (MH-1701)

Second formalization, written without reading `BihLaw.Findings.Bih1845` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1701 and the text in `corpus/` of the state Uputstvo o postupku, cijeni i
nadležnosti organa za izdavanje putnih isprava u roku kraćem od propisanog (86/14, "the instruction"), the Zakon o upravnom
postupku of BiH (29/02 … 53/16, "ZUP") and the Zakon o putnim ispravama BiH ("ZPI").

**Which bodies.** The ZUP binds "organi uprave Bosne i Hercegovine" (čl. 1 st. 1) and legal persons with public powers (st. 2).
Travel documents are issued by entity and Brčko bodies too (ZPI čl. 13); they follow their own procedure laws, so the
conflict is modelled only for a request before a body of BiH: a diplomatic or consular mission (ZPI čl. 15), which the
instruction names (seven days), or the Ministry of Civil Affairs (ZPI čl. 14).

**No law regulates the point otherwise.** ZUP čl. 2 and 3 give way only to a special law. ZPI čl. 19 st. 5 leaves "postupak,
cijenu i nadležnost" of the short procedure to the Ministry, but is silent on who brings evidence; a bylaw made under it is
not the "posebni zakon" of čl. 2.

**Who brings the evidence.** Čl. 127 st. 3 puts the task on the official, and čl. 128 st. 2 draws the consequence for the party:
"Od stranke se neće tražiti da pribavi i podnese dokaze koje brže i lakše može pribaviti organ"; čl. 289 st. 1 tač. 5 punishes
the breach of either.
-/

namespace BihLaw.Findings.Bih1845CrossCheck

open BihLaw

/-- Why the short time limit is asked for (instruction čl. 2 st. 2: "liječenju u inozemstvu, bolesti i smrti člana uže
porodice"). -/
inductive Reason where
  | treatmentAbroad
  | illnessInFamily
  | deathInFamily
  /-- no reason shown: the fee of čl. 2 st. 4 is paid -/
  | feePaid
  deriving DecidableEq, Repr

/-- A request for a travel document in less than the regular time limit. -/
structure Request where
  reason : Reason
  /-- a body of administration of BiH, or a legal person with public powers, decides (ZUP čl. 1) -/
  stateBodyDecides : Bool
  /-- the death is entered in an official record kept by the deciding body, another body or an institution (a register of
  deaths of a municipality in BiH) -/
  deathOnRecord : Bool
  /-- the kinship is shown by such a record (register of births, of marriages) -/
  kinshipOnRecord : Bool
  /-- a special law regulates the point otherwise (ZUP čl. 2, 3) -/
  specialLaw : Bool
  deriving DecidableEq, Repr

inductive Supplier where
  | party
  | body
  deriving DecidableEq, Repr

/-- Who brings each piece of evidence into the file. -/
structure Conduct where
  death : Supplier
  kinship : Supplier
  deriving DecidableEq, Repr

def instruction : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Uputstvo o postupku, cijeni i nadležnosti organa za izdavanje putnih isprava u roku kraćem od propisanog"
    gazette := "Službeni glasnik BiH 86/14"
    article := "čl. 2 st. 2" }

def zup (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o upravnom postupku"
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article }

/-- Instruction čl. 2 st. 2: "Podnosilac zahtjeva je dužan prilikom podnošenja zahtjeva priložiti potrebne dokaze (dokaz o
smrti i dokaz o srodstvu ili uputnicu za liječenje u inozemstvu)." For a death both proofs are named, joined by 'i'. What is
to be enclosed for an illness the brackets do not say, so that case is left out of the scope. -/
def applicantEncloses : Norm Request Conduct :=
  { source := instruction
    scope := fun r => r.reason = .deathInFamily
    deontic := .duty fun _ c => c.death = .party ∧ c.kinship = .party }

/-- ZUP čl. 2: "Pojedina pitanja postupka … mogu se samo izuzetno, posebnim zakonom, urediti drugačije". -/
def specialProcedure : Exception Request :=
  { source := zup "čl. 2", holds := fun r => r.specialLaw = true }

/-- ZUP čl. 127 st. 3: "Službena osoba koja vodi postupak obavezna je pribaviti po službenoj dužnosti podatke o činjenicama o
kojima službenu evidenciju vodi organ nadležan za rješavanje. Na isti način postupit će službena osoba u pogledu činjenica o
kojima službenu evidenciju vodi drugi organ, odnosno preduzeće (društvo), ustanova ili druga pravna osoba." The facts of this
matter are the death and the kinship; the duty holds for each that is on record. -/
def officialObtains : Norm Request Conduct :=
  { source := zup "čl. 127 st. 3"
    scope := fun r => r.stateBodyDecides = true ∧ (r.deathOnRecord = true ∨ r.kinshipOnRecord = true)
    exceptions := [specialProcedure]
    deontic := .duty fun r c => (r.deathOnRecord = true → c.death = .body) ∧ (r.kinshipOnRecord = true → c.kinship = .body) }

/-- One of the two facts on record is enough. -/
theorem conflict_at {r : Request} (hd : r.reason = .deathInFamily) (hb : r.stateBodyDecides = true)
    (ho : r.deathOnRecord = true ∨ r.kinshipOnRecord = true) (hs : r.specialLaw = false) :
    GenuineConflictAt applicantEncloses officialObtains r := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hd,
    ⟨⟨hb, ho⟩, by simp [officialObtains, specialProcedure, hs]⟩, fun c hc => ?_⟩,
    unsettled_of_rank_ne (by simp [applicantEncloses, officialObtains, instruction, zup]) id id⟩
  obtain ⟨⟨h1, h2⟩, h3, h4⟩ := hc
  rcases ho with h | h
  · exact Supplier.noConfusion (h1.symm.trans (h3 h))
  · exact Supplier.noConfusion (h2.symm.trans (h4 h))

/-- A citizen living abroad asks the embassy for a passport within seven days because a parent has died in BiH; the death and
the applicant's birth are entered in the registers of a municipality in BiH. -/
def witness : Request :=
  { reason := .deathInFamily, stateBodyDecides := true, deathOnRecord := true, kinshipOnRecord := true, specialLaw := false }

/-- **The conflict.** The instruction makes the applicant enclose proof of the death and the kinship; the ZUP makes the
embassy's official obtain the data on both ex officio from the registers. -/
theorem conflict : GenuineConflict applicantEncloses officialObtains :=
  ⟨witness, conflict_at rfl rfl (Or.inl rfl) rfl⟩

/-- The law is the one to apply. -/
theorem law_is_superior : PrevailsBy .superior officialObtains applicantEncloses :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-- Control: a death and a kinship on no official record (both entered only abroad) are for the applicant to prove. -/
theorem no_collision_off_record {r : Request} (h1 : r.deathOnRecord = false) (h2 : r.kinshipOnRecord = false) :
    ¬ Collide applicantEncloses officialObtains r := by
  intro hc
  rcases hc.2.1.1.2 with h | h
  · exact Bool.noConfusion (h1.symm.trans h)
  · exact Bool.noConfusion (h2.symm.trans h)

/-- Control: before an entity or Brčko body the state ZUP does not speak. -/
theorem no_collision_entity_body {r : Request} (h : r.stateBodyDecides = false) :
    ¬ Collide applicantEncloses officialObtains r :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.1)

end BihLaw.Findings.Bih1845CrossCheck
