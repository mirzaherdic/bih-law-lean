import BihLaw.Defeasible

/-!
# BIH-4163: individual plan that shows the state of health of a person in foster care: entered whole in the central register (FBiH Pravilnik 35/18 čl. 7 tač. 3 c) vs processing of health data is forbidden (state Zakon o zaštiti ličnih podataka čl. 11 st. 1)

Formalized in MH-3665. The result rests on three open terms and on the readings named below.

**The rulebook** (Službene novine Federacije BiH 35/18). Čl. 7: the record of persons in care is kept on a form 'u koji se upisuju sljedeći podaci: … 3. Individualni plan: a) Broj i datum individualnog plana; b) Broj i datum revizije individualnog plana;
c) Individualni plan.' Čl. 3 st. 1, 4: the Ministry keeps the register; the centre 'podatke o potencijalnim hraniteljima, hraniteljima i hranjenicima unosi u Bazu podataka'.

**The foster care law** (Službene novine Federacije BiH 19/17). Čl. 51 st. 1: the Ministry 'vodi centralni registar potencijalnih hranitelja i hranitelja u Federaciji, a koji sadrži i evidenciju o korisnicima hraniteljstva'; st. 2: on the basis of data sent
by the centre; st. 4: 'Sadržaj i način vođenja registra i evidencije iz stava (1) ovog člana propisuje federalni ministar'; st. 5: data are sorted by sex. The rulebook was made under st. 4.

**The data law** (Službeni glasnik BiH 12/25). Čl. 11 st. 1: 'obrada … podataka o zdravlju … je zabranjena'. Čl. 4 tač. s: a datum 'u vezi s fizičkim ili
mentalnim zdravljem fizičkog lica, uključujući pružanje zdravstvenih usluga, koji daje informacije o njegovom zdravstvenom stanju'. Čl. 4 tač. a to c: a datum on a person who can be identified; processing includes
'prikupljanje, evidentiranje … čuvanje'. Čl. 5 st. 1: processing by computer, or data in a filing system. Čl. 5 st. 3 (crime) does not fit a register of foster care.

**Is čl. 51 the law that čl. 11 st. 2 asks for?** Consent (a), vital interests (c), an organisation's own members (d), data the person made public (e), legal claims (f), public health (i), archives and statistics (j) do not fit the witness. Left are
* tač. b: necessary for duties and rights in 'socijalne zaštite, u mjeri u kojoj je to propisano zakonom … u skladu s posebnim zakonom kojim se propisuju odgovarajuće mjere zaštite';
* tač. g: necessary 'za potrebe značajnog javnog interesa, na osnovu zakona koji je proporcionalan legitimnom cilju … i osiguravaju primjerene i posebne mjere';
* tač. h: necessary for 'pružanja … socijalne zaštite … ili upravljanja sistemima i uslugama … socijalne zaštite na osnovu posebnog zakona', with st. 3: handled by, or under the responsibility of, a person bound to secrecy.
Čl. 51 is a law and orders this register, so the law is not simply missing. It does not name the individual plan, a special category of data or a safeguard; the duty of secrecy of čl. 36 st. 6 binds the carer. Whether a law that leaves the content to a
minister is enough, and whether the entry is necessary, no words decide and a body weighs: an `OpenTerm` for each point. The theorem supposes the answer is no for the witness; `no_collision_if_law_suffices` proves the other reading.
Tač. h is closest here: the register serves a service of social protection. Against it: čl. 51 st. 3 has the centre send the Ministry data on the decision and the contract, not the plan; čl. 2 tač. f, j and čl. 44 give the plan to the
centre, the person, the family and the carer; and its number and date are entered beside it.

**What the plan holds.** Čl. 44 st. 3: 'planirane ciljeve, aktivnosti, rokove i nosioce izvršenja aktivnosti'. It need not name an illness; one for a person in specialised care for 'teže zdravstveno stanje ili invaliditet' (čl. 10 st. 1) may. A plan that tells
nothing of health is outside the claim: `no_collision_if_nothing_on_health`.

**The whole plan.** Point c stands beside number and date, so it is read as the plan itself, with all it says. If the centre could leave out what tells of health, both norms could be kept: `no_collision_if_extract_suffices`.

**Dates.** The rulebook: in force on 17. 5. 2018. The data law: in force on 8. 3. 2025, applied after 210 days (čl. 120), from 5. 10. 2025. Čl. 116 st. 2 gives controllers who 'su započeli obrade' two years from its entry into force: an exception. The
witness is a person first entered in June 2026. If the register as a whole, kept since 2018, is the processing already begun, that person is covered too until 8. 3. 2027 (`no_collision_while_aligning`); after that day the conflict stands on either
view (`conflict_after_alignment`). Čl. 116 st. 1 tells lawmakers to align other laws and suspends nothing.

**Priority.** A bylaw of the Federation and a law of the state: two legal orders, two ranks, and no clause between them.
-/

namespace BihLaw.Findings.Bih4163

open BihLaw

/-- A person placed in foster care who has an individual plan. -/
structure Person where
  /-- the day of the entry, YYYYMMDD -/
  day : Nat
  /-- this processing began before the data law applied (data law čl. 116 st. 2) -/
  begunBefore : Bool
  /-- a person in foster care in the area of the centre (rulebook čl. 3 st. 4, čl. 7) -/
  inCare : Bool
  /-- the individual plan has been drawn up (foster care law čl. 44 st. 3) -/
  hasPlan : Bool
  /-- the plan tells of the person's state of health (data law čl. 4 tač. s) -/
  planShowsHealth : Bool
  /-- the register leads to the person (data law čl. 4 tač. a, b); it holds the name and the personal number -/
  identifiable : Bool
  /-- kept by computer or in a filing system (data law čl. 5 st. 1) -/
  automatedOrFiled : Bool
  /-- explicit consent to this processing (čl. 11 st. 2 tač. a) -/
  consents : Bool
  /-- necessary for vital interests of a person who cannot consent (tač. c) -/
  vitalInterest : Bool
  /-- a non-profit organisation processes data on its own members (tač. d) -/
  ownMembers : Bool
  /-- the person has manifestly made the datum public (tač. e) -/
  madePublic : Bool
  /-- necessary for a legal claim, or a court acts as a court (tač. f) -/
  claimOrCourt : Bool
  /-- necessary for public health (tač. i) -/
  publicHealth : Bool
  /-- necessary for archives, research or statistics under a law (tač. j) -/
  archiveOrStatistics : Bool
  deriving Repr

/-- What the centre enters. -/
structure Entry where
  /-- the individual plan -/
  plan : Bool
  /-- what the plan says of the state of health -/
  healthData : Bool
  deriving Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o centralnom registru u oblasti hraniteljstva u Federaciji Bosne i Hercegovine", gazette := "Službene novine Federacije BiH 35/18", article }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- `Holds`: this entry is necessary for duties or rights in social protection, and čl. 51 of the foster care law prescribes it with the safeguards tač. b asks for. -/
def socialProtectionLaw : OpenTerm Person :=
  { term := "neophodna radi izvršavanja obaveza i ostvarivanja posebnih prava … u oblasti … socijalne zaštite, u mjeri u kojoj je to propisano zakonom … u skladu s posebnim zakonom kojim se propisuju odgovarajuće mjere zaštite"
    source := dataLaw "čl. 11 st. 2 tač. b"
    decidedBy := "the Personal Data Protection Agency of BiH, under court review"
    why := "the law gives no measure for what is necessary or which safeguards suffice; čl. 51 of the foster care law orders the register and leaves its content to a rulebook" }

/-- `Holds`: this entry is necessary for a significant public interest, and čl. 51 is a law of the quality tač. g asks for. -/
def publicInterestLaw : OpenTerm Person :=
  { term := "neophodna za potrebe značajnog javnog interesa, na osnovu zakona koji je proporcionalan legitimnom cilju i kojim se poštuje suština prava na zaštitu ličnih podataka i osiguravaju primjerene i posebne mjere"
    source := dataLaw "čl. 11 st. 2 tač. g"
    decidedBy := "the Personal Data Protection Agency of BiH, under court review"
    why := "necessity, proportion and the sufficiency of safeguards are weighed case by case" }

/-- `Holds`: this entry is necessary for giving or running social protection on the basis of čl. 51, under the secrecy of st. 3. -/
def servicesLaw : OpenTerm Person :=
  { term := "neophodna za potrebe … pružanja zdravstvene ili socijalne zaštite ili tretmana ili upravljanja sistemima i uslugama zdravstvene ili socijalne zaštite na osnovu posebnog zakona … i uz uslove i mjere zaštite iz stava (3) ovog člana"
    source := dataLaw "čl. 11 st. 2 tač. h"
    decidedBy := "the Personal Data Protection Agency of BiH, under court review"
    why := "the law gives no measure for what running a service needs; the foster care law does not say who in the centre and the Ministry is bound to secrecy" }

/-- Rulebook čl. 7 tač. 3, with čl. 3 st. 4 (quoted above). Conditions: a person in care who has a plan. Compliant: the plan is entered with all it says. -/
def record : Norm Person Entry :=
  { source := rulebook "čl. 7 tač. 3; čl. 3 st. 4"
    enacted := 20180517
    scope := fun s => s.inCare = true ∧ s.hasPlan = true
    deontic := .duty fun s c => c.plan = true ∧ (s.planShowsHealth = true → c.healthData = true) }

/-- Data law čl. 116 st. 2 (quoted above). -/
def alignment : Exception Person :=
  { source := dataLaw "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.day ≤ 20270308 }

/-- The exceptions of čl. 11 st. 2, tač. a to j, and čl. 116 st. 2. -/
def exceptions : List (Exception Person) :=
  [ alignment,
    { source := dataLaw "čl. 11 st. 2 tač. a", holds := fun s => s.consents = true },
    { source := dataLaw "čl. 11 st. 2 tač. b", holds := socialProtectionLaw.Holds },
    { source := dataLaw "čl. 11 st. 2 tač. c", holds := fun s => s.vitalInterest = true },
    { source := dataLaw "čl. 11 st. 2 tač. d", holds := fun s => s.ownMembers = true },
    { source := dataLaw "čl. 11 st. 2 tač. e", holds := fun s => s.madePublic = true },
    { source := dataLaw "čl. 11 st. 2 tač. f", holds := fun s => s.claimOrCourt = true },
    { source := dataLaw "čl. 11 st. 2 tač. g", holds := publicInterestLaw.Holds },
    { source := dataLaw "čl. 11 st. 2 tač. h, st. 3", holds := servicesLaw.Holds },
    { source := dataLaw "čl. 11 st. 2 tač. i", holds := fun s => s.publicHealth = true },
    { source := dataLaw "čl. 11 st. 2 tač. j", holds := fun s => s.archiveOrStatistics = true } ]

/-- Data law čl. 11 st. 1 (quoted above). Conditions: the law is applied on that day; personal data, by computer or in a filing system. Compliant: no health data are entered. -/
def ban : Norm Person Entry :=
  { source := dataLaw "čl. 11 st. 1"
    enacted := 20250308
    scope := fun s => 20251005 ≤ s.day ∧ s.identifiable = true ∧ s.automatedOrFiled = true
    exceptions := exceptions
    deontic := .duty fun _ c => c.healthData = false }

def witness : Person :=
  { day := 20260601, begunBefore := false, inCare := true, hasPlan := true, planShowsHealth := true, identifiable := true, automatedOrFiled := true, consents := false, vitalInterest := false, ownMembers := false
    madePublic := false, claimOrCourt := false, publicHealth := false, archiveOrStatistics := false }

/-- The same person entered after the time for alignment, as part of a processing begun before October 2025. -/
def laterWitness : Person := { witness with day := 20270601, begunBefore := true }

theorem unsettled : ¬ Settled record ban ∧ ¬ Settled ban record :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- Wherever both norms apply and the plan tells of health, no entry honours both. -/
theorem genuine_of_applies (s : Person) (hr : record.scope s) (hp : s.planShowsHealth = true) (hb : ban.applies s) : GenuineConflictAt record ban s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hr, hb, fun _ h => Bool.noConfusion ((h.1.2 hp).symm.trans h.2)⟩, unsettled⟩

theorem ban_applies (hb : ¬ socialProtectionLaw.Holds witness) (hg : ¬ publicInterestLaw.Holds witness) (hh : ¬ servicesLaw.Holds witness) : ban.applies witness := by
  refine ⟨⟨by decide, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [ban, exceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact fun h => Bool.noConfusion h.1
  all_goals first
    | exact hb
    | exact hg
    | exact hh
    | exact fun h => Bool.noConfusion h

/-- The witness in words: in June 2026 a child with a serious illness is placed in specialised foster care. Its plan names the illness and the treatment and care it needs. Nobody has consented to an entry in the register. The
rulebook has the centre enter the plan itself; the data law forbids entering the health data, if čl. 51 of the foster care law is not a law of the kind tač. b, g and h ask for or the entry is not necessary. -/
theorem conflict (hb : ¬ socialProtectionLaw.Holds witness) (hg : ¬ publicInterestLaw.Holds witness) (hh : ¬ servicesLaw.Holds witness) : GenuineConflict record ban :=
  ⟨witness, genuine_of_applies witness ⟨rfl, rfl⟩ rfl (ban_applies hb hg hh)⟩

/-- After 8. 3. 2027 the conflict stands also if the whole register counts as a processing begun before the data law. -/
theorem conflict_after_alignment (hb : ¬ socialProtectionLaw.Holds laterWitness) (hg : ¬ publicInterestLaw.Holds laterWitness) (hh : ¬ servicesLaw.Holds laterWitness) : GenuineConflict record ban := by
  refine ⟨laterWitness, genuine_of_applies laterWitness ⟨rfl, rfl⟩ rfl ⟨⟨by decide, rfl, rfl⟩, ?_⟩⟩
  intro e he
  simp only [ban, exceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact fun h => absurd h.2 (by decide)
  all_goals first
    | exact hb
    | exact hg
    | exact hh
    | exact fun h => Bool.noConfusion h

/-! ## Controls -/

/-- The other reading of the main question: čl. 51 with the rulebook is such a law, for one of the three points, and the entry is necessary. Then nothing collides. -/
theorem no_collision_if_law_suffices (s : Person) (h : socialProtectionLaw.Holds s ∨ publicInterestLaw.Holds s ∨ servicesLaw.Holds s) : ¬ Collide record ban s := by
  refine not_collide_of_defeated_right ?_
  rcases h with h | h | h
  · exact ⟨{ source := dataLaw "čl. 11 st. 2 tač. b", holds := socialProtectionLaw.Holds }, by simp [ban, exceptions], h⟩
  · exact ⟨{ source := dataLaw "čl. 11 st. 2 tač. g", holds := publicInterestLaw.Holds }, by simp [ban, exceptions], h⟩
  · exact ⟨{ source := dataLaw "čl. 11 st. 2 tač. h, st. 3", holds := servicesLaw.Holds }, by simp [ban, exceptions], h⟩

/-- With explicit consent nothing collides. -/
theorem no_collision_if_consent (s : Person) (h : s.consents = true) : ¬ Collide record ban s :=
  not_collide_of_defeated_right ⟨{ source := dataLaw "čl. 11 st. 2 tač. a", holds := fun s => s.consents = true }, by simp [ban, exceptions], h⟩

/-- A processing begun before the data law has until 8. 3. 2027. -/
theorem no_collision_while_aligning (s : Person) (h : alignment.holds s) : ¬ Collide record ban s :=
  not_collide_of_defeated_right ⟨alignment, by simp [ban, exceptions], h⟩

/-- A plan that tells nothing of health can be entered under both norms. -/
theorem no_collision_if_nothing_on_health (s : Person) (h : s.planShowsHealth = false) : ¬ Collide record ban s :=
  fun hc => hc.2.2 { plan := true, healthData := false } ⟨⟨rfl, fun h' => Bool.noConfusion (h.symm.trans h')⟩, rfl⟩

/-- The reading not taken: the plan may be entered without what it says of health. -/
def recordExtract : Norm Person Entry := { record with deontic := .duty fun _ c => c.plan = true }

/-- On that reading nothing collides. -/
theorem no_collision_if_extract_suffices (s : Person) : ¬ Collide recordExtract ban s :=
  fun hc => hc.2.2 { plan := true, healthData := false } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih4163
