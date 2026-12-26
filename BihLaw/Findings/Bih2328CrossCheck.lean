import BihLaw.Defeasible

/-!
# BIH-2328, cross-check (MH-2385)

Second formalization, written without reading `BihLaw.Findings.Bih2328` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2385 and the text of the three acts in `corpus/`.

* FBiH Zakon o državljanstvu (34/16) čl. 20: "Državljaninu Federacije koji živi na teritoriji Federacije može biti
  odobren otpust iz državljanstva Federacije na osnovu zahtjeva za otpust i koji ispunjava sljedeće uvjete: …".
* FBiH Pravilnik (85/16, 38/22, 26/25) čl. 68 st. 2: the application of an adult is decided on the basis of čl. 20;
  čl. 69 st. 1: the conditions of čl. 20 are what is considered; st. 2: "Federalno ministarstvo donosi rješenje kojim
  zahtjev može biti uvažen ili odbijen, što zavisi od utvrđenog činjeničnog stanja i ispunjenja uvjeta utvrđenih u
  članu 20. …". So the application is granted only where čl. 20 is met.
* State Zakon o državljanstvu BiH (22/16, consolidated) čl. 21: "Otpust iz državljanstva BiH može biti odobren na osnovu
  zahtjeva lica koje živi na teritoriji Bosne i Hercegovine, koje ispunjava slijedeće uslove: …". Čl. 31 st. 2 gives
  the decision to the authorities of the entities; čl. 17 forbids the loss that leaves a person stateless.

**One decision, two citizenships.** Release ends both: whoever loses the citizenship of BiH loses that of the entity
(state čl. 27, FBiH čl. 2 st. 2 and 3), and the Federal Ministry's records list those whose citizenship of BiH *and* of the
Federation ended by release under čl. 20 and 21 (Pravilnik čl. 80 st. 2 tač. a). The conduct is therefore the one ruling
of the Federal Ministry on the application.

**What was looked for and not found.** No clause of čl. 20 or of the Pravilnik gives way to the state law: čl. 1 of the FBiH law
says it regulates 'u skladu sa' that law, and Pravilnik čl. 3 st. 2 has the authorities apply both sets of rules 'istovremeno';
neither says which one to apply where they differ. State čl. 1 st. 2 requires the entity laws to be in accordance with it, which makes
the entity norm unlawful where it collides and reconciles nothing. State čl. 29 and 30 let the person change the
entity citizenship if they wish; čl. 21 does not ask them to. Republika Srpska releases only its own citizens
(its law, čl. 20), so its ministry is no other way for a citizen of the Federation.
-/

namespace BihLaw.Findings.Bih2328CrossCheck

inductive Entity where
  | federacija
  | republikaSrpska
  deriving Repr, DecidableEq

/-- Where the applicant lives ('živi na teritoriji'). -/
inductive Place where
  | federacija
  | republikaSrpska
  | brckoDistrikt
  | inozemstvo
  deriving Repr, DecidableEq

/-- An application for release and the facts established on it. -/
structure Situation where
  /-- The entity whose citizen the applicant is. -/
  citizenOf : Entity
  /-- The entity whose authority decides. -/
  decidedBy : Entity
  livesIn : Place
  age : Nat
  /-- Criminal proceedings are pending. -/
  proceedings : Bool
  /-- They concern an offence prosecuted ex officio. -/
  exOfficio : Bool
  convictedInFederation : Bool
  convictedInBiH : Bool
  sentenceServed : Bool
  /-- All contributions, taxes and other payments fixed by final decisions are paid. -/
  dutiesPaid : Bool
  /-- Has acquired, or is guaranteed, the citizenship of another state. -/
  foreignCitizenship : Bool
  militaryDone : Bool
  /-- Would be left without any citizenship. -/
  leftStateless : Bool
  /-- The application was filed before the FBiH law entered into force (5. 5. 2016) and was then undecided. -/
  filedBeforeFbihLaw : Bool
  deriving Repr, DecidableEq

inductive Ruling where
  | granted
  | refused
  deriving Repr, DecidableEq

/-- The territory of Bosnia and Herzegovina: both entities and the Brčko Distrikt. -/
def InBiH (p : Place) : Prop := p ≠ .inozemstvo

/-- FBiH čl. 20, lead-in and tač. a to d. -/
def MeetsCl20 (s : Situation) : Prop :=
  s.citizenOf = .federacija ∧ s.livesIn = .federacija ∧ 18 ≤ s.age ∧
    s.proceedings = false ∧ (s.convictedInFederation = true → s.sentenceServed = true) ∧
    s.dutiesPaid = true ∧ s.foreignCitizenship = true

/-- FBiH čl. 49: undecided earlier applications are finished under the law more favourable to the party. -/
def earlierApplication : Exception Situation where
  source := ⟨.fbih, .law, "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    "Službene novine Federacije BiH 34/16", "čl. 49"⟩
  holds s := s.filedBeforeFbihLaw = true

/-- FBiH čl. 20 with Pravilnik čl. 68 st. 2 and 69 st. 1 and 2. Conditions: an adult citizen of the Federation applies for
release and the Federation's authority decides. The application is granted only if čl. 20 is met. -/
def onlyUnderCl20 : Norm Situation Ruling where
  source := ⟨.fbih, .law, "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    "Službene novine Federacije BiH 34/16", "čl. 20"⟩
  scope s := s.citizenOf = .federacija ∧ s.decidedBy = .federacija ∧ 18 ≤ s.age
  exceptions := [earlierApplication]
  deontic := .duty fun s r => r = .granted → MeetsCl20 s

/-- State čl. 17: no loss of citizenship that leaves the person stateless. -/
def stateless : Exception Situation where
  source := ⟨.state, .law, "Zakon o državljanstvu Bosne i Hercegovine",
    "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    "čl. 17"⟩
  holds s := s.leftStateless = true

/-- State čl. 21 with čl. 2 st. 1 (citizens of either entity are citizens of BiH) and čl. 31 st. 2. Conditions: the
applicant lives in the territory of BiH and meets tač. a to e; the authority of the applicant's entity decides. It may
grant the release. Tač. b prints 'da tu kaznu izdržava' (is serving) where FBiH čl. 20 has 'izdržalo' (has served);
it is read here as served, and the witness has no conviction. -/
def mayRelease : Norm Situation Ruling where
  source := ⟨.state, .law, "Zakon o državljanstvu Bosne i Hercegovine",
    "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    "čl. 21"⟩
  scope s := s.decidedBy = s.citizenOf ∧ InBiH s.livesIn ∧ 18 ≤ s.age ∧
    ¬ (s.proceedings = true ∧ s.exOfficio = true) ∧ (s.convictedInBiH = true → s.sentenceServed = true) ∧
    s.dutiesPaid = true ∧ s.foreignCitizenship = true ∧ s.militaryDone = true
  exceptions := [stateless]
  deontic := .permission fun _ r => r = .granted

/-- A citizen of the Federation, 30 years old, who meets every condition but the place of living. -/
def applicant (p : Place) : Situation :=
  { citizenOf := .federacija, decidedBy := .federacija, livesIn := p, age := 30, proceedings := false,
    exOfficio := false, convictedInFederation := false, convictedInBiH := false, sentenceServed := false,
    dutiesPaid := true, foreignCitizenship := true, militaryDone := true, leftStateless := false,
    filedBeforeFbihLaw := false }

theorem duty_applies (p : Place) : onlyUnderCl20.applies (applicant p) := by
  refine ⟨⟨rfl, rfl, by simp [applicant]⟩, ?_⟩
  intro e he
  simp only [onlyUnderCl20, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [earlierApplication, applicant]

theorem permission_applies {p : Place} (hp : InBiH p) : mayRelease.applies (applicant p) := by
  refine ⟨⟨rfl, hp, by simp [applicant], by simp [applicant], by simp [applicant], rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [mayRelease, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [stateless, applicant]

theorem unsettled : ¬ Settled mayRelease onlyUnderCl20 ∧ ¬ Settled onlyUnderCl20 mayRelease :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- For this applicant the norms collide exactly outside the Federation but within BiH: Republika Srpska and Brčko. -/
theorem collide_iff (p : Place) :
    Collide mayRelease onlyUnderCl20 (applicant p) ↔ p = .republikaSrpska ∨ p = .brckoDistrikt := by
  constructor
  · intro ⟨h1, _, r, hr, hn⟩
    have hb : InBiH p := h1.1.2.1
    cases p with
    | federacija =>
      exact absurd (fun _ => ⟨rfl, rfl, by simp [applicant], rfl, by simp [applicant], rfl, rfl⟩) hn
    | republikaSrpska => exact Or.inl rfl
    | brckoDistrikt => exact Or.inr rfl
    | inozemstvo => exact absurd rfl hb
  · intro h
    have hb : InBiH p := by rcases h with rfl | rfl <;> simp [InBiH]
    refine ⟨permission_applies hb, duty_applies p, .granted, rfl, ?_⟩
    intro hc
    have hl : p = .federacija := (hc rfl).2.1
    rcases h with rfl | rfl <;> cases hl

/-- Witness: a citizen of the Federation, 30, living in Republika Srpska, with a foreign citizenship, no proceedings or
conviction, all dues paid and no military duty left. State čl. 21 lets the Federation's authority grant the release; FBiH
čl. 20 with Pravilnik čl. 69 st. 2 lets it grant only to those who live in the Federation. -/
theorem conflict : GenuineConflict mayRelease onlyUnderCl20 :=
  ⟨applicant .republikaSrpska, (collide_iff _).2 (Or.inl rfl), unsettled⟩

/-- The same for one who lives in the Brčko Distrikt. -/
theorem conflict_brcko : GenuineConflict mayRelease onlyUnderCl20 :=
  ⟨applicant .brckoDistrikt, (collide_iff _).2 (Or.inr rfl), unsettled⟩

/-- The reading not taken: čl. 20 only allows, and says nothing of those who live elsewhere. Two permissions never
clash. Pravilnik čl. 69 st. 2, which makes the ruling depend on whether čl. 20 is met, speaks against it. -/
theorem no_conflict_if_only_permission :
    ¬ GenuineConflict mayRelease
      { onlyUnderCl20 with deontic := .permission fun s r => r = .granted ∧ MeetsCl20 s } :=
  fun ⟨_, h, _⟩ => h.2.2

end BihLaw.Findings.Bih2328CrossCheck
