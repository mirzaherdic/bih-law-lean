import BihLaw.Defeasible

/-!
# BIH-2354: person of special benefit registered in Bosnia and Herzegovina: the applicant must enclose proof of the registered stay (state rulebook 67/09 čl. 4 st. 2 tač. d) vs the body obtains data from official records ex officio (state Zakon o upravnom postupku čl. 127 st. 3)

Formalized in MH-1771 after its parallel BIH-1845. Pravilnik o postupku prijema u državljanstvo … lica koja se smatraju od naročite koristi … (67/09, a
ministry's copy, in force 26. 8. 2009); Zakon o upravnom postupku (ZUP; 29/02 … 53/16, in force 20. 10. 2002).

* Rulebook čl. 4 st. 2: 'Uz zahtjev se prilaže: … d) dokaz o prijavljenom boravku u Bosni i Hercegovini'. The request is filed with the Ministry of Civil
  Affairs by the person who 'smatra da je od naročite koristi' (st. 1); persons proposed by the Presidency enclose only tač. a, b and c (čl. 5 st. 2).
* ZUP čl. 127 st. 3: 'Službena osoba koja vodi postupak obavezna je pribaviti po službenoj dužnosti podatke o činjenicama o kojima službenu evidenciju vodi
  organ nadležan za rješavanje. Na isti način postupit će službena osoba u pogledu činjenica o kojima službenu evidenciju vodi drugi organ …'
* Aliens law (88/15, 34/21, 63/23) čl. 128 st. 1 tač. o: an official record is kept of 'prijavama boravaka, odjavama boravaka i promjeni adrese boravka'.

**They collide**, on the reading of 'po službenoj dužnosti' taken in BIH-1845: a body that makes the applicant bring the proof has not taken the burden on
itself. ZUP čl. 128 st. 2 ('Od stranke se neće tražiti da pribavi i podnese dokaze koje brže i lakše može pribaviti organ') and čl. 289 st. 1 tač. 5, which
makes asking for them a misdemeanour, bear it out. If the body may do both, nothing collides (`apart_if_both_may_be_done`).

**The ZUP governs the procedure.** The Ministry, a body of the administration of BiH (ZUP čl. 1 st. 1), conducts it and completes the file (rulebook čl. 3
st. 2); that the Council of Ministers then decides does not change who collects the proofs.

**No special law.** ZUP čl. 2 lets only a 'poseban zakon' regulate a question of procedure differently. The citizenship law does not say who proves a stay,
and its čl. 49, on bylaws about proofs, names čl. 9, 10, 12 and 14, not čl. 15. If the rulebook had the place of a special law the pair would be settled
(`settled_if_rulebook_counts_as_law`). The ranks differ, so *specialis* and *posterior* do not reach the pair.

Modelling choices. A situation is one request without the proof in the file. That the rulebook has the Ministry itself obtain the proofs on security and
expulsion (čl. 3 st. 2) shows that the list of čl. 4 is meant for the applicant.
-/

namespace BihLaw.Findings.Bih2354

open BihLaw

structure Request where
  /-- on the initiative of the Presidency (rulebook čl. 5) -/
  proposedByPresidency : Bool
  /-- the applicant's stay is in the official record of the aliens law, čl. 128 st. 1 tač. o -/
  stayRecorded : Bool
  deriving DecidableEq, Repr

/-- What the Ministry does about the missing proof. -/
structure Handling where
  requiresOfApplicant : Bool
  obtainsItself : Bool
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o postupku prijema u državljanstvo Bosne i Hercegovine lica koja se smatraju od naročite koristi za Bosnu i Hercegovinu",
    gazette := "Službeni glasnik BiH 67/09", article }

/-- Rulebook čl. 4 st. 2 tač. d with čl. 5 st. 2 (quoted above). Condition encoded: a request not proposed by the Presidency. Compliant: the proof is required
of the applicant. -/
def applicantEncloses : Norm Request Handling :=
  { source := rulebook "čl. 4 st. 2 tač. d"
    enacted := 20090826
    scope := fun _ => True
    exceptions := [{ source := rulebook "čl. 5 st. 2", holds := fun r => r.proposedByPresidency = true }]
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 127 st. 3 (quoted above). Condition encoded: the stay is in an official record. Compliant: the Ministry obtains the data and does not put the
proof on the party. `asLaw`: whether the rulebook counts as the special law of čl. 2 and 3. -/
def exOfficio (asLaw : Bool) : Norm Request Handling :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article := "čl. 127 st. 3" }
    enacted := 20021020
    scope := fun r => r.stayRecorded = true
    yields := fun src => asLaw = true ∧ src.act = (rulebook "").act
    deontic := .duty fun _ h => h.obtainsItself = true ∧ h.requiresOfApplicant = false }

/-- A foreign doctor whose stay is registered in Sarajevo applies personally and encloses no proof of it. -/
def witness : Request := ⟨false, true⟩

theorem encloses_applies : applicantEncloses.applies witness := by
  refine ⟨trivial, fun e he hh => ?_⟩
  cases he with
  | head => exact Bool.noConfusion hh
  | tail _ h => cases h

/-- `witness`: the rulebook puts the proof on the doctor; the procedure law has the Ministry obtain it from the record. It cannot do both. -/
theorem conflict : GenuineConflict applicantEncloses (exOfficio false) :=
  ⟨witness,
    ⟨encloses_applies, Norm.applies_of_no_exceptions rfl rfl, fun _ h => Bool.noConfusion (h.2.2.symm.trans h.1)⟩,
    unsettled_of_rank_ne (by simp [applicantEncloses, exOfficio, rulebook]) (fun h => h) (fun h => Bool.noConfusion h.1)⟩

/-- The reading not taken: the rulebook has the place of a special law under ZUP čl. 2 and 3. Then it prevails. -/
theorem settled_if_rulebook_counts_as_law : Settled applicantEncloses (exOfficio true) := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by simp [SameRank, applicantEncloses, exOfficio, rulebook])
  | posterior => exact absurd hp.2.1 (by simp [SameRank, applicantEncloses, exOfficio, rulebook])
  | superior => exact hp.2 ⟨rfl, rfl⟩
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- ZUP čl. 127 st. 3 under a reading not taken: the Ministry obtains the data, whatever it asks of the applicant besides. -/
def exOfficioBeside : Norm Request Handling :=
  { exOfficio false with deontic := .duty fun _ h => h.obtainsItself = true }

theorem apart_if_both_may_be_done (r : Request) : ¬ Collide applicantEncloses exOfficioBeside r :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- Control: a stay in no official record is not for the Ministry to obtain (who has none at all: BIH-2353). -/
theorem apart_without_record (b : Bool) (r : Request) (h : r.stayRecorded = false) : ¬ Collide applicantEncloses (exOfficio b) r :=
  fun ⟨_, hz, _⟩ => Bool.noConfusion (h.symm.trans hz.1)

end BihLaw.Findings.Bih2354
