import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1808: 'naknadni upisi i ispravke podataka u matičnim knjigama' among the tasks of the Ministry of Internal Affairs of Tuzlanski kanton (TK Zakon o unutarnjim poslovima čl. 8 tač. s, čl. 16 tač. f) vs decided by the municipal or city register service (FBiH Zakon o matičnim knjigama čl. 42 st. 2, čl. 47 st. 2 tač. 1; Uputstvo o načinu vođenja matičnih knjiga tač. 5 st. 2)

Rejected candidate, proved here (MH-1319).

TK Zakon o unutarnjim poslovima (ZUP; 4/10, Croatian edition, with its amendments to 14/18 applied in this project):
* čl. 8: 'Unutarnji poslovi iz nadležnosti Kantona su: … s) promjena osobnog imena, naknadni upisi i ispravke podataka u matičnim knjigama; …'
* čl. 16: 'U okviru poslova iz članka 8. ovog zakona, Ministarstvo, preko svojih organizacionih jedinica, obavlja sljedeće poslove: … f)' the same words.
* čl. 2 st. 2: 'Rad Ministarstva zasniva se na Ustavu … te zakonima i drugim propisima Bosne i Hercegovine …, Federacije … i Kantona.'

FBiH Zakon o matičnim knjigama (ZMK; 37/12, with 80/14 applied in this project):
* čl. 42 st. 2: the entry 'obavlja se samo na osnovu rješenja o naknadnom upisu, koje donosi općinska i gradska služba za matične knjige za
  pitanja iz svoje nadležnosti, a za pitanja koja prema ovom zakonu spadaju u nadležnost kantonalnog ministarstva ili organa starateljstva
  ili Federalnog ministarstva upisuju se na osnovu rješenja tih organa'. čl. 44: change of sex 'samo na osnovu pravomoćnog rješenja kantonalnog ministarstva'.
* čl. 47 st. 2: 1) data entered differently or copied wrongly from another register: 'na osnovu rješenja koje donosi nadležna općinska,
  odnosno gradska služba za matične knjige'; 2) data copied wrongly from an act of a body: on the basis of that act, 'bez donošenja posebnog rješenja'.
* čl. 47 st. 4: a personal name entered in the register of births is changed 'samo na osnovu rješenja kantonalnog ministarstva o utvrđivanju
  ličnog imena koje se donosi prema članu 50.a. ovog zakona', except a name copied wrongly, on which the municipal service decides.
  St. 5: 'Ispravke podataka iz st. 1. i 4. ovog člana obavljaju se na osnovu pismenog zahtjeva stranke.'

FBiH Uputstvo o načinu vođenja matičnih knjiga (51/13, 55/13, 82/13, 6/15):
* tač. 5 st. 2: the service does 'sve poslove koji se odnose na ispravku i naknadni upis podataka i činjenica za sve matične knjige …, osim
  naknadnog upisa za pitanja iz tačke 8. … kantonalnog ministarstva … i pitanja iz tačke 9. … organa starateljstva'.
* tač. 52 st. 1: 'Kada se zahtjev stranke odnosi na ispravku imena i prezimena koje je upisano u matičnu knjigu rođenih, ta ispravka smatra se
  promjenom i rješava se u postupku utvrđivanja identiteta prema odredbama tačke 54.', that is by the cantonal ministry (tač. 54 st. 3; tač. 8, on čl. 50a).

First question of the issue: does the item mean deciding? Yes, read so here: it stands beside the change of name, which the Ministry
decides, and the keeping of the second copy, into which entries and corrections are copied (ZMK čl. 59), has its own items (čl. 8 tač. r, čl. 16 tač. g).

Second question: does it mean all subsequent entries and corrections, or those the federal law leaves to the Ministry? The latter.
* Every word of the item has content there. Subsequent entries: čl. 42 st. 2 itself names those on the cantonal ministry's decision (names,
  sex, identity). Corrections: ZMK čl. 47 st. 5 calls the matter of st. 4 'ispravke podataka' too, and tač. 52 sends the correction of a name in the register
  of births to the cantonal ministry. The finding's doubt that nothing is left of 'ispravke' is thus answered by the federal texts.
* The item does not say 'all' or name the municipal service; it lists what the Ministry does 'iz nadležnosti Kantona', and the Ministry works on
  the basis of federal law (čl. 2 st. 2). BIH-0400 read the twin item on citizenship the same way.
* BIH-1260 went the other way because there the narrow reading left the words without content. Here it does not.
`compatible` and `compatible_instruction` prove that then nothing collides; `item_not_empty` that the item keeps cases of both kinds;
`literal_genuine` records the reading not followed (the Ministry decides every subsequent entry and correction).

Not known: the law before 37/12 (Službeni list RBiH 20/92, 13/94) is not in the corpus. If it had the interior ministries decide all these
matters, the item of 2010 may have been meant more widely; its words fit the law in force today all the same.

Modelling choices.
* Situation: one request, by the kind of matter and whether the canton is Tuzlanski. Conduct: the body that settles it (decides, or for
  čl. 47 st. 2 tač. 2 corrects without a new decision).
* The kinds follow ZMK čl. 42 and 47. Which body has a matter is taken from ZMK alone (`competent`).
-/

namespace BihLaw.Findings.Bih1808

open BihLaw

/-- The bodies ZMK čl. 42 st. 2 names. -/
inductive Body where
  /-- 'općinska i gradska služba za matične knjige' -/
  | registerService
  /-- 'kantonalno ministarstvo' (of internal affairs) -/
  | cantonalMinistry
  /-- 'organ starateljstva' -/
  | guardianship
  /-- 'Federalno ministarstvo' (of internal affairs) -/
  | federalMinistry
  deriving DecidableEq, Repr

/-- What the request is about, after the basic entry is closed. -/
inductive Matter where
  /-- A subsequent entry on a question of the service's own competence (čl. 42 st. 2, čl. 49), e.g. a birth reported late. -/
  | entryService
  /-- A subsequent entry on a question of the cantonal ministry (čl. 42 st. 2, čl. 44, 50a), e.g. a change of name or sex. -/
  | entryMinistry
  /-- A subsequent entry on a question of the guardianship body (čl. 42 st. 2; Uputstvo tač. 9). -/
  | entryGuardianship
  /-- A subsequent entry on a question of the Federal Ministry (čl. 42 st. 2). -/
  | entryFederal
  /-- A correction of data entered differently or copied wrongly from another register (čl. 47 st. 1 tač. 1 and 3; also a name copied wrongly, st. 4). -/
  | correctionData
  /-- A correction of data copied wrongly from an act of a body (čl. 47 st. 1 tač. 2). -/
  | correctionFromAct
  /-- A correction of the personal name in the register of births, not a copying error (čl. 47 st. 4 and 5, čl. 50a; Uputstvo tač. 52). -/
  | correctionName
  deriving DecidableEq, Repr

/-- The body to which ZMK gives the matter (čl. 42 st. 2, 44, 47 st. 2 and 4, 50a). -/
def competent : Matter → Body
  | .entryService => .registerService
  | .entryMinistry => .cantonalMinistry
  | .entryGuardianship => .guardianship
  | .entryFederal => .federalMinistry
  | .correctionData => .registerService
  | .correctionFromAct => .registerService
  | .correctionName => .cantonalMinistry

/-- A request for a subsequent entry or a correction. -/
structure Request where
  matter : Matter
  /-- The canton competent for the person or the register is Tuzlanski kanton. -/
  inCanton : Bool
  deriving DecidableEq, Repr

/-- ZUP čl. 8 tač. s with čl. 16 tač. f (quoted above).

Conditions encoded: a subsequent entry or correction in the canton, of those the register law leaves to the cantonal ministry (the reading
argued above). Compliant: the Ministry settles it. -/
def cantonal : Norm Request Body :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o unutarnjim poslovima Tuzlanskog kantona",
        gazette := "Službene novine Tuzlanskog kantona 4/10, 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18, 14/18",
        article := "čl. 8 tač. s, čl. 16 tač. f" }
    enacted := 20100420
    scope := fun r => r.inCanton = true ∧ competent r.matter = .cantonalMinistry
    deontic := .duty fun _ b => b = .cantonalMinistry }

/-- ZMK čl. 42 st. 2 and čl. 47 st. 2 and 4 (quoted above).

Conditions encoded: any subsequent entry or correction in the Federation. Compliant: the body the law names for the matter settles it. -/
def registerLaw : Norm Request Body :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
        gazette := "Službene novine Federacije BiH 37/12, 80/14",
        article := "čl. 42 st. 2, čl. 47 st. 2 i 4" }
    enacted := 20120511
    scope := fun _ => True
    deontic := .duty fun r b => b = competent r.matter }

/-- Uputstvo tač. 5 st. 2 (quoted above).

Conditions encoded: every correction and subsequent entry but the entries left to the cantonal ministry (tač. 8) and the guardianship body
(tač. 9), those on the Federal Ministry's decision (ZMK čl. 42 st. 2), and the correction of a name in the register of births, which tač. 52
treats as a change of name. Compliant: the register service settles it. -/
def instruction : Norm Request Body :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o načinu vođenja matičnih knjiga",
        gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15",
        article := "tač. 5 st. 2, tač. 8, 9, 52" }
    enacted := 20130704
    scope := fun r => r.matter ≠ .entryMinistry ∧ r.matter ≠ .entryGuardianship ∧ r.matter ≠ .entryFederal ∧ r.matter ≠ .correctionName
    deontic := .duty fun _ b => b = .registerService }

/-- For every request the body the register law names honours both laws. The rejection of BIH-1808, proved. -/
theorem compatible (r : Request) : ¬ Collide cantonal registerLaw r :=
  fun ⟨hc, _, h⟩ => h (competent r.matter) ⟨hc.1.2, rfl⟩

theorem no_genuine : ¬ GenuineConflict cantonal registerLaw :=
  fun ⟨r, h, _⟩ => compatible r h

/-- Nor does the item collide with the federal instruction: no request falls under both. -/
theorem compatible_instruction (r : Request) : ¬ Collide cantonal instruction r := by
  rintro ⟨⟨⟨_, hm⟩, _⟩, ⟨⟨h1, h2, h3, h4⟩, _⟩, _⟩
  cases hr : r.matter <;> simp_all [competent]

/-- The item is not empty on this reading: it covers a subsequent entry and a correction. -/
theorem item_not_empty :
    cantonal.applies ⟨.entryMinistry, true⟩ ∧ cantonal.applies ⟨.correctionName, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩⟩

/-- ZUP on the candidate's reading: the Ministry settles every subsequent entry and correction in the canton. -/
def cantonalAll : Norm Request Body :=
  { cantonal with scope := fun r => r.inCanton = true }

/-- On that reading the laws would conflict, for instance on a date of birth copied wrongly from one register into another, and no rule would
settle it (two legal orders). The rejection rests on the reading of the item. -/
theorem literal_genuine : GenuineConflict cantonalAll registerLaw :=
  ⟨⟨.correctionData, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      fun _ ⟨h, h'⟩ => Body.noConfusion (h.symm.trans h')⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1808
