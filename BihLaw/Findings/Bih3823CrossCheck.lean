import BihLaw.Defeasible

/-!
# BIH-3823, blind cross-check (MH-2569)

Independent second formalization, from the claim and the corpus text only. A person asks a public body of Republika Srpska for a copy of
their own file. The access law lets the copy be made only after its cost is paid; the state data protection law gives the first copy of
one's own data without a fee. The pages the person's own data fill are counted, not the pages of the file.
-/

namespace BihLaw.Findings.Bih3823CrossCheck

/-- The RS Zakon o slobodi pristupa informacijama, at the article given. -/
def access (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Закон о слободи приступа информацијама"
    gazette := "Službeni glasnik Republike Srpske 20/01"
    article }

/-- The state Zakon o zaštiti ličnih podataka, at the article given. -/
def data (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o zaštiti ličnih podataka"
    gazette := "Službeni glasnik BiH 12/25"
    article }

/-- Who makes the request (access law čl. 11 st. 3). -/
inductive Applicant where
  | self | legalRepresentative | authorised | other
  deriving DecidableEq

/-- One request to one body, and the copy asked for in it. -/
structure Situation where
  /-- access law čl. 3: a public body of the entity -/
  publicBody : Bool
  /-- access law čl. 3, 4: the information is under its control -/
  hasControl : Bool
  /-- access law čl. 11 st. 2: in writing, in an official language, clear enough to find the information, with name and contact -/
  formalRequest : Bool
  applicant : Applicant
  /-- access law čl. 11 st. 3: signed, identity document shown (and proof of representation) -/
  identityShown : Bool
  /-- access law čl. 14 st. 2: access is granted, in whole or in part -/
  accessGranted : Bool
  /-- the applicant wants a copy, not only to look at the file -/
  wantsCopy : Bool
  /-- access law čl. 25 st. 2: the access is governed by a law on court procedure, on privileges or on administrative fees -/
  underProcedureOrFeeLaw : Bool
  /-- pages to be copied -/
  pages : Nat
  /-- of these, the pages filled by the applicant's own personal data (data law čl. 4 tač. a) -/
  ownDataPages : Nat
  /-- photocopies of standard size (access law čl. 16) -/
  standardSize : Bool
  /-- price of a page in fening under the minister's instruction (access law čl. 16) -/
  pagePrice : Nat
  /-- data law čl. 4 tač. h: the body determines the purpose and means of the processing, or a law names it as controller -/
  controller : Bool
  /-- data law čl. 6 st. 1: seat in Bosnia and Herzegovina -/
  seatInBiH : Bool
  /-- data law čl. 5 st. 1: automated, or part of a filing system -/
  automatedOrFiled : Bool
  /-- data law čl. 5 st. 3: a competent authority processes for the purposes of crime and public security -/
  crimePurpose : Bool
  /-- data law čl. 52: processing for journalistic, academic, artistic or literary expression -/
  expressionPurpose : Bool
  /-- data law čl. 13 st. 2: the body cannot tell whose data they are -/
  cannotIdentify : Bool
  /-- data law čl. 17 st. 3: copies of these data the person has had before -/
  earlierCopies : Nat
  /-- data law čl. 17 st. 4: the copy would harm the rights and freedoms of others -/
  harmsOthers : Bool
  /-- data law čl. 116 st. 2: the processing had begun before the law applied -/
  begunBefore : Bool
  /-- day of the request, `YYYYMMDD` -/
  date : Nat
  /-- the request names the data protection law (only for the control `no_collision_if_named`) -/
  namesDataLaw : Bool

/-- What the body does with the copy. -/
structure Conduct where
  copied : Bool
  /-- what the applicant has to pay for it, in fening -/
  charge : Nat
  /-- the copy is made only after the payment -/
  afterPayment : Bool

/-- Access law čl. 16: the cost of copying; of standard photocopies the first ten pages are free. -/
def cost (s : Situation) : Nat :=
  (if s.standardSize then s.pages - 10 else s.pages) * s.pagePrice

/-- Access law čl. 14 st. 2 with čl. 16. Čl. 14 st. 2 tač. b: 'умножавање подносиоцу захтјева обезбјеђује након извршене уплате';
čl. 16: 'Накнаде се наплаћују само за стварни трошак умножавања', 'За стандардну величину фотокопија, првих десет страна се не наплаћује'. Where something is to be paid, no copy is made
before it is paid. The norm is written weakly: it does not say that the body must copy. Čl. 11 st. 3 limits who may ask for personal
information; čl. 25 st. 2 leaves access under procedural and fee laws to those laws (exception). Čl. 25 st. 1 puts this law before
other laws 'који су на снази у Републици Српској': written as `overrides` for every law, which has effect only within one legal order, as an
entity law cannot set aside a state law. Čl. 25 st. 4 protects the rights of this law from later ones; a free copy restricts none. -/
def payFirst : Norm Situation Conduct where
  source := access "čl. 14 st. 2, čl. 16, čl. 11 st. 3"
  enacted := 20010526
  scope s := s.publicBody = true ∧ s.hasControl = true ∧ s.formalRequest = true ∧ s.applicant ≠ .other ∧ s.identityShown = true ∧
    s.accessGranted = true ∧ s.wantsCopy = true ∧ 0 < cost s
  exceptions := [{ source := access "čl. 25 st. 2", holds := fun s => s.underProcedureOrFeeLaw = true }]
  overrides := fun src => src.rank = .law
  deontic := .duty fun s c => c.copied = true → c.charge = cost s ∧ c.afterPayment = true

/-- Data law čl. 25 st. 1: a special law may restrict čl. 14 to 24. -/
def restriction : OpenTerm Situation :=
  { term := "ako se takvim ograničenjem poštuje suština osnovnih prava i sloboda i ako ono predstavlja neophodnu i proporcionalnu mjeru u demokratskom društvu"
    source := data "čl. 25 st. 1"
    decidedBy := "the controller, then the Agency for the protection of personal data and the courts"
    why := "whether the charge of the access law is a restriction by a special law that is necessary and proportionate for one of the listed aims is a judgment" }

/-- Data law čl. 14 st. 5, second sentence: then a fee may be charged or the request refused. -/
def excessive : OpenTerm Situation :=
  { term := "očito neosnovani ili pretjerani, posebno zbog učestalog ponavljanja"
    source := data "čl. 14 st. 5"
    decidedBy := "the controller, who bears the burden of proof (čl. 14 st. 6), then the Agency and the courts"
    why := "the law gives repetition as an example and no measure" }

/-- Data law čl. 17 st. 3 ('Kontrolor podataka osigurava kopiju ličnog podatka koji se obrađuje. Za sve dodatne kopije … može naplatiti
opravdanu naknadu') with čl. 14 st. 5 ('sva komunikacija i djelovanja iz čl. 17. do 24. … pružaju se bez naknade'). Applied from
5 October 2025 (čl. 120), also when the rules on access to information are applied (čl. 53 st. 2), so a request for one's own data under the
access law is a request under čl. 17, which asks for no citation: an inference, see `no_collision_if_named`. A representative
asks in the person's name. The copy is of the data: other pages of the file may be charged. -/
def freeCopy : Norm Situation Conduct where
  source := data "čl. 14 st. 5, čl. 17 st. 3, čl. 53 st. 2"
  enacted := 20250308
  scope s := s.controller = true ∧ s.seatInBiH = true ∧ s.automatedOrFiled = true ∧ s.applicant ≠ .other ∧ s.identityShown = true ∧
    s.wantsCopy = true ∧ 0 < s.ownDataPages ∧ s.earlierCopies = 0 ∧ 20251005 ≤ s.date
  exceptions :=
    [ { source := data "čl. 5 st. 3", holds := fun s => s.crimePurpose = true }
    , { source := data "čl. 52", holds := fun s => s.expressionPurpose = true }
    , { source := data "čl. 13 st. 2", holds := fun s => s.cannotIdentify = true }
    , { source := data "čl. 17 st. 4", holds := fun s => s.harmsOthers = true }
    , { source := data "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.date ≤ 20270308 }
    , { source := data "čl. 14 st. 5", holds := excessive.Holds }
    , { source := data "čl. 25 st. 1", holds := restriction.Holds } ]
  deontic := .duty fun s c => c.copied = true ∧ c.charge ≤ (s.pages - s.ownDataPages) * s.pagePrice

/-- In November 2026 a person asks, with an identity card, for a first copy of the file a ministry opened on them that spring:
thirty pages, all of them about the person. The instruction's price is taken as 10 fening a page; any price above zero does. -/
def witness : Situation :=
  { publicBody := true, hasControl := true, formalRequest := true, applicant := .self, identityShown := true, accessGranted := true
    wantsCopy := true, underProcedureOrFeeLaw := false, pages := 30, ownDataPages := 30, standardSize := true, pagePrice := 10
    controller := true, seatInBiH := true, automatedOrFiled := true, crimePurpose := false, expressionPurpose := false
    cannotIdentify := false, earlierCopies := 0, harmsOthers := false, begunBefore := false, date := 20261116, namesDataLaw := false }

/-- Two legal orders, and neither norm yields to the other. -/
theorem unsettled : ¬ Settled payFirst freeCopy ∧ ¬ Settled freeCopy payFirst :=
  unsettled_of_order_ne (by simp [payFirst, freeCopy, access, data]) (fun h => h) (fun h => h)

theorem payFirst_applies : payFirst.applies witness :=
  ⟨by simp [payFirst, witness, cost], by simp [payFirst, witness]⟩

theorem freeCopy_applies (hr : ¬ restriction.Holds witness) (he : ¬ excessive.Holds witness) : freeCopy.applies witness := by
  refine ⟨by simp [freeCopy, witness], ?_⟩
  intro e h
  simp only [freeCopy, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · simp [witness]
  · simp [witness]
  · simp [witness]
  · simp [witness]
  · simp [witness]
  · exact he
  · exact hr

/-- For any request: once the person's own data fill more than ten standard pages and a page has a price, no conduct meets both. -/
theorem clash_over_ten (s : Situation) (hs : s.standardSize = true) (hd : 10 < s.ownDataPages) (hp : s.ownDataPages ≤ s.pages)
    (hc : 0 < s.pagePrice) : Deontic.Clash payFirst.deontic freeCopy.deontic s := by
  intro c ⟨h1, h2, h3⟩
  have h := (h1 h2).1
  simp only [cost, hs, if_true] at h
  have : (s.pages - s.ownDataPages) * s.pagePrice < (s.pages - 10) * s.pagePrice :=
    Nat.mul_lt_mul_of_pos_right (by omega) hc
  omega

/-- The witness falls under both laws. The access law has the copy made only after two marks are paid; the data law has it made for
nothing. It rests on two determinations: the charge is no restriction that čl. 25 st. 1 admits, and a first request for one file is
neither manifestly unfounded nor excessive. -/
theorem conflict (hr : ¬ restriction.Holds witness) (he : ¬ excessive.Holds witness) : GenuineConflict payFirst freeCopy :=
  ⟨witness, ⟨payFirst_applies, freeCopy_applies hr he,
    clash_over_ten witness rfl (by decide) (by decide) (by decide)⟩, unsettled⟩

/-- Control: if the charge is a restriction čl. 25 st. 1 admits, nothing collides. -/
theorem no_collision_if_restriction (s : Situation) (h : restriction.Holds s) : ¬ Collide payFirst freeCopy s :=
  not_collide_of_defeated_right ⟨{ source := data "čl. 25 st. 1", holds := restriction.Holds }, by simp [freeCopy], h⟩

/-- Control: where the person's own data fill ten standard pages at most, both are met: the other pages are paid for first. -/
theorem no_clash_up_to_ten (s : Situation) (hs : s.standardSize = true) (hd : s.ownDataPages ≤ 10) :
    ¬ Deontic.Clash payFirst.deontic freeCopy.deontic s := by
  intro h
  refine h ⟨true, cost s, true⟩ ⟨fun _ => ⟨rfl, rfl⟩, rfl, ?_⟩
  simp only [cost, hs, if_true]
  exact Nat.mul_le_mul_right _ (by omega)

/-- The other reading: čl. 17 only for a request that names the data protection law. -/
def freeCopyNamed : Norm Situation Conduct :=
  { freeCopy with scope := fun s => freeCopy.scope s ∧ s.namesDataLaw = true }

/-- Control: on that reading the witness, who names no law, falls under the access law alone. -/
theorem no_collision_if_named : ¬ Collide payFirst freeCopyNamed witness := by
  intro h
  have := h.2.1.1.2
  simp [witness] at this

/-- And even then a person who names both laws stands under both. -/
def namesBoth : Situation := { witness with namesDataLaw := true }

theorem named_scopes_meet : payFirst.scope namesBoth ∧ freeCopyNamed.scope namesBoth := by
  simp [payFirst, freeCopyNamed, freeCopy, namesBoth, witness, cost]

end BihLaw.Findings.Bih3823CrossCheck
