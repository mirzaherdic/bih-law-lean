import BihLaw.Defeasible

/-!
# BIH-3031, blind cross-check (MH-2766)

Independent second formalization, from the claim and the corpus text only. A natural person asks the Agency for identification
documents, once, for their own data in one of its registers. The fee decision has them pay 5 KM or be refused; the state data
protection law gives access and a first copy without a fee.

Two points are readings no clause decides, and both sides are proved: whether the Agency is a controller (`Role`), and whether the
access rulebook's reference to the data protection law makes the fee decision give way (`settled_if_rulebook_refers`).
-/

namespace BihLaw.Findings.Bih3031CrossCheck

/-- The decision of the Council of Ministers on the fee, at the article given. -/
def feeDecision (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o visini naknade za pristup podacima iz evidencija Agencije za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 43/10"
    article }

/-- The state Zakon o zaštiti ličnih podataka, at the article given. -/
def data (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o zaštiti ličnih podataka"
    gazette := "Službeni glasnik BiH 12/25"
    article }

/-- What the Agency is for the registers it keeps. Čl. 4 tač. h of the data law: the controller 'određuje svrhe i sredstva obrade', or
a law names it; tač. k: a processor works 'uime kontrolora podataka'. For `controller`: 'Agencija vodi evidenciju' (law on the Agency
čl. 8 st. 3, čl. 20 st. 1), it alone maintains and archives them (čl. 8 st. 4), and its director decides on requests (access rulebook
čl. 10). For `processor`: it keeps them 'u ime izvornih organa' (access rulebook čl. 1 st. 1) and is not the owner of the data
(law on the Agency čl. 8 st. 5). -/
inductive Role where
  | controller | processor
  deriving DecidableEq

/-- One request to the Agency. -/
structure Situation where
  /-- the data are in a register the Agency keeps (fee decision čl. 1) -/
  agencyRegister : Bool
  /-- a natural, not a legal, person asks -/
  naturalPerson : Bool
  /-- occasional access (access rulebook čl. 3, 8), not a standing connection -/
  occasional : Bool
  /-- the data asked for are the applicant's own (data law čl. 4 tač. b) -/
  ownData : Bool
  /-- identity shown (data law čl. 14 st. 7) -/
  identityShown : Bool
  /-- access or copies of these data the person has had before (data law čl. 17 st. 3) -/
  earlierCopies : Nat
  /-- data law čl. 5 st. 3: processed by a competent authority for the purposes of crime and public security -/
  crimePurpose : Bool
  /-- data law čl. 52: processing for journalistic, academic, artistic or literary expression -/
  expressionPurpose : Bool
  /-- data law čl. 13 st. 2 -/
  cannotIdentify : Bool
  /-- data law čl. 17 st. 4 -/
  harmsOthers : Bool
  /-- data law čl. 116 st. 2: the processing had begun before the law applied -/
  begunBefore : Bool
  /-- day of the request, `YYYYMMDD` -/
  date : Nat

/-- What the Agency does. -/
structure Conduct where
  given : Bool
  /-- fee taken, in fening -/
  charge : Nat

/-- Fee decision čl. 2 st. 1: 'Za povremeni pristup podacima … pravna i fizička lica, u skladu sa Pravilnikom …, plaćaju naknadu 5,00 KM po
jednom pristupu'; čl. 4 st. 1: 'U slučaju neispunjenja obaveze plaćanja … Agencija će odbiti zahtjev'. So data are given only for
500 fening. The words make no difference between one's own data and those of others. In force 2 June 2010 (čl. 6). -/
def fee : Norm Situation Conduct where
  source := feeDecision "čl. 2 st. 1, čl. 4 st. 1"
  enacted := 20100602
  scope s := s.agencyRegister = true ∧ s.occasional = true ∧ 20100602 ≤ s.date
  deontic := .duty fun _ c => c.given = true → c.charge = 500

/-- Data law čl. 14 st. 5, second sentence. -/
def excessive : OpenTerm Situation :=
  { term := "očito neosnovani ili pretjerani, posebno zbog učestalog ponavljanja"
    source := data "čl. 14 st. 5"
    decidedBy := "the controller, who bears the burden of proof (čl. 14 st. 6), then the Agency for the protection of personal data and the courts"
    why := "the law gives repetition as an example and no measure" }

/-- Data law čl. 25 st. 1: only a special law may restrict čl. 14 to 24. The fee stands in a bylaw; the law on the Agency čl. 4 st. 3 only
lets the Council of Ministers fix the price of services. Whether that is such a law stays open here. -/
def restriction : OpenTerm Situation :=
  { term := "ako se takvim ograničenjem poštuje suština osnovnih prava i sloboda i ako ono predstavlja neophodnu i proporcionalnu mjeru u demokratskom društvu"
    source := data "čl. 25 st. 1"
    decidedBy := "the controller, then the Agency for the protection of personal data and the courts"
    why := "whether the power to price services is a restriction by a special law, necessary and proportionate for a listed aim, is a judgment" }

/-- Data law čl. 17 st. 1 ('ima pravo da dobije … pristup ličnim podacima'), st. 3 ('osigurava kopiju ličnog podatka'; only 'dodatne
kopije' may be charged) with čl. 14 st. 5 ('sva komunikacija i djelovanja iz čl. 17. do 24. … pružaju se bez naknade'). The duty is the
controller's. Applied from 5 October 2025 (čl. 120). -/
def freeAccess (r : Role) : Norm Situation Conduct where
  source := data "čl. 14 st. 5, čl. 17 st. 1, čl. 17 st. 3"
  enacted := 20250308
  scope s := r = .controller ∧ s.agencyRegister = true ∧ s.naturalPerson = true ∧ s.ownData = true ∧ s.identityShown = true ∧
    s.earlierCopies = 0 ∧ 20251005 ≤ s.date
  exceptions :=
    [ { source := data "čl. 5 st. 3", holds := fun s => s.crimePurpose = true }
    , { source := data "čl. 52", holds := fun s => s.expressionPurpose = true }
    , { source := data "čl. 13 st. 2", holds := fun s => s.cannotIdentify = true }
    , { source := data "čl. 17 st. 4", holds := fun s => s.harmsOthers = true }
    , { source := data "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.date ≤ 20270308 }
    , { source := data "čl. 14 st. 5", holds := excessive.Holds }
    , { source := data "čl. 25 st. 1", holds := restriction.Holds } ]
  deontic := .duty fun _ c => c.given = true ∧ c.charge = 0

/-- In November 2026 a person who got a first identity card that spring asks the Agency in writing, once and for the first time, which
data on them its register of identity cards holds. -/
def witness : Situation :=
  { agencyRegister := true, naturalPerson := true, occasional := true, ownData := true, identityShown := true, earlierCopies := 0
    crimePurpose := false, expressionPurpose := false, cannotIdentify := false, harmsOthers := false, begunBefore := false
    date := 20261116 }

/-- A bylaw and a law, neither yielding. -/
theorem unsettled (r : Role) : ¬ Settled fee (freeAccess r) ∧ ¬ Settled (freeAccess r) fee :=
  unsettled_of_rank_ne (by simp [fee, freeAccess, feeDecision, data]) (fun h => h) (fun h => h)

theorem clash (r : Role) (s : Situation) : Deontic.Clash fee.deontic (freeAccess r).deontic s := by
  intro c ⟨h1, h2, h3⟩
  have := h1 h2
  omega

theorem freeAccess_applies (s : Situation) (hs : (freeAccess .controller).scope s) (h1 : s.crimePurpose = false)
    (h2 : s.expressionPurpose = false) (h3 : s.cannotIdentify = false) (h4 : s.harmsOthers = false)
    (h5 : ¬ (s.begunBefore = true ∧ s.date ≤ 20270308)) (he : ¬ excessive.Holds s) (hr : ¬ restriction.Holds s) :
    (freeAccess .controller).applies s := by
  refine ⟨hs, ?_⟩
  intro e h
  simp only [freeAccess, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · simp [h1]
  · simp [h2]
  · simp [h3]
  · simp [h4]
  · exact h5
  · exact he
  · exact hr

/-- The witness falls under both acts if the Agency is a controller: the decision has the data given for 5 KM only, the law has them given
for nothing. It also rests on two determinations: a first request is not excessive, and the price is no restriction čl. 25 admits. -/
theorem conflict (he : ¬ excessive.Holds witness) (hr : ¬ restriction.Holds witness) :
    GenuineConflict fee (freeAccess .controller) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [fee, witness]),
    freeAccess_applies witness (by simp [freeAccess, witness]) rfl rfl rfl rfl (by simp [witness]) he hr, clash _ _⟩, unsettled _⟩

/-- The same request after 8 March 2027, for data processed since before the law: the time of čl. 116 st. 2 no longer helps. -/
def later : Situation := { witness with begunBefore := true, date := 20270401 }

theorem conflict_after_transition (he : ¬ excessive.Holds later) (hr : ¬ restriction.Holds later) :
    GenuineConflict fee (freeAccess .controller) :=
  ⟨later, ⟨Norm.applies_of_no_exceptions rfl (by simp [fee, later, witness]),
    freeAccess_applies later (by simp [freeAccess, later, witness]) rfl rfl rfl rfl (by simp [later]) he hr, clash _ _⟩, unsettled _⟩

/-- Control: if the Agency only processes in the name of the source bodies, čl. 14 and 17 bind those bodies and nothing collides here. -/
theorem no_conflict_if_processor : ¬ GenuineConflict fee (freeAccess .processor) := by
  rintro ⟨s, ⟨_, h, _⟩, _⟩
  exact absurd h.1.1 (by decide)

/-- The other reading of the decision. It is applied 'u skladu sa Pravilnikom o načinu pristupa evidencijama i razmjeni podataka', whose čl. 8
st. 2 has the Agency give natural persons access 'u skladu sa … Zakonom o zaštiti ličnih podataka'. If that covers the price too, the
decision gives way. Against it: čl. 16 of the same rulebook sends the fee of natural persons to this decision. -/
def feeReferring : Norm Situation Conduct := { fee with yields := fun src => src.act = (data "").act }

/-- Control: on that reading the pair is settled for the law. -/
theorem settled_if_rulebook_refers (r : Role) : Settled (freeAccess r) feeReferring := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.2.1 (by simp [SameRank, feeReferring, fee, freeAccess, feeDecision, data])
  | posterior => exact absurd h.2.1 (by simp [SameRank, feeReferring, fee, freeAccess, feeDecision, data])
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- Control: a request for another person's data stays under the decision alone. -/
theorem no_collision_for_others (r : Role) (s : Situation) (h : s.ownData = false) : ¬ Collide fee (freeAccess r) s := by
  intro hc
  have := hc.2.1.1.2.2.2.1
  simp [h] at this

end BihLaw.Findings.Bih3031CrossCheck
