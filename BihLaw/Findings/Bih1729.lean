import BihLaw.Defeasible

/-!
# BIH-1729 (rejected): proof of citizenship with an application for a travel document: the applicant shows it (state Zakon o putnim ispravama čl. 19 st. 1), and the body obtains recorded facts itself (state Zakon o upravnom postupku čl. 127 st. 3)

* Zakon o putnim ispravama Bosne i Hercegovine (ZPI; Službeni glasnik BiH 4/97 … 60/13) čl. 19 st. 1: 'Uz zahtjev za izdavanje putne isprave
  podnosilac zahtjeva daje na uvid ličnu kartu ili drugu javnu ispravu …, dokaz o plaćenoj cijeni putne isprave i dokaz o državljanstvu.'
  Čl. 21 st. 1 tač. 1: the application is refused if the documents of čl. 19 are not supplied.
* Zakon o upravnom postupku (ZUP; Službeni glasnik BiH 29/02 … 53/16) čl. 127 st. 3: 'Službena osoba koja vodi postupak obavezna je pribaviti po
  službenoj dužnosti podatke o činjenicama o kojima službenu evidenciju vodi organ nadležan za rješavanje. Na isti način postupit će službena
  osoba u pogledu činjenica o kojima službenu evidenciju vodi drugi organ …'
* ZUP čl. 3: 'U upravnim oblastima za koje je zakonom propisan poseban postupak, postupa se po odredbama tog zakona, s tim da se po odredbama
  ovog zakona postupa u svim pitanjima koja nisu uređena posebnim zakonom.'

Formalized in MH-1269.

**They collide**, on the reading of 'po službenoj dužnosti' taken in BIH-1701: a body that makes the applicant bring the proof has not taken the burden
on itself (`collide`). On the other reading both can be done and there is no collision at all.

**But the pair is settled for the travel documents law**, by three rules that point one way (`settled`):
* *Express*: ZUP čl. 3 gives way to a special procedure prescribed by law. ZPI has one ('Postupak izdavanja putnih isprava', čl. 16 on),
  and who proves citizenship is a question it regulates.
* *Specialis*: one kind of application against every administrative matter.
* *Posterior*: 33/08 čl. 13 replaced čl. 19 st. 1 as a whole ('stav 1. mijenja se i glasi'); published 22. 4. 2008, in force on the eighth
  day, 30. 4. 2008. The ZUP is in force from 20. 10. 2002; 93/09 and 41/13 do not change čl. 127 (12/04, 88/07 and 53/16 were not read).
  The candidate counted the travel documents law from 4/97. This is not BIH-1695, where the later act changed only the name of a ministry.

The date is not needed: read as what it says, a rule on which questions the ZUP governs, čl. 3 takes this one out of čl. 127 st. 3 whichever
provision is the younger (`not_genuine_any_date`).

**Why BIH-1701 differs.** There the ex officio duty stands in the registers law, which is later than the names law and has no clause like
ZUP čl. 3.

**What the rejection rests on.** ZUP čl. 2 forbids a special law to be contrary to 'načelima ovog zakona'. Those are the 'osnovna načela' of part one,
chapter I; čl. 127 stands in chapter XI, under 'Zajedničke odredbe' of the investigation, and ZUP čl. 128 st. 2 itself has the party offer and, where
possible, submit proof (its last sentence, that the party is not asked for proof the body obtains 'brže i lakše', is a general rule too and gives way by
čl. 3). Were čl. 127 st. 3 a protected principle, the pair would stay open (`conflict_if_principle`).

A situation is a matter before a body of BiH (ZUP čl. 1 st. 1): the state ZUP does not bind the bodies of the entities.
-/

namespace BihLaw.Findings.Bih1729

open BihLaw

/-- What is asked for. -/
inductive Matter where
  /-- a travel document for a citizen of BiH (ZPI čl. 19 st. 1; st. 6 has another list for foreigners) -/
  | travelDocument
  /-- another matter, in which a fact from an official record is needed or not -/
  | other (needsRecordedFact : Bool)
  deriving DecidableEq, Repr

/-- A fact from an official record is needed to decide. Citizenship is one: it is entered in the registers. -/
def NeedsRecordedFact : Matter → Prop
  | .travelDocument => True
  | .other b => b = true

/-- What the body does about the proof of the recorded fact. -/
structure Handling where
  requiresOfApplicant : Bool
  obtainsItself : Bool
  deriving Repr

/-- ZPI čl. 19 st. 1 with čl. 21 st. 1 tač. 1 (quoted above). Condition encoded: an application for a travel document for a citizen.
Compliant: the body requires the proof of citizenship of the applicant. `enacted`: 33/08, which wrote the paragraph. -/
def applicantShows : Norm Matter Handling :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
        article := "čl. 19 st. 1" }
    enacted := 20080430
    scope := fun m => m = .travelDocument
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 127 st. 3 (quoted above). Condition encoded: a fact from an official record is needed. Compliant: the body obtains it and does not
put it on the party. `yields`: čl. 3, for a law that prescribes a special procedure. `principle`: whether čl. 2 protects the paragraph
against special laws. -/
def exOfficio (principle : Bool) : Norm Matter Handling :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16",
        article := "čl. 127 st. 3" }
    enacted := 20021020
    scope := NeedsRecordedFact
    yields := fun src => src.act = "Zakon o putnim ispravama Bosne i Hercegovine"
    overrides := fun _ => principle = true
    deontic := .duty fun _ h => h.obtainsItself = true ∧ h.requiresOfApplicant = false }

/-- The two contents exclude each other in every application for a travel document. -/
theorem collide (p : Bool) : Collide applicantShows (exOfficio p) .travelDocument :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun _ h => Bool.noConfusion (h.2.2.symm.trans h.1)⟩

theorem more_specific (p : Bool) : MoreSpecific applicantShows (exOfficio p) := by
  refine ⟨?_, .other true, rfl, fun h => Matter.noConfusion h⟩
  intro m hm
  have hm' : m = .travelDocument := hm
  subst hm'
  exact trivial

/-- The special and later law prevails, and ZUP čl. 3 says so itself; no rule points to the ZUP. -/
theorem settled : Settled applicantShows (exOfficio false) := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨ha, hb⟩ => hb ((more_specific false).1 t ha)
  | posterior => exact absurd hp.2.2.2.2 (show ¬ 20080430 < 20021020 by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, applicantShows, exOfficio])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact Bool.noConfusion h.1

/-- **BIH-1729 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict applicantShows (exOfficio false) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- ZUP čl. 3 as an exception to čl. 127 st. 3: a question the travel documents law regulates. `date` is that of čl. 127 st. 3. -/
def exOfficioUnlessSpecial (date : Nat) : Norm Matter Handling :=
  { exOfficio false with
    enacted := date
    exceptions :=
      [{ source := { (exOfficio false).source with article := "čl. 3" }, holds := fun m => m = .travelDocument }] }

/-- Whichever provision is the younger, čl. 3 leaves the question to the travel documents law. -/
theorem not_genuine_any_date (date : Nat) :
    ¬ GenuineConflict applicantShows (exOfficioUnlessSpecial date) :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h.1.1.1⟩) h

/-- What the rejection rests on: were ZUP čl. 127 st. 3 a principle that čl. 2 protects, the rules would point both ways. -/
theorem conflict_if_principle : GenuineConflict applicantShows (exOfficio true) :=
  ⟨.travelDocument, collide true,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩),
    fun h => h.2 .specialis ⟨rfl, rfl, more_specific true⟩⟩

end BihLaw.Findings.Bih1729
