import BihLaw.Defeasible

/-!
# BIH-1701: a request for a change of personal name without the extract from the register of births: the applicant must enclose it (FBiH Zakon o ličnom imenu čl. 14 st. 2 tač. 1), and the body must obtain the proof itself (FBiH Zakon o matičnim knjigama čl. 6 st. 3)

Formalized in MH-1250. Two laws of the Federation: Zakon o ličnom imenu (ZLI; Službene novine Federacije BiH 7/12, in force
2. 2. 2012) and Zakon o matičnim knjigama (ZMK; 37/12, in force 11. 5. 2012; 80/14 did not change čl. 6).

* ZLI čl. 14 st. 2: 'Uz zahtjev za promjenu ličnog imena prilaže se: 1) Izvod iz matične knjige rođenih i Uvjerenje o
  državljanstvu za podnosioca zahtjeva; 2) izvodi iz matičnih knjiga u kojima je upisana činjenica čija je promjena predmet
  postupka; …'
* ZLI čl. 1: the law regulates the name of a citizen 'čije se lično ime upisuje u matičnu knjigu rođenih na području
  Federacije'.
* ZLI čl. 15 st. 1: 'O zahtjevu za promjenu ličnog imena rješava kantonalno ministarstvo unutrašnjih poslova …'
* ZMK čl. 6 st. 3: 'Kada organi uprave i drugi organi ili pravna lica rješavaju po zahtjevu građana ili po službenoj dužnosti
  o određenim pravima i dužnostima građana, a za rješavanje tih zahtjeva potrebne su činjenice ili podaci iz matičnih knjiga, dužni
  su dokaz o tim činjenicama i podacima pribaviti po službenoj dužnosti od organa uprave općine i grada nadležnog za matične
  knjige …'

**The enclosure is the applicant's burden.** 'Prilaže se' is passive, but the law itself says who bears it: only for the
procedures begun under the earlier law does čl. 23 st. 2 have the body obtain ex officio 'sve dokaze koji su propisani da se
prilažu uz zahtjev u skladu sa članom 14. ovog zakona, a nisu priloženi'. For every later request the applicant supplies them.
A request without them is incomplete, and the body sets the applicant a term to complete it, after which it counts as not made
(Zakon o upravnom postupku čl. 67 st. 1, 2, applied by ZLI čl. 15 st. 5).

**Ex officio excludes the demand.** 'Pribaviti po službenoj dužnosti' puts the burden of the proof on the body; a body that
makes the applicant bring the extract has not obtained it. The procedure law draws the same line: 'ne smije se od stranaka
zahtijevati da pribavljaju uvjerenja i druge javne isprave … Podaci o tim činjenicama pribavljaju se po službenoj dužnosti'
(čl. 158 st. 4). It is cited for the meaning of the words only: it gives way to a special federal law (čl. 2, 3).

**Readings not taken.** Read as satisfied by whoever supplies the extract, čl. 14 st. 2 is honoured by a body that obtains it
itself (`apart_if_anyone_may_supply`); čl. 23 st. 2 speaks against it. Read as asking only that the body obtain the proof, whatever it
asks of the applicant besides, ZMK čl. 6 st. 3 is honoured by a body that does both (`apart_if_both_may_be_done`); then the duty has no
effect for the citizen.

**Priority.** One legal order, one rank, no clause in either law about the other. ZLI čl. 14 st. 2 is the special rule (one of the
requests for which register data are needed), ZMK čl. 6 st. 3 the later one: the rules point opposite ways.

Modelling choices.
* A situation is a request of a citizen decided by a body, with no extract from the register of births in the file. That holds for both
  norms alike. The citizenship certificate and the extracts of tač. 2 raise the same question where a register in the Federation has the fact.
* Čl. 14 st. 3 ('Izuzetno') has its own list for adapting the spelling of a name in a foreign extract: an exception here. That
  list asks for the extract too, and is not modelled.
* Čl. 23 st. 2 (procedures begun under the earlier law) is the second exception; added in the cross-check (MH-1507).
-/

namespace BihLaw.Findings.Bih1701

open BihLaw

/-- What the citizen asks for. -/
inductive Matter where
  /-- a change of the personal name (ZLI čl. 14, 15) -/
  | nameChange
  /-- another right, for which facts from the register of births are needed or not -/
  | other (needsBirthData : Bool)
  deriving DecidableEq, Repr

/-- A citizen's request before a body, with no extract from the register of births in the file. -/
structure Request where
  matter : Matter
  /-- the birth is entered in a register kept by a municipality or city in the Federation -/
  federationRegister : Bool
  /-- only the spelling of a name in a foreign extract is to be adapted (ZLI čl. 14 st. 3) -/
  spellingOfForeignExtract : Bool
  /-- the procedure was begun under the earlier law on names (ZLI čl. 23) -/
  begunUnderEarlierLaw : Bool
  deriving Repr

/-- Facts from the register of births are needed to decide the request. For a change of name čl. 14 st. 2 tač. 1 says so. -/
def Request.needsBirthData (r : Request) : Prop :=
  match r.matter with
  | .nameChange => True
  | .other b => b = true

/-- What the body does about the missing proof. -/
structure Handling where
  /-- requires the applicant to supply the extract -/
  requiresOfApplicant : Bool
  /-- obtains the proof itself from the body that keeps the register -/
  obtainsItself : Bool
  deriving Repr

def zliSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o ličnom imenu",
    gazette := "Službene novine Federacije BiH 7/12", article }

def zmkSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- ZLI čl. 14 st. 2 tač. 1 (quoted above). Conditions encoded: a request for a change of name; the name is entered in a register
in the Federation (čl. 1). Exceptions: čl. 14 st. 3; čl. 23 st. 2. Compliant: the body requires the extract of the applicant. -/
def enclosure : Norm Request Handling :=
  { source := zliSrc "čl. 14 st. 2 tač. 1"
    enacted := 20120202
    scope := fun r => r.matter = .nameChange ∧ r.federationRegister = true
    exceptions :=
      [{ source := zliSrc "čl. 14 st. 3", holds := fun r => r.spellingOfForeignExtract = true },
       { source := zliSrc "čl. 23 st. 2", holds := fun r => r.begunUnderEarlierLaw = true }]
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZMK čl. 6 st. 3 (quoted above). Conditions encoded: a body decides on a citizen's request (every situation); facts from the
registers are needed for it; a municipality or city in the Federation keeps the register, since the proof is obtained from it.
Compliant: the body obtains the proof itself and does not put it on the applicant. -/
def exOfficio : Norm Request Handling :=
  { source := zmkSrc "čl. 6 st. 3"
    enacted := 20120511
    scope := fun r => r.needsBirthData ∧ r.federationRegister = true
    deontic := .duty fun _ h => h.obtainsItself = true ∧ h.requiresOfApplicant = false }

/-- The names law governs strictly fewer requests: a request for another right that needs birth data is only under the ZMK. -/
theorem more_specific : MoreSpecific enclosure exOfficio := by
  refine ⟨?_, ⟨.other true, true, false, false⟩, ⟨rfl, rfl⟩, fun h => Matter.noConfusion h.1⟩
  intro ⟨m, _, _, _⟩ ⟨hm, hf⟩
  cases hm
  exact ⟨trivial, hf⟩

/-- *Lex specialis* points to the names law and *lex posterior* to the registers law. -/
theorem unsettled : ¬ Settled enclosure exOfficio ∧ ¬ Settled exOfficio enclosure :=
  unsettled_specialis_posterior ⟨rfl, rfl, more_specific⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- An ordinary change of surname; the birth is entered in Tuzla. -/
def witness : Request :=
  { matter := .nameChange, federationRegister := true, spellingOfForeignExtract := false,
    begunUnderEarlierLaw := false }

theorem enclosure_applies : enclosure.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [enclosure, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with he | he <;> subst he <;> intro h <;> exact Bool.noConfusion h

/-- The witness in words: a person born and entered in Tuzla asks the cantonal ministry for a new surname and encloses no extract
from the register of births. The names law makes the extract an enclosure the applicant must supply; the registers law makes the
ministry, which decides on a citizen's request and needs the birth data, obtain the proof itself. The ministry cannot both put the
extract on the applicant and take it on itself. The special law is the earlier one, so no rule decides. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness,
    ⟨enclosure_applies, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
      fun _ h => Bool.noConfusion (h.2.2.symm.trans h.1)⟩,
    unsettled⟩

/-- Čl. 14 st. 2 under a reading **not** taken: met however the extract comes into the file. -/
def enclosureByAnyone : Norm Request Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfApplicant = true ∨ h.obtainsItself = true }

/-- Under that reading a ministry that obtains the extract itself honours both. -/
theorem apart_if_anyone_may_supply (r : Request) : ¬ Collide enclosureByAnyone exOfficio r :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- ZMK čl. 6 st. 3 under a reading **not** taken: the body obtains the proof, whatever it asks of the applicant besides. -/
def exOfficioBeside : Norm Request Handling :=
  { exOfficio with deontic := .duty fun _ h => h.obtainsItself = true }

/-- Under that reading a ministry that does both honours both. -/
theorem apart_if_both_may_be_done (r : Request) : ¬ Collide enclosure exOfficioBeside r :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := true, obtainsItself := true } ⟨rfl, rfl⟩

/-- Control: for a birth in no register of the Federation neither norm applies as encoded. -/
theorem apart_without_register (r : Request) (h : r.federationRegister = false) : ¬ Collide enclosure exOfficio r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2)

end BihLaw.Findings.Bih1701
