import BihLaw.Defeasible

/-!
# BIH-3031: one's own data from the Agency's registers: 5 KM for each access or a refusal (state Odluka o visini naknade čl. 2 st. 1, 4 st. 1) vs access to one's own data is free of charge (state Zakon o zaštiti ličnih podataka čl. 14 st. 5, 17)

Formalized in MH-2690.

**The fee decision** (43/10, Council of Ministers, under čl. 4 st. 3 of the law on the Agency, 56/08):
* čl. 2 st. 1: 'Za povremeni pristup podacima iz evidencija Agencije pravna i fizička lica, u skladu sa Pravilnikom o načinu pristupa evidencijama i razmjeni podataka, plaćaju naknadu 5,00 KM po jednom pristupu.'
* čl. 3 st. 1: proof of payment is enclosed with the request. Čl. 4 st. 1: 'U slučaju neispunjenja obaveze plaćanja naknade kod povremenog pristupa, Agencija će odbiti zahtjev za prijenos podataka'.
* No article makes an exception for one's own data. The rulebook on access (35/09, 55/15) čl. 8 has under 'povremeni pristup' that the Agency 'je dužna da omogući pristup podacima fizičkim licima u skladu sa' the laws on access to
  information and on data protection (st. 2); its čl. 16 sends to the fee decision for 'pravnim i fizičkim licima'.

**The data protection law** (12/25): čl. 17 st. 1 and 3 (access to one's own data and a copy); čl. 14 st. 5: 'sva komunikacija i djelovanja iz čl. 17. do 24. ovog zakona … pružaju se bez naknade'; a fee or a refusal is allowed where requests are 'očito
neosnovani ili pretjerani'; čl. 17 st. 3 allows one for further copies.

**Is the Agency the controller?** The main objection. Čl. 14 and 17 bind the 'kontrolor podataka', who 'samostalno ili s drugim određuje svrhe i sredstva obrade'; whoever processes 'uime kontrolora' is an 'obrađivač' (čl. 4 tač. h, k). The Agency 'nije vlasnik
podataka', the source authority is (law on the Agency čl. 8 st. 5), and it keeps them 'u ime izvornih organa' (rulebook on access čl. 1 st. 1). For its being a controller, alone or with the source authorities: a law gives it the registers to keep (čl. 8 st. 3, 20
st. 1) and has it decide on requests for data (čl. 9 st. 3 tač. g); the rulebook lays the duty of access under the data protection law on the Agency itself (čl. 8 st. 2). Taken here: it is one. `no_collision_if_processor` is the other reading.

**Does the reference to the rulebook bring in the free access?** Čl. 2 st. 1 has the fee paid 'u skladu sa Pravilnikom', and čl. 8 st. 2 of the rulebook has access given under the data protection law. If the fee so gives way to that law, the pair is
settled (`settled_if_reference_gives_way`). Not taken: the reference is about access, not its price, and names the earlier law (49/06).

**Before March 2027.** Čl. 116 st. 1 ('Odredbe drugih zakona … uskladit će se') is an order to lawmakers, names laws and suspends nothing. St. 2 gives controllers until 8. 3. 2027 for processing already begun: `alignment`, an exception read widely.

**Open terms.** Whether the request is manifestly unfounded or excessive (čl. 14 st. 5), and whether the fee, set under čl. 4 st. 3 of the law on the Agency, is a restriction čl. 25 st. 1 admits. The theorem supposes that neither is so.

**Priority.** A bylaw against a law of the same legal order: *superior* decides and does not reconcile.
-/

namespace BihLaw.Findings.Bih3031

open BihLaw

/-- A request of a natural person to the Agency for occasional access to data in its registers. -/
structure Request where
  /-- the day, YYYYMMDD -/
  day : Nat
  /-- this processing had begun before the state law applied (čl. 116 st. 2) -/
  begunBefore : Bool
  /-- the data are those of the person who asks, whose identity is proved -/
  ownData : Bool
  /-- copies of the same data already given to the person (čl. 17 st. 3) -/
  earlierCopies : Nat
  /-- processing by a competent authority for criminal matters (čl. 5 st. 3) -/
  crimePurpose : Bool
  /-- the copy would harm the rights of others (čl. 17 st. 4) -/
  harmsOthers : Bool
  deriving Repr

/-- What the Agency does. -/
structure Handling where
  /-- it gives access to the data -/
  given : Bool
  /-- the person has paid the fee -/
  paid : Bool
  deriving Repr

def feeDecision : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o visini naknade za pristup podacima iz evidencija Agencije za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 43/10", article := "čl. 2 st. 1, čl. 4 st. 1" }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- `Holds`: the fee is, for this request, a restriction čl. 25 st. 1 admits. -/
def restriction : OpenTerm Request :=
  { term := "neophodnu i proporcionalnu mjeru u demokratskom društvu", source := dataLaw "čl. 25 st. 1"
    decidedBy := "the Personal Data Protection Agency of BiH and the courts"
    why := "the article lists the aims and leaves the weighing of the restriction against them to whoever applies it" }

/-- `Holds`: the request is manifestly unfounded or excessive. -/
def excessive : OpenTerm Request :=
  { term := "očito neosnovani ili pretjerani", source := dataLaw "čl. 14 st. 5"
    decidedBy := "the controller, who bears the burden of proof (čl. 14 st. 6), then the Personal Data Protection Agency of BiH and the courts"
    why := "the article names repetition as an example and gives no measure" }

/-- Fee decision čl. 2 st. 1, 4 st. 1 (quoted above). Every request in the model is one for occasional access by a natural person, so nothing more is asked. Compliant: no access without the fee. -/
def payOrRefuse : Norm Request Handling :=
  { source := feeDecision
    enacted := 20100602
    scope := fun _ => True
    deontic := .duty fun _ h => h.given = true → h.paid = true }

def alignment : Exception Request :=
  { source := dataLaw "čl. 116 st. 2", holds := fun r => r.begunBefore = true ∧ r.day ≤ 20270308 }

def exceptions : List (Exception Request) :=
  [alignment,
   { source := dataLaw "čl. 25 st. 1", holds := fun r => restriction.Holds r },
   { source := dataLaw "čl. 14 st. 5", holds := fun r => excessive.Holds r },
   { source := dataLaw "čl. 5 st. 3", holds := fun r => r.crimePurpose = true },
   { source := dataLaw "čl. 17 st. 4", holds := fun r => r.harmsOthers = true }]

/-- Data protection law čl. 14 st. 5 with čl. 17 (quoted above). Conditions: the law applies (čl. 120), the addressee is a controller, one's own data, no earlier copy. Compliant: access, without a fee.
`controller`: whether the Agency is a controller of its registers. The registers are electronic (čl. 5 st. 1 is met). -/
def freeFor (controller : Prop) : Norm Request Handling :=
  { source := dataLaw "čl. 14 st. 5, čl. 17 st. 1, 3"
    enacted := 20250308
    scope := fun r => 20251005 ≤ r.day ∧ controller ∧ r.ownData = true ∧ r.earlierCopies = 0
    exceptions := exceptions
    deontic := .duty fun _ h => h.given = true ∧ h.paid = false }

/-- The reading taken: the Agency is a controller, alone or with the source authority. -/
def freeOwnData : Norm Request Handling := freeFor True

def witness : Request :=
  { day := 20260601, begunBefore := false, ownData := true, earlierCopies := 0, crimePurpose := false, harmsOthers := false }

/-- The same request about an older record, after the time of čl. 116 ran out. -/
def laterWitness : Request := { witness with day := 20270601, begunBefore := true }

theorem clash (r : Request) : Deontic.Clash payOrRefuse.deontic freeOwnData.deontic r :=
  fun _ hc => Bool.noConfusion ((hc.1 hc.2.1).symm.trans hc.2.2)

theorem unsettled : ¬ Settled payOrRefuse freeOwnData ∧ ¬ Settled freeOwnData payOrRefuse :=
  unsettled_of_rank_ne (by simp [payOrRefuse, freeOwnData, freeFor, feeDecision, dataLaw]) (fun h => h) (fun h => h)

/-- The witness in words: a citizen got their first identity card in December 2025. In June 2026 they ask the Agency, for the first time, which data on them the register of identity cards holds, and enclose no proof of payment. The fee
decision has the Agency refuse until 5 KM are paid; the law has it give the access free. If the request is not excessive and the fee is no restriction čl. 25 st. 1 admits, the Agency cannot do both. -/
theorem conflict (h : ¬ restriction.Holds witness) (he : ¬ excessive.Holds witness) : GenuineConflict payOrRefuse freeOwnData := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, ⟨⟨by decide, trivial, rfl, rfl⟩, ?_⟩, clash _⟩, unsettled⟩
  intro e hm
  simp only [freeOwnData, freeFor, exceptions, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl
  · simp [alignment, witness]
  · exact h
  · exact he
  all_goals simp [witness]

/-- After 8. 3. 2027 it does not matter when the record was opened. -/
theorem conflict_after_alignment (h : ¬ restriction.Holds laterWitness) (he : ¬ excessive.Holds laterWitness) :
    GenuineConflict payOrRefuse freeOwnData := by
  refine ⟨laterWitness, ⟨Norm.applies_of_no_exceptions rfl trivial, ⟨⟨by decide, trivial, rfl, rfl⟩, ?_⟩, clash _⟩, unsettled⟩
  intro e hm
  simp only [freeOwnData, freeFor, exceptions, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl
  · simp [alignment, laterWitness, witness]
  · exact h
  · exact he
  all_goals simp [laterWitness, witness]

/-! ## Controls -/

/-- The other reading: the Agency only processes the data for the source authority. Čl. 17 then speaks to that authority, and nothing collides. -/
theorem no_collision_if_processor (r : Request) : ¬ Collide payOrRefuse (freeFor False) r :=
  fun hc => hc.2.1.1.2.1

/-- The fee decision read so that its reference to the rulebook makes the fee give way to the data protection law. -/
def feeGivingWay : Norm Request Handling := { payOrRefuse with yields := fun src => src.act = "Zakon o zaštiti ličnih podataka" }

/-- On that reading the free access prevails and the pair is no defect. -/
theorem settled_if_reference_gives_way : Settled freeOwnData feeGivingWay := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion hp.2.1
  | posterior => exact Rank.noConfusion hp.2.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- The fee decision read as covering only the data of others. -/
def feeForOthersOnly : Norm Request Handling := { payOrRefuse with scope := fun r => r.ownData = false }

theorem no_collision_if_others_only (r : Request) : ¬ Collide feeForOthersOnly freeOwnData r :=
  fun hc => Bool.noConfusion ((hc.1.1 : r.ownData = false).symm.trans hc.2.1.1.2.2.1)

/-- If the fee is a restriction čl. 25 st. 1 admits, nothing collides. -/
theorem no_collision_if_restriction (r : Request) (h : restriction.Holds r) : ¬ Collide payOrRefuse freeOwnData r :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h

/-- Until 8. 3. 2027 nothing collides for processing begun before the state law applied. -/
theorem no_collision_during_alignment (r : Request) (h : alignment.holds r) : ¬ Collide payOrRefuse freeOwnData r :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) h

end BihLaw.Findings.Bih3031
