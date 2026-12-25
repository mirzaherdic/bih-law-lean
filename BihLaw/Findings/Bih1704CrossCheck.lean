import BihLaw.Defeasible

/-!
# BIH-1704, cross-check (MH-1522)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A vessel in international traffic that force majeure made land outside the sea or river border crossing: the master must
report the landing 'najbližoj jedinici Granične policije ili lokalnoj policiji' (state Zakon o graničnoj kontroli čl. 24
st. 3). The penal provisions that cite this very paragraph fine the master (čl. 80 st. 2 tač. p) and the legal person
whose master it is (čl. 81 st. 1 tač. l) who 'nije prijavio najbližoj jedinici Granične policije'.

**Readings**

* 'Ili' in čl. 24 st. 3 leaves the choice to the master: a report to the local police discharges the duty. Nothing in the
  act makes the local police a fallback for when no Border Police unit can be reached.
* The penal points say 'plovila' without a kind; they cite čl. 24 st. 3, which speaks of 'plovila iz stava (1)', and are
  read with it. All norms so have the same conditions.
* 'Viša sila' is not defined in the act and is an open term, the same one in each norm.
* Čl. 9 st. 5 (a person who crossed the border by force majeure reports to the nearest Border Police unit) is about
  crossing the border, not about landing a vessel, and is left out.
-/

namespace BihLaw.Findings.Bih1704CrossCheck

/-- The vessel. Čl. 24 st. 1: 'teretnog ili putničkog broda, kao i … jahte ili brodice namijenjene za razonodu ili
sport'. -/
inductive Vessel where
  | cargoShip
  | passengerShip
  | leisureYachtOrBoat
  | other
  deriving DecidableEq

/-- Whose vessel it is: čl. 81 fines the legal person 'čiji kapetan ili vođa plovila' did not report. -/
inductive Operator where
  | naturalPerson
  | legalPerson
  deriving DecidableEq

/-- A landing in BiH. -/
structure Landing where
  vessel : Vessel
  /-- 'u međunarodnom saobraćaju' -/
  internationalTraffic : Bool
  /-- 'izvan određenog pomorskog ili riječnog graničnog prijelaza' -/
  outsideCrossing : Bool
  operator : Operator

/-- What the master does after landing: to whom the landing is reported 'bez odgađanja'. -/
structure Reports where
  borderPolice : Bool
  localPolice : Bool

def src (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o graničnoj kontroli"
  gazette := "Službeni glasnik BiH 7/25"
  article := article

/-- 7/25 is of 14. 2. 2025, in force 'osmog dana od dana objavljivanja' (čl. 85). -/
def inForce : Nat := 20250222

/-- 'zbog više sile' (čl. 24 st. 3), 'u slučaju više sile' (čl. 80 st. 2 tač. p, čl. 81 st. 1 tač. l). -/
def forceMajeure : OpenTerm Landing where
  term := "zbog više sile"
  source := src "čl. 24 st. 3"
  decidedBy := "the Border Police, and the court in misdemeanour proceedings"
  why := "the act does not define 'viša sila'; whether an event was one and made the vessel land is a judgement on the facts"

/-- The conditions of čl. 24 st. 3: 'Kapetan ili vođa plovila iz stava (1) ovog člana u međunarodnom saobraćaju, koje je
zbog više sile pristalo izvan određenog pomorskog ili riječnog graničnog prijelaza'. -/
def Governed (l : Landing) : Prop :=
  l.vessel ≠ .other ∧ l.internationalTraffic = true ∧ l.outsideCrossing = true ∧ forceMajeure.Holds l

/-- Čl. 24 st. 3: 'dužan je bez odgađanja prijaviti pristajanje najbližoj jedinici Granične policije ili lokalnoj
policiji': either report is lawful. `who` restricts all norms alike to the vessels of one group. -/
def reportToEither (who : Landing → Prop) : Norm Landing Reports where
  source := src "čl. 24 st. 3"
  enacted := inForce
  scope l := Governed l ∧ who l
  deontic := .permission fun _ r => r.borderPolice = true ∨ r.localPolice = true

/-- The fine: lawful is only a landing that was reported to the nearest Border Police unit. -/
def fineUnlessBorderPolice (article : String) (who : Landing → Prop) : Norm Landing Reports where
  source := src article
  enacted := inForce
  scope l := Governed l ∧ who l
  deontic := .duty fun _ r => r.borderPolice = true

/-- Čl. 80 st. 2 tač. p: 200 to 1,500 KM for a natural person who 'kao kapetan ili vođa plovila u međunarodnom
saobraćaju, u slučaju više sile, pristane plovilom izvan pomorskog ili riječnog graničnog prijelaza, a da se nakon
pristajanja bez odgađanja nije prijavio najbližoj jedinici Granične policije (član 24. stav (3))'. -/
def fineMaster : Norm Landing Reports := fineUnlessBorderPolice "čl. 80 st. 2 tač. p" fun _ => True

/-- Čl. 81 st. 1 tač. l: 1,000 to 15,000 KM for the legal person 'čiji kapetan ili vođa plovila …' did the same. -/
def fineLegalPerson : Norm Landing Reports :=
  fineUnlessBorderPolice "čl. 81 st. 1 tač. l" fun l => l.operator = .legalPerson

/-- On every landing the paragraph governs, a report to the local police alone is lawful under it and fined. The norms are
of one act with the same conditions, so nothing settles them. -/
theorem collision (article : String) (who : Landing → Prop) (l : Landing) (h : Governed l) (hw : who l) :
    GenuineConflictAt (reportToEither who) (fineUnlessBorderPolice article who) l :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨h, hw⟩, Norm.applies_of_no_exceptions rfl ⟨h, hw⟩,
    ⟨false, true⟩, Or.inr rfl, Bool.noConfusion⟩,
   unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

/-- A company's passenger ship in international traffic, blown ashore outside the crossing. -/
def ashore : Landing :=
  { vessel := .passengerShip, internationalTraffic := true, outsideCrossing := true, operator := .legalPerson }

/-- Witness: the passenger ship `ashore`, whose master at once reports the landing to the local police and not to the
Border Police. Čl. 24 st. 3 is met; čl. 80 st. 2 tač. p fines the master. It rests on the event being 'viša sila'. -/
theorem conflict (h : Determined [forceMajeure] ashore) :
    GenuineConflict (reportToEither fun _ => True) fineMaster :=
  ⟨ashore, collision _ _ ashore ⟨Vessel.noConfusion, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩ trivial⟩

/-- The same landing and the fine on the company. -/
theorem conflict_legalPerson (h : Determined [forceMajeure] ashore) :
    GenuineConflict (reportToEither fun l => l.operator = .legalPerson) fineLegalPerson :=
  ⟨ashore, collision _ _ ashore ⟨Vessel.noConfusion, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩ rfl⟩

end BihLaw.Findings.Bih1704CrossCheck
