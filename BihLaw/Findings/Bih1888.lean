import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1888: 'naknadne upise i ispravke podataka u matičnim knjigama' among the tasks of the Ministry of Internal Affairs of Srednjobosanski kanton (Zakon o organizovanju i djelokrugu kantonalnih ministarstava čl. 5) vs decided by the municipal or city register service (FBiH Zakon o matičnim knjigama čl. 42 st. 2, čl. 47 st. 2 tač. 1)

Rejected candidate, proved here (MH-1387). Counterpart of BIH-1808 (Tuzlanski kanton): the words of the item are the same, so it is decided alike, with the same model.

SBK Zakon o organizovanju … (ZOD; 15/12 with 11/19 applied in this project; the correction 17/12 is missing) čl. 5: 'Ministarstvo unutrašnjih poslova obavlja
upravne, stručne i druge poslove utvrđene zakonom koji se odnose na ostvarivanje nadležnosti Kantona u oblasti unutrašnjih poslova, i to: … promjenu ličnog
imena te naknadne upise i ispravke podataka u matičnim knjigama; nadzor nad vođenjem matičnih knjiga; …'

FBiH Zakon o matičnim knjigama (ZMK; 37/12, with 80/14 applied in this project):
* čl. 42 st. 2: the entry is made 'samo na osnovu rješenja o naknadnom upisu, koje donosi općinska i gradska služba za matične knjige za pitanja iz svoje
  nadležnosti, a za pitanja koja prema ovom zakonu spadaju u nadležnost kantonalnog ministarstva ili organa starateljstva ili Federalnog ministarstva
  upisuju se na osnovu rješenja tih organa'. čl. 44: change of sex 'samo na osnovu pravomoćnog rješenja kantonalnog ministarstva'.
* čl. 47 st. 2 tač. 1: data entered differently or copied wrongly from another register are corrected 'na osnovu rješenja koje donosi nadležna općinska,
  odnosno gradska služba za matične knjige'; tač. 2: data copied wrongly from an act of a body, on the basis of that act.
* čl. 47 st. 4: a personal name in the register of births is changed 'samo na osnovu rješenja kantonalnog ministarstva o utvrđivanju ličnog imena'
  (čl. 50a), except a copying error. St. 5 calls this too 'Ispravke podataka iz st. 1. i 4. ovog člana'.

FBiH Uputstvo o načinu vođenja matičnih knjiga (51/13, 55/13, 82/13, 6/15) tač. 5 st. 2, tač. 8, 9 and 52: quoted in `BihLaw.Findings.Bih1808`.

The reading. The item means deciding, on the entries and corrections federal law leaves to the cantonal ministry. Every word has content there (entries: čl. 42
st. 2, 44, 50a; corrections: čl. 47 st. 4 and 5). ZOD says so more clearly than the Tuzlanski law: the whole list is of tasks 'utvrđene zakonom'.
`compatible` and `compatible_instruction` prove that then nothing collides; `item_not_empty` that the item keeps cases of both kinds; `literal_genuine`
records the reading not followed (the Ministry decides every subsequent entry and correction).

Modelling choices. Situation: one request, by the kind of matter and whether the canton is Srednjobosanski. Conduct: the body that settles it. Which body has
a matter is taken from ZMK alone (`competent`).
-/

namespace BihLaw.Findings.Bih1888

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
  /-- The canton competent for the person or the register is Srednjobosanski kanton. -/
  inCanton : Bool
  deriving DecidableEq, Repr

/-- ZOD čl. 5 (quoted above).

Conditions encoded: a subsequent entry or correction in the canton, of those the register law leaves to the cantonal ministry
('poslove utvrđene zakonom'; the reading argued above). Compliant: the Ministry settles it. -/
def cantonal : Norm Request Body :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, 
        act := "Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave Srednjobosanskog kantona",
        gazette := "Službene novine Srednjobosanskog kantona 15/12, 11/19",
        article := "čl. 5" }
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

/-- For every request the body the register law names honours both laws. The rejection of BIH-1888, proved. -/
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

/-- ZOD čl. 5 on the candidate's reading: the Ministry settles every subsequent entry and correction in the canton. -/
def cantonalAll : Norm Request Body :=
  { cantonal with scope := fun r => r.inCanton = true }

/-- On that reading the laws would conflict, for instance on a date of birth copied wrongly from one register into another, and no rule would
settle it (two legal orders). The rejection rests on the reading of the item. -/
theorem literal_genuine : GenuineConflict cantonalAll registerLaw :=
  ⟨⟨.correctionData, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      fun _ ⟨h, h'⟩ => Body.noConfusion (h.symm.trans h')⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1888
