import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3988: who decides the tuition at the University of Bihać: its Senate with the Government's prior consent (Zakon o Univerzitetu u Bihaću čl. 39 st. 5) vs the Government on the Minister's proposal (Zakon o visokom obrazovanju na području Unsko-sanskog kantona čl. 126 st. 2, 3, čl. 17 tač. i)

Formalized in MH-3215.

Zakon o Univerzitetu u Bihaću (Službeni glasnik Unsko-sanskog kantona 24/17 – prečišćeni tekst, 25/17, 19/25), čl. 39 st. 5: 'Senat utvrduje upisne
kvote i donosi odluku o visini školarine, koju plaćaju studenti na Univerzitetu, uz prethodnu saglasnost Vlade Kantona.'

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24):
* čl. 126 st. 1: 'Školarina na javnoj visokoškolskoj ustanovi je iznos novčanih sredstava kojima student učestvuje u sufinansiranju ukupnih troškova
  njegovog studija na javnoj visokoškolskoj ustanovi.'
* čl. 126 st. 2: 'Ministar predlaže Vladi visinu školarine za sve studijske programe na javnim visokoškolskim ustanovama, na prijedlog
  visokoškolskih ustanova i u skladu sa utvrđenom upisnom politikom za tu godinu.'
* čl. 126 st. 3: 'Vlada donosi odluku o visini školarine za sve studijske programe na javnoj visokoškolskoj ustanovi za svaku akademsku godinu, …';
  čl. 17 tač. i) repeats it among the Government's powers. St. 6: a private institution decides its own.
* čl. 144 st. 3: 'Zakon o Univerzitetu u Bihaću (…) će se uskladiti sa ovim Zakonom u roku od šest mjeseci od dana stupanja na snagu ovog Zakona.'

**Dates.** 26/24 was published on 18 September 2024 and is in force since the eighth day (čl. 145): 26 September 2024. The University law is in force since 24
October 2009 (16/09). The base text is the consolidation 24/17; which of the laws up to 11/16 (in force 16 August 2016) last wrote čl. 39 st. 5 was not
read, so `conflict_any_date` proves the result for every date before 26/24. 25/17 and 19/25 did not touch čl. 39.

**Priority.** The University law speaks of one public institution, the other law of all of them: the earlier law is the special one and the later the
general one, so *specialis* and *posterior* point opposite ways. Čl. 144 st. 3 orders the University law to be changed; it does not say which law applies
until then, and sets no `yields` (as BIH-1485 and BIH-1487 read the like clause). 19/25, adopted 'u vezi sa članom 144. stav (3)', left čl. 39 st. 5 as it was.

Modelling choices.
* Situation: tuition for an academic year is to be set. Conduct: whose decision sets it (`Author`). Both laws use the same words for the same act ('donosi
  odluku o visini školarine'), and a decision is one act of one organ, as in the certified BIH-0292. The proposals of čl. 126 st. 2 and the
  Government's consent are steps before the decision, no condition of either rule. If each organ could adopt a decision of its own, both laws
  could be honoured: `no_collision_if_two_decisions`.
* 'Školarina' in the University law is read as in čl. 126 st. 1, the share in the cost of a study programme. If it took in fees for courses outside the
  study programmes, neither rule would be narrower and the later law would prevail: `settled_if_other_fees_included`.
* If čl. 144 st. 3 ended the earlier rule once the six months passed, nothing would collide: `no_collision_if_alignment_ends_rule`.
-/

namespace BihLaw.Findings.Bih3988

inductive Institution where
  | universityOfBihac
  | otherPublic
  | privateOne
  deriving Repr, DecidableEq

/-- A fee that students of an institution in the canton pay, to be set for an academic year. -/
structure Fee where
  institution : Institution
  /-- It is for a study programme (čl. 126 st. 1, 3), not for a course outside them. -/
  studyProgramme : Bool
  /-- The six months of čl. 144 st. 3 have passed (26 March 2025). -/
  afterAlignmentPeriod : Bool
  deriving Repr

/-- The organ whose decision sets the fee. -/
inductive Author where
  | senate
  | government
  deriving Repr, DecidableEq

def universitySource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o Univerzitetu u Bihaću",
    gazette := "Službeni glasnik Unsko-sanskog kantona 24/17 – prečišćeni tekst, 25/17, 19/25",
    article := "čl. 39 st. 5" }

def higherEducationSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24",
    article := article }

/-- University law čl. 39 st. 5, written by an act in force since `date`.

Conditions encoded: the University of Bihać; tuition (for a study programme). Compliant: the Senate decides (with the Government's prior consent). -/
def senateSince (date : Nat) : Norm Fee Author :=
  { source := universitySource
    enacted := date
    scope := fun f => f.institution = .universityOfBihac ∧ f.studyProgramme = true
    deontic := .duty fun _ a => a = .senate }

/-- The University law as first adopted (16/09). -/
def senateDecides : Norm Fee Author := senateSince 20091024

/-- Higher education law čl. 126 st. 3 with čl. 17 tač. i).

Conditions encoded: a public institution (st. 6: a private one decides itself); tuition for a study programme. Compliant: the Government decides. -/
def governmentDecides : Norm Fee Author :=
  { source := higherEducationSource "čl. 126 st. 3"
    enacted := 20240926
    scope := fun f => f.institution ≠ .privateOne ∧ f.studyProgramme = true
    deontic := .duty fun _ a => a = .government }

/-- Witness: tuition for the study programmes of the University of Bihać in the academic year 2026/27. -/
def witness : Fee := { institution := .universityOfBihac, studyProgramme := true, afterAlignmentPeriod := true }

/-- The same fee at another public institution: under the higher education law only. -/
def elsewhere : Fee := { witness with institution := .otherPublic }

theorem senate_more_specific (d : Nat) : MoreSpecific (senateSince d) governmentDecides :=
  ⟨fun _ ⟨h, hp⟩ => ⟨by simp [h], hp⟩, elsewhere, ⟨by decide, rfl⟩, fun h => Institution.noConfusion h.1⟩

/-- Whichever act before 26/24 wrote čl. 39 st. 5, the collision is genuine. -/
theorem conflict_any_date {d : Nat} (h0 : 0 < d) (h1 : d < 20240926) : GenuineConflict (senateSince d) governmentDecides :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩,
      fun _ ⟨hs, hg⟩ => Author.noConfusion (hs.symm.trans hg)⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, senate_more_specific d⟩ ⟨rfl, rfl, by simp [governmentDecides, higherEducationSource, senateSince, universitySource], h0, h1⟩⟩

/-- Tuition at the University of Bihać for 2026/27: one law has the Senate decide, the other the Government, and one decision has one author. The
University law is special and earlier, the higher education law general and later; no clause orders them: genuine. -/
theorem conflict : GenuineConflict senateDecides governmentDecides :=
  conflict_any_date (by decide) (by decide)

/-- Čl. 39 st. 5 read as covering every fee students of the University pay, also for courses outside the study programmes (the reading not taken). -/
def senateAllFees : Norm Fee Author :=
  { senateDecides with scope := fun f => f.institution = .universityOfBihac }

/-- Control: on that reading the conditions cross and the later law prevails. -/
theorem settled_if_other_fees_included : Settled governmentDecides senateAllFees := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, ?_, by decide, by decide⟩, ?_⟩
  · simp [governmentDecides, higherEducationSource, senateAllFees, senateDecides, senateSince, universitySource]
  · intro β h
    cases β with
    | specialis => exact Bool.noConfusion (h.2.2.1 { witness with studyProgramme := false } rfl).2
    | posterior => exact absurd h.2.2.2.2 (by decide)
    | superior =>
      rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
      · exact absurd h (by decide)
      · exact Jurisdiction.noConfusion h
      · exact h
    | express => exact h.elim id (fun h => h.1)

/-- Čl. 144 st. 3 read as ending the University law's contrary rules when the six months have passed (the reading not taken). -/
def senateUntilAligned : Norm Fee Author :=
  { senateDecides with
    exceptions := [{ source := higherEducationSource "čl. 144 st. 3", holds := fun f => f.afterAlignmentPeriod = true }] }

/-- Control: on that reading nothing collides after 26 March 2025. -/
theorem no_collision_if_alignment_ends_rule {f : Fee} (h : f.afterAlignmentPeriod = true) :
    ¬ Collide senateUntilAligned governmentDecides f :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.mpr rfl, h⟩

/-- Which organs adopt a decision, were two decisions on one tuition possible. -/
structure Decisions where
  bySenate : Bool
  byGovernment : Bool

/-- Control: if each organ may adopt its own decision, both can act and both laws are honoured. -/
theorem no_collision_if_two_decisions (f : Fee) :
    ¬ Collide
      ({ senateDecides with deontic := .duty fun _ d => d.bySenate = true } : Norm Fee Decisions)
      { governmentDecides with deontic := .duty fun _ d => d.byGovernment = true } f :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- Control: at another public institution only the higher education law speaks. -/
theorem no_collision_elsewhere : ¬ Collide senateDecides governmentDecides elsewhere :=
  fun ⟨⟨h, _⟩, _⟩ => Institution.noConfusion h.1

end BihLaw.Findings.Bih3988
