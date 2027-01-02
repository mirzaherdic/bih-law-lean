import BihLaw.Defeasible

/-!
# BIH-4054, cross-check (MH-3937)

Second formalization, made from the claim and the two laws alone (`docs/method/cross-check.md`).

RS Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela, čl. 13 st. 3, 4: every body must let the
Unit of the Ministry of the Interior see and get its documents, and may not refuse on the ground of secrecy. State Zakon o
zaštiti tajnih podataka čl. 10, 34 st. 1, 64 st. 1, 65: access to secret data only with a clearance of their level, and
another body gets them only with the written consent of the head of the body that classified them.

Added after the comparison with the first module: `no_clash_if_conditions_may_be_awaited`, its main objection, which this
module had not considered. The rest is as written blind.
-/

namespace BihLaw.Findings.Bih4054CrossCheck

/-- 'Stepeni tajnosti' (state law čl. 19) as numbers in rising order: INTERNO 1, POVJERLJIVO 2, TAJNO 3, VRLO TAJNO 4. -/
abbrev Level := Nat

/-- A request for a document in a financial investigation. -/
structure Request where
  /-- Made by the Unit ('Јединица', RS law čl. 6, 11 st. 3) in a financial investigation (čl. 9). -/
  byUnitInInvestigation : Bool
  /-- The holder is one of the bodies, companies or organizations of čl. 13 st. 3. -/
  holderListed : Bool
  /-- The holder is bound by the state law (čl. 2: 'državni i entitetski organi, … privredne i druge organizacije'). -/
  holderUnderStateLaw : Bool
  /-- Marked secret by an authorized person under the state law (čl. 4 tač. a, 13, 14). -/
  markedSecret : Bool
  level : Level
  /-- Marked in order to hide an offence or another illegality: then no secret at all (čl. 9). -/
  markedToHide : Bool
  /-- Received from another state or an international organization: governed by the agreement first (čl. 12). -/
  foreign : Bool
  /-- The highest level the clearance of the officers who would see it reaches; 0 = no clearance. -/
  clearance : Level
  /-- They are persons of čl. 5 (judges, prosecutors …), who need no clearance. -/
  exemptAllLevels : Bool
  /-- They are persons of čl. 6 (ministers, heads of listed bodies …), who need none up to POVJERLJIVO. -/
  exemptLower : Bool
  /-- 'pismene saglasnosti rukovodioca organa koji je odredio tajnost' (čl. 65). -/
  originatorConsents : Bool

/-- What the holder does. -/
inductive Answer where
  | handsOver
  | refuses
  deriving DecidableEq

def rsLaw : Source where
  jurisdiction := .rs
  rank := .law
  act := "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela"
  gazette := "Službeni glasnik Republike Srpske 65/18"
  article := "čl. 13 st. 3, 4"

def stateLaw (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o zaštiti tajnih podataka"
  gazette := "Službeni glasnik BiH 54/05, 12/09"
  article := article

/-- Čl. 13 st. 3: 'Министарства, републичке управе, … привредна друштва, те други органи и организације, дужни су да
Јединици омогуће увид, приступ и преузимање података …, као и увид и доставу евиденција, докумената, података и других
предмета.' St. 4: 'Увид и достава из става 3. овог члана не може се ускратити позивањем на обавезу чувања пословне,
службене, државне, односно војне тајне.' No exception, and no mention of a clearance. -/
def handOver : Norm Request Answer where
  source := rsLaw
  enacted := 20180724
  scope := fun s => s.byUnitInInvestigation = true ∧ s.holderListed = true
  deontic := .duty fun _ c => c = .handsOver

/-- Čl. 5 st. 1: 'Izuzetno od odredbi Zakona, pristup tajnim podacima svih stepena bez sigurnosne provjere, odnosno
izdavanja dozvole … imaju …' -/
def exemptPersons : Exception Request where
  source := stateLaw "čl. 5 st. 1"
  holds := fun s => s.exemptAllLevels = true ∧ s.originatorConsents = true

/-- Čl. 6 st. 1: 'Pristup tajnim podacima stepena INTERNO i POVJERLJIVO, bez sigurnosne provjere i dozvole, imaju …' -/
def exemptPersonsLower : Exception Request where
  source := stateLaw "čl. 6 st. 1"
  holds := fun s => s.exemptLower = true ∧ s.level ≤ 2 ∧ s.originatorConsents = true

/-- The data čl. 34 st. 1 and čl. 64 st. 1 speak of: marked under the state law, POVJERLJIVO or above (INTERNO is open to
everyone who works in a body, čl. 7), truly secret (čl. 9), of this country (čl. 12). -/
def SecretScope (s : Request) : Prop :=
  s.holderUnderStateLaw = true ∧ s.markedSecret = true ∧ 2 ≤ s.level ∧ s.markedToHide = false ∧ s.foreign = false

/-- Čl. 10: 'Pristup tajnim podacima moguć je samo uz uslove utvrđene Zakonom'; čl. 34 st. 1: 'Za pristup tajnim podacima
stepena: POVJERLJIVO, TAJNO i VRLO TAJNO izdaje se dozvola'; čl. 64 st. 1: 'Pravo pristupa tajnim podacima stepena
tajnosti određenog u dozvoli … imaju samo osobe koje su dobile dozvolu'; čl. 65: to other bodies 'samo na osnovu pismene
saglasnosti rukovodioca organa koji je odredio tajnost'. Both conditions are needed. Čl. 63 (one level above one's own for
a time) is open only to someone with a clearance, and so changes nothing for officers without any. -/
def restrictedAccess : Norm Request Answer where
  source := stateLaw "čl. 10, 34 st. 1, 64 st. 1, 65"
  enacted := 20050817
  scope := SecretScope
  exceptions := [exemptPersons, exemptPersonsLower]
  deontic := .duty fun s c => c = .handsOver → s.level ≤ s.clearance ∧ s.originatorConsents = true

/-- The Unit investigates a supplier's property and asks a republic administration for a contract on police equipment,
marked TAJNO by the head of another body. None of the Unit's officers has a clearance, none is a person of čl. 5 or 6, and
the head of the other body has not consented. -/
def witness : Request where
  byUnitInInvestigation := true
  holderListed := true
  holderUnderStateLaw := true
  markedSecret := true
  level := 3
  markedToHide := false
  foreign := false
  clearance := 0
  exemptAllLevels := false
  exemptLower := false
  originatorConsents := false

/-- The same with the originator's consent: only the clearance is missing. -/
def witnessConsent : Request := { witness with originatorConsents := true }

theorem restricted_applies (s : Request) (hs : SecretScope s) (h5 : s.exemptAllLevels = false)
    (h6 : s.exemptLower = false) : restrictedAccess.applies s := by
  refine ⟨hs, ?_⟩
  intro e he
  have : e = exemptPersons ∨ e = exemptPersonsLower := by simpa [restrictedAccess] using he
  rcases this with h | h <;> subst h <;> simp [exemptPersons, exemptPersonsLower, h5, h6]

/-- Wherever both laws govern and the officers have no sufficient clearance, the holder cannot keep both, with or without
the originator's consent. Čl. 87 st. 2 of the state law ('trenutno važeći propisi … u slučaju različitih rješenja,
primjenjivat će se odredbe ovoga zakona') speaks of the rules in force in 2005, not of a law of 2018, and does not settle
the pair. Neither does *specialis* or *posterior*: the legal orders differ. -/
theorem genuine_without_clearance (s : Request) (hr : handOver.scope s) (hs : SecretScope s)
    (h5 : s.exemptAllLevels = false) (h6 : s.exemptLower = false) (hc : s.clearance < s.level) :
    GenuineConflictAt handOver restrictedAccess s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hr, restricted_applies s hs h5 h6, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h1, h2⟩
  exact Nat.not_le_of_lt hc (h2 h1).1

/-- The witness: the entity law orders the contract to be handed over and bars secrecy as an answer; the state law, which
binds entity bodies (čl. 2), bars officers without a clearance from it. -/
theorem conflict : GenuineConflict handOver restrictedAccess :=
  ⟨witness, genuine_without_clearance witness ⟨rfl, rfl⟩ ⟨rfl, rfl, by decide, rfl, rfl⟩ rfl rfl (by decide)⟩

/-- The missing clearance is enough by itself. -/
theorem conflict_with_consent : GenuineConflict handOver restrictedAccess :=
  ⟨witnessConsent,
    genuine_without_clearance witnessConsent ⟨rfl, rfl⟩ ⟨rfl, rfl, by decide, rfl, rfl⟩ rfl rfl (by decide)⟩

/-! ## Controls -/

/-- Officers with a clearance of the level, and the originator's consent: handing over keeps both laws. -/
theorem no_clash_if_cleared (s : Request) (h : s.level ≤ s.clearance) (hc : s.originatorConsents = true) :
    ¬ Collide handOver restrictedAccess s :=
  fun hh => hh.2.2 .handsOver ⟨rfl, fun _ => ⟨h, hc⟩⟩

/-- The reading not taken: 'службене, државне, односно војне тајне' does not take in data secret under the state law. Then
čl. 13 leaves them out and nothing collides. Against it: those are the names the older rules gave to the same data, and
the state law itself turns them into its levels (čl. 86); st. 3 covers every document. -/
theorem no_collision_if_state_secrets_left_out (s : Request) (h : SecretScope s) :
    ¬ Collide { handOver with scope := fun s => handOver.scope s ∧ s.markedSecret = false } restrictedAccess s :=
  fun hc => Bool.noConfusion (h.2.1.symm.trans hc.1.1.2)

/-- The reading not taken (from the first module): čl. 13 st. 4 bars the objection that the document is secret, not the one
that this recipient has no clearance or the originator has not consented. Then the holder may wait and nothing collides.
Against it: st. 3 orders insight and delivery with no condition, and not handing a secret to a person without a clearance
is what the duty to keep it consists of, so whoever refuses for that reason relies on that duty. -/
theorem no_clash_if_conditions_may_be_awaited (s : Request) :
    ¬ Collide { handOver with deontic := .duty fun s c =>
      c = .refuses → s.markedSecret = true ∧ (s.clearance < s.level ∨ s.originatorConsents = false) }
      restrictedAccess s := by
  intro hh
  by_cases hl : s.level ≤ s.clearance
  · cases hc : s.originatorConsents with
    | true => exact hh.2.2 .handsOver ⟨fun h => Answer.noConfusion h, fun _ => ⟨hl, hc⟩⟩
    | false => exact hh.2.2 .refuses ⟨fun _ => ⟨hh.2.1.1.2.1, .inr hc⟩, fun h => Answer.noConfusion h⟩
  · exact hh.2.2 .refuses ⟨fun _ => ⟨hh.2.1.1.2.1, .inl (Nat.lt_of_not_le hl)⟩, fun h => Answer.noConfusion h⟩

end BihLaw.Findings.Bih4054CrossCheck
