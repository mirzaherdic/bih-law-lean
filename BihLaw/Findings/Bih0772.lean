import BihLaw.Defects

/-!
# BIH-0772: the urban planning consent for a work without a building permit (SBK Zakon o građenju čl. 31 st. 2) in an area with a detailed planning document, where no such consent is issued (SBK Zakon o prostornom uređenju čl. 67 st. 4)

Srednjobosanski kanton: Zakon o građenju (ZG, Službene novine Srednjobosanskog kantona 10/14, 1/25) and Zakon o prostornom
uređenju (ZPU, Službene novine Srednjobosanskog kantona 11/14, 1/25); 1/25 applied in `corpus/`, no official consolidations. Both
laws were adopted at the Assembly's session of 16. 7. 2014. Formalized in MH-782.

**The reading.** ZG čl. 31 st. 2 obliges the investor to obtain an 'urbanistička saglasnost'. Two readings, `Meaning`:
* `.consent`: the act of that name of ZPU čl. 62–78. The defect rests on it.
* `.planningAct`: loosely, whatever act the area's regime gives, so in a detailed-plan area the location information. On it the
  duty can always be met (`planningAct_meetable`).

For the first, the acts' own words:
* ZPU čl. 67 st. 4 sets the two acts against each other: 'ne izdaje se urbanistička saglasnost, nego … lokacijsku informaciju'.
  They have separate chapters (čl. 62–78, čl. 79–84), bases (development plans, čl. 62 st. 1; detailed plans, čl. 79 st. 1) and
  procedures.
* ZG names both where it means both: čl. 34 and čl. 35 st. 2 tač. a ('urbanistička saglasnost … ili lokacijska informacija').
* The consent is made to serve a work without a permit, the location information is not: a consent's one-year period for asking
  for the permit has the exception 'osim ako … nije potrebno odobrenje za građenje' (ZPU čl. 78 st. 1), which the same rule on the
  location information lacks (čl. 84 st. 1).
* ZG čl. 70 st. 1 tač. a has the inspector order the removal of a work of čl. 31 built without the 'urbanističke saglasnosti'.

Against it: ZG čl. 43 st. 2 has every amendment of a building permit made on an amended 'urbanističke saglasnosti', although a
permit in a detailed-plan area rests on a location information, so ZG does not keep the two apart everywhere. The text does not
settle the point; the cross-check should weigh it.

**What complying needs.** That the investor has the consent, and so that one was issued. ZPU čl. 67 st. 4 forbids issuing it for a
'građevinu' in an area with a detailed planning document. A consent issued before that document was adopted and still valid
(ZPU čl. 78) is counted as complying. The second half of st. 2 (settling the property relations in the consent procedure) is
left out of the condition, which only makes complying easier. Not building is no way out in the witness: the work is being built,
as in ZG čl. 70 st. 1 tač. a ('ako se gradi ili je izgrađena').

**Left out.** Roof solar panels over 23 kW (čl. 31 st. 1 tač. n): the later and special provisions of 1/25 (ZG čl. 31 st. 3–4,
čl. 50 st. 2, čl. 54 st. 3) provide for their consent, and may take them out of ZPU čl. 67 st. 4.
-/

namespace BihLaw.Findings.Bih0772

open BihLaw

/-- The works of ZG čl. 31 st. 1 without a building permit, tač. n left out (see the header). -/
inductive Item where
  /-- tač. a: replacing equipment, regular maintenance and repair that is no reconstruction. -/
  | maintenance
  /-- tač. b: connections to the networks. -/
  | connection
  /-- tač. c: a tomb. -/
  | tomb
  /-- tač. d: fencing a parcel, except on the street side. -/
  | fence
  /-- tač. e: arranging the grounds of a building, within the item's limits. -/
  | grounds
  /-- tač. f: a greenhouse for plants, gross floor area up to 12 m². -/
  | greenhouse
  /-- tač. g: a water well or cistern, up to 10 m³. -/
  | wellOrCistern
  /-- tač. h: a septic tank up to 10 m³ on the parcel of a building with a permit, its place determined beforehand. -/
  | septicTank
  /-- tač. i: a simpler playground. -/
  | playground
  /-- tač. j: a public transport shelter. -/
  | shelter
  /-- tač. k: an advertising panel up to 12 m², vertical traffic signs by an existing road. -/
  | panel
  /-- tač. l: sports grounds without stands, resting on the ground. -/
  | sportsGround
  /-- tač. m: works for the access of persons with difficulties in moving. -/
  | access
  deriving DecidableEq, Repr

/-- A work an investor in the Canton is building or has built. -/
structure Work where
  item : Item
  /-- The volume in litres (tač. g, h). -/
  volume : Nat
  /-- The area in dm² (tač. f, k). -/
  area : Nat
  /-- It is a 'građevina' (ZG čl. 31 st. 2 'Za građevine iz stava (1)'; ZPU čl. 60 st. 2: 'građevine svih vrsta', 'građevine
  trajno povezane s tlom'), and not only a work on or an intervention in space. -/
  isBuilding : Bool
  /-- A detailed planning document (zoning plan, regulation plan, urban project) has been adopted for the area. -/
  detailedPlan : Bool
  /-- The investor holds a consent issued before that document was adopted and still valid (ZPU čl. 78). -/
  earlierConsent : Bool
  deriving Repr

/-- The measures ZG čl. 31 st. 1 sets for its items. -/
def Work.withinMeasure (s : Work) : Prop :=
  match s.item with
  | .wellOrCistern | .septicTank => s.volume ≤ 10000
  | .greenhouse | .panel => s.area ≤ 1200
  | _ => True

/-- The planning act the investor has for the work. -/
inductive Act where
  /-- 'Urbanistička saglasnost' (ZPU čl. 62). -/
  | consent
  /-- 'Lokacijska informacija' (ZPU čl. 79). -/
  | locationInfo
  | nothing
  deriving DecidableEq, Repr

/-- ZPU čl. 67 st. 4 governs the work: "Izuzetno od odredbe stava (1) ovoga člana, za građevinu koja se namjerava graditi u
prostoru za koji su doneseni detaljni planski dokumenti (zoning-plan, regulacijski plan ili urbanistički projekt) ne izdaje se
urbanistička saglasnost, nego Ministarstvo ili općinska služba izdaju lokacijsku informaciju." -/
def Work.infoInstead (s : Work) : Prop := s.isBuilding = true ∧ s.detailedPlan = true

/-- What the ZPU makes possible to have: a consent where čl. 67 st. 4 does not forbid issuing it (st. 1: 'Urbanističku
saglasnost izdaju općinska služba ili Ministarstvo'), or an earlier one still valid; a location information where čl. 67 st. 4
gives it. -/
def Available (s : Work) : Act → Prop
  | .consent => ¬ s.infoInstead ∨ s.earlierConsent = true
  | .locationInfo => s.infoInstead
  | .nothing => True

/-- The two readings of 'urbanistička saglasnost' in ZG čl. 31 st. 2 (see the header). -/
inductive Meaning where
  | consent
  | planningAct
  deriving DecidableEq, Repr

/-- The acts that satisfy the duty on each reading. -/
def Meaning.satisfiedBy : Meaning → Act → Prop
  | .consent, c => c = .consent
  | .planningAct, c => c = .consent ∨ c = .locationInfo

/-- ZG čl. 31 st. 2: "Za građevine iz stava (1) ovoga člana investitor je obavezan pribaviti urbanističku saglasnost i u
postupku izdavanja urbanističke saglasnosti riješiti imovinsko pravne odnose u skladu sa članom 36. ovoga zakona." With st. 1:
"… odobrenje za građenje nije potrebno: … g) za bunar za vodu ili cisternu za vodu, zapremine do 10 m3; …"

Conditions encoded: a work of st. 1 within its item's measure, and a 'građevina'. Compliant: the investor has the act the duty
asks for (on the reading `m`), and the ZPU makes that act available for the work. -/
def obtainConsent (m : Meaning) : Norm Work Act :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o građenju",
                gazette := "Službene novine Srednjobosanskog kantona 10/14, 1/25", article := "čl. 31 st. 2" }
    scope := fun s => s.isBuilding = true ∧ s.withinMeasure
    deontic := .duty fun s c => m.satisfiedBy c ∧ Available s c }

/-- Every building of čl. 31 st. 1 in a detailed-plan area, without an earlier consent, is a case where the duty cannot be met. -/
theorem impossibleAt (s : Work) (h : (obtainConsent .consent).scope s) (hp : s.detailedPlan = true)
    (he : s.earlierConsent = false) : ImpossibleDutyAt (obtainConsent .consent) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨hc, ha⟩
  have hc' : c = .consent := hc
  subst hc'
  rcases ha with ha | ha
  · exact ha ⟨h.1, hp⟩
  · rw [he] at ha
    exact Bool.noConfusion ha

/-- Witness: a water cistern of 8 m³ on a parcel in an area with a regulation plan, no earlier consent. -/
def cistern : Work :=
  { item := .wellOrCistern, volume := 8000, area := 0, isBuilding := true, detailedPlan := true, earlierConsent := false }

/-- The witness in words: an owner builds a water cistern of 8 m³ on a parcel in an area of Travnik covered by a regulation plan.
It needs no building permit (ZG čl. 31 st. 1 tač. g), but ZG čl. 31 st. 2 obliges the owner to obtain an urban planning consent.
In that area ZPU čl. 67 st. 4 issues none, only a location information. -/
theorem defect : ImpossibleDuty (obtainConsent .consent) :=
  ⟨cistern, impossibleAt cistern ⟨rfl, show 8000 ≤ 10000 by decide⟩ rfl rfl⟩

/-- Control: outside a detailed-plan area the duty can be met. -/
theorem meetable_without_plan (s : Work) (h : s.detailedPlan = false) :
    ¬ ImpossibleDutyAt (obtainConsent .consent) s := by
  intro ⟨_, hu⟩
  refine hu .consent ⟨rfl, Or.inl fun hi => ?_⟩
  have := hi.2
  rw [h] at this
  exact Bool.noConfusion this

/-- The other reading: if 'urbanistička saglasnost' means whichever planning act the area's regime gives, the duty can be met in
every situation it governs. The finding depends on the reading. -/
theorem planningAct_meetable : ¬ ImpossibleDuty (obtainConsent .planningAct) :=
  not_impossibleDuty_of_meetable (n := obtainConsent .planningAct) rfl fun s _ => by
    by_cases h : s.infoInstead
    · exact ⟨.locationInfo, Or.inr rfl, h⟩
    · exact ⟨.consent, Or.inl rfl, Or.inl h⟩

end BihLaw.Findings.Bih0772
