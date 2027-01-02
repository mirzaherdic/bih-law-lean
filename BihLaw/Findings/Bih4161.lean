import BihLaw.Defeasible

/-!
# BIH-4161: nationality of a person in foster care: entered in the central register (FBiH Pravilnik 35/18 čl. 7 tač. 2 h) vs processing data that reveal ethnic origin is forbidden (state Zakon o zaštiti ličnih podataka čl. 11 st. 1)

Formalized in MH-3665. The result rests on three open terms and on the readings named below.

**The rulebook** (Službene novine Federacije BiH 35/18). Čl. 7: the record of persons in care is kept on a form 'u koji se upisuju sljedeći podaci: … 2. Podaci o hranjeniku: a) Ime i prezime; … f) JMB; … h) Nacionalnost; i) Državljanstvo'. Čl. 3 st. 1, 4:
the Ministry keeps the register; the centre 'podatke o potencijalnim hraniteljima, hraniteljima i hranjenicima unosi u Bazu podataka'. No condition on consent.

**The foster care law** (Službene novine Federacije BiH 19/17). Čl. 51 st. 1: the Ministry 'vodi centralni registar potencijalnih hranitelja i hranitelja u Federaciji, a koji sadrži i evidenciju o korisnicima hraniteljstva'; st. 2: on the basis of data sent
by the centre; st. 4: 'Sadržaj i način vođenja registra i evidencije iz stava (1) ovog člana propisuje federalni ministar'; st. 5: data are sorted by sex. The rulebook was made under st. 4.

**The data law** (Službeni glasnik BiH 12/25). Čl. 11 st. 1: 'Obrada ličnih podataka koji otkrivaju rasno ili etničko porijeklo … je zabranjena.' Čl. 4 tač. a to c: a datum on a person who can be identified; processing includes
'prikupljanje, evidentiranje … čuvanje'. Čl. 5 st. 1: processing by computer, or data in a filing system. Čl. 5 st. 3 (crime) does not fit a register of foster care.

**Is čl. 51 the law that čl. 11 st. 2 asks for?** Consent (a), vital interests (c), an organisation's own members (d), data the person made public (e), legal claims (f), public health (i), archives and statistics (j) do not fit the witness. Left are
* tač. b: necessary for duties and rights in 'socijalne zaštite, u mjeri u kojoj je to propisano zakonom … u skladu s posebnim zakonom kojim se propisuju odgovarajuće mjere zaštite';
* tač. g: necessary 'za potrebe značajnog javnog interesa, na osnovu zakona koji je proporcionalan legitimnom cilju … i osiguravaju primjerene i posebne mjere';
* tač. h: necessary for 'pružanja … socijalne zaštite … ili upravljanja sistemima i uslugama … socijalne zaštite na osnovu posebnog zakona', with st. 3: handled by, or under the responsibility of, a person bound to secrecy.
Čl. 51 is a law and orders this register, so the law is not simply missing. It does not name nationality, a special category of data or a safeguard; the duty of secrecy of čl. 36 st. 6 binds the carer. Whether a law that leaves the content to a
minister is enough, and whether the entry is necessary, no words decide and a body weighs: an `OpenTerm` for each point. The theorem supposes the answer is no for the witness; `no_collision_if_law_suffices` proves the other reading.
Here the law gives a reason to know the datum, unlike for carers (BIH-4160): the person in care has the right 'živjeti i praktikovati običaje u skladu sa svojim porijeklom, kulturom, nacionalnom i vjerskom pripadnošću' (čl. 47 st. 1 tač. g, st. 2 tač. e).
That speaks for the centre's own file; the law does not say that the Ministry's register needs it. So the other reading is stronger here.

**'Nacionalnost'** is read as belonging to a people: the next item of the same list is 'Državljanstvo', and the foster care law čl. 47 speaks of 'nacionalnom i vjerskom pripadnošću'. Other reading: `no_collision_if_citizenship`.

**May the field stay empty?** The form is one 'u koji se upisuju sljedeći podaci', with no word on the person's wish. A duty to record reaches a nationality the centre knows (`nationalityKnown`). If the entry were left to the person's wish, nothing would
collide: `no_collision_if_left_to_wish`.

**Dates.** The rulebook: in force on 17. 5. 2018. The data law: in force on 8. 3. 2025, applied after 210 days (čl. 120), from 5. 10. 2025. Čl. 116 st. 2 gives controllers who 'su započeli obrade' two years from its entry into force: an exception. The
witness is a person first entered in June 2026. If the register as a whole, kept since 2018, is the processing already begun, that person is covered too until 8. 3. 2027 (`no_collision_while_aligning`); after that day the conflict stands on either
view (`conflict_after_alignment`). Čl. 116 st. 1 tells lawmakers to align other laws and suspends nothing.

**Priority.** A bylaw of the Federation and a law of the state: two legal orders, two ranks, and no clause between them.
-/

namespace BihLaw.Findings.Bih4161

open BihLaw

/-- A child or adult placed in foster care. -/
structure Person where
  /-- the day of the entry, YYYYMMDD -/
  day : Nat
  /-- this processing began before the data law applied (data law čl. 116 st. 2) -/
  begunBefore : Bool
  /-- a person in foster care in the area of the centre (rulebook čl. 3 st. 4, čl. 7) -/
  inCare : Bool
  /-- the centre knows the nationality -/
  nationalityKnown : Bool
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

/-- Whether the entry states the person's nationality. -/
abbrev Entry := Bool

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

/-- Rulebook čl. 7 tač. 2, with čl. 3 st. 4 (quoted above). Conditions: a person in foster care in the centre's area, whose nationality the centre knows. -/
def record : Norm Person Entry :=
  { source := rulebook "čl. 7 tač. 2; čl. 3 st. 4"
    enacted := 20180517
    scope := fun s => s.inCare = true ∧ s.nationalityKnown = true
    deontic := .duty fun _ c => c = true }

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

/-- Data law čl. 11 st. 1 (quoted above). Conditions: the law is applied on that day; personal data, by computer or in a filing system. `ethnic`: whether 'nacionalnost' reveals ethnic origin; only then does the ban reach the entry. -/
def ban (ethnic : Prop) : Norm Person Entry :=
  { source := dataLaw "čl. 11 st. 1"
    enacted := 20250308
    scope := fun s => 20251005 ≤ s.day ∧ s.identifiable = true ∧ s.automatedOrFiled = true
    exceptions := exceptions
    deontic := .duty fun _ c => ethnic → c = false }

def witness : Person :=
  { day := 20260601, begunBefore := false, inCare := true, nationalityKnown := true, identifiable := true, automatedOrFiled := true, consents := false, vitalInterest := false, ownMembers := false
    madePublic := false, claimOrCourt := false, publicHealth := false, archiveOrStatistics := false }

/-- The same person entered after the time for alignment, as part of a processing begun before October 2025. -/
def laterWitness : Person := { witness with day := 20270601, begunBefore := true }

theorem unsettled (e : Prop) : ¬ Settled record (ban e) ∧ ¬ Settled (ban e) record :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- Wherever both norms apply, no entry honours both. -/
theorem genuine_of_applies (s : Person) (hr : record.scope s) (hb : (ban True).applies s) : GenuineConflictAt record (ban True) s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hr, hb, fun _ h => Bool.noConfusion (h.1.symm.trans (h.2 trivial))⟩, unsettled True⟩

theorem ban_applies (hb : ¬ socialProtectionLaw.Holds witness) (hg : ¬ publicInterestLaw.Holds witness) (hh : ¬ servicesLaw.Holds witness) : (ban True).applies witness := by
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

/-- The witness in words: in June 2026 a child is placed with a foster family. The centre's file shows to which people the child belongs; neither the child nor its guardian agrees that this is recorded in the register. The
rulebook has the centre enter it; the data law forbids it, if čl. 51 of the foster care law is not a law of the kind tač. b, g and h ask for or the entry is not necessary. -/
theorem conflict (hb : ¬ socialProtectionLaw.Holds witness) (hg : ¬ publicInterestLaw.Holds witness) (hh : ¬ servicesLaw.Holds witness) : GenuineConflict record (ban True) :=
  ⟨witness, genuine_of_applies witness ⟨rfl, rfl⟩ (ban_applies hb hg hh)⟩

/-- After 8. 3. 2027 the conflict stands also if the whole register counts as a processing begun before the data law. -/
theorem conflict_after_alignment (hb : ¬ socialProtectionLaw.Holds laterWitness) (hg : ¬ publicInterestLaw.Holds laterWitness) (hh : ¬ servicesLaw.Holds laterWitness) : GenuineConflict record (ban True) := by
  refine ⟨laterWitness, genuine_of_applies laterWitness ⟨rfl, rfl⟩ ⟨⟨by decide, rfl, rfl⟩, ?_⟩⟩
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
theorem no_collision_if_law_suffices (e : Prop) (s : Person) (h : socialProtectionLaw.Holds s ∨ publicInterestLaw.Holds s ∨ servicesLaw.Holds s) : ¬ Collide record (ban e) s := by
  refine not_collide_of_defeated_right ?_
  rcases h with h | h | h
  · exact ⟨{ source := dataLaw "čl. 11 st. 2 tač. b", holds := socialProtectionLaw.Holds }, by simp [ban, exceptions], h⟩
  · exact ⟨{ source := dataLaw "čl. 11 st. 2 tač. g", holds := publicInterestLaw.Holds }, by simp [ban, exceptions], h⟩
  · exact ⟨{ source := dataLaw "čl. 11 st. 2 tač. h, st. 3", holds := servicesLaw.Holds }, by simp [ban, exceptions], h⟩

/-- With explicit consent nothing collides. -/
theorem no_collision_if_consent (e : Prop) (s : Person) (h : s.consents = true) : ¬ Collide record (ban e) s :=
  not_collide_of_defeated_right ⟨{ source := dataLaw "čl. 11 st. 2 tač. a", holds := fun s => s.consents = true }, by simp [ban, exceptions], h⟩

/-- A processing begun before the data law has until 8. 3. 2027. -/
theorem no_collision_while_aligning (e : Prop) (s : Person) (h : alignment.holds s) : ¬ Collide record (ban e) s :=
  not_collide_of_defeated_right ⟨alignment, by simp [ban, exceptions], h⟩

/-- If 'nacionalnost' meant citizenship, it would reveal no ethnic origin and nothing would collide. -/
theorem no_collision_if_citizenship (s : Person) : ¬ Collide record (ban False) s :=
  fun hc => hc.2.2 true ⟨rfl, fun h => h.elim⟩

/-- The reading not taken: the entry is made only if the person explicitly agrees. -/
def recordIfWished : Norm Person Entry := { record with scope := fun s => record.scope s ∧ s.consents = true }

/-- On that reading nothing collides. -/
theorem no_collision_if_left_to_wish (e : Prop) (s : Person) : ¬ Collide recordIfWished (ban e) s :=
  fun hc => hc.2.1.2 { source := dataLaw "čl. 11 st. 2 tač. a", holds := fun s => s.consents = true } (by simp [ban, exceptions]) hc.1.1.2

end BihLaw.Findings.Bih4161
