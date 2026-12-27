import BihLaw.Defeasible

/-!
# BIH-3878: an unpaid fine for a misdemeanour under a law of BiH, tried in Republika Srpska: replaced by prison of up to 60 days (RS Zakon o prekršajima čl. 235) vs deprivation of liberty of at most 15 days, never for a person who cannot pay (state Zakon o prekršajima čl. 43)

Formalized in MH-2597.

**The RS law**, čl. 235:
* st. 1: 'Kažnjenom koji ne plati novčanu kaznu u utvrđenom roku, koja nije naplaćena prinudnim putem u smislu člana 231. ovog zakona, ta novčana kazna se bez odgađanja, a po isteku roka od tri godine, računajući od dana kada su prekršajni
  nalog ili rješenje o prekršaju postali konačni, odnosno pravosnažni, zamjenjuje kaznom zatvora.'
* st. 2: the court does so of its own motion for a fine it imposed; for a fine imposed by an order 'po pismenom prijedlogu ovlašćenog organa'.
* st. 3: 'za svakih početih 50 KM određuje jedan dan zatvora, s tim što u tom slučaju kazna zatvora ne može biti kraća od jednog dana, ni duža od 60 dana'.
* st. 6: at once for a person without residence. Čl. 42 st. 4: no replacement for a pregnant woman (after three months) or a mother of a child under one, an exception.
* čl. 7 st. 1: 'Ovaj zakon važi na teritoriji Republike Srpske ako su prekršaji propisani zakonima i drugim propisima Bosne i Hercegovine, Republike Srpske, gradova i opština' (also čl. 109). Nothing in it asks whether the person could pay.

**The state law.** Čl. 1: it lays down 'nadležnost i postupanje sudova u Federaciji Bosne i Hercegovine, Republici Srpskoj i Brčko Distriktu' for misdemeanours under laws of BiH.
* čl. 43 st. 1: whoever does not pay 'bit će prinuđen na plaćanje određivanjem lišavanja slobode'; it names the tax administration of Republika Srpska among those who may propose it, so it speaks to the courts there.
* čl. 43 st. 2: 'Sud može odrediti lišavanje slobode do 15 dana. Vrijeme za koje je kažnjeni lišen slobode neće uticati na plaćanje iznosa koji duguje.'
* čl. 43 st. 3: 'Lišavanje slobode po odredbama ovog člana ne može biti određeno kažnjenom koji može dokazati da nije u mogućnosti platiti novčanu kaznu.'
* čl. 18, in Chapter II: the sanctions are a fine, a suspended sentence, a reprimand and protective measures (st. 1), no prison; among the measures that may follow is 'lišavanje slobode radi naplate novčane kazne' (st. 2 tač. d).

**Does the state law hand the matter to the RS law?** (`Reach`) Čl. 8 st. 1: the courts 'primjenjuju odgovarajući zakon o prekršajima koji je u primjeni u … Republici Srpskoj'. St. 2: that law applies to 'sva opća materijalnopravna pitanja …, koja
nisu propisana Poglavljem II ovog Zakona'. Which sanctions exist, and that liberty is taken to collect a fine, *is* laid down in Chapter II (čl. 18). So the reference does not bring in another sanction or another measure for not paying. If st. 1
were read to cover it, čl. 43 and čl. 18 st. 2 tač. d would have no use in Republika Srpska, though čl. 43 st. 1 names it. An inference: the other reading is `no_conflict_if_referred`.

**Is the state rule a limit on every deprivation of liberty for an unpaid fine?** (`Limit`) St. 3 says 'po odredbama ovog člana'. Read alone, it could leave prison under another law untouched (`no_conflict_if_own_measure_only`). Read with čl. 18, which has no
prison and names this one measure, it cannot. An inference too.

**Left out of the model.** Čl. 43 st. 1 also asks that the court find it 'jedini razuman i efikasan način': a further condition for ordering it at all, which the limits do not need. RS čl. 235 st. 4 (at most 90 days together with a prison sentence):
the witness has a fine alone, and state misdemeanours know no prison. Payment after the decision ends the prison in both laws.

**Priority.** Two legal orders, so neither *specialis* nor *posterior* orders the pair, and the two misdemeanour laws have no clause on each other but čl. 8, read above.
-/

namespace BihLaw.Findings.Bih3878

/-- A fine that a natural person has not paid, before a court in Republika Srpska. No prison sentence was imposed beside it. -/
structure UnpaidFine where
  /-- the misdemeanour is laid down by a law or other regulation of BiH (else by one of Republika Srpska, a city or a municipality) -/
  stateMisdemeanour : Bool
  /-- the amount not paid, in KM -/
  unpaidKM : Nat
  /-- full years since the order or decision became final -/
  yearsFinal : Nat
  /-- forced collection under RS čl. 231 brought nothing -/
  notCollected : Bool
  /-- the fine was imposed by a court decision, or the body that issued the order has proposed the replacement (RS čl. 235 st. 2) -/
  courtFineOrProposed : Bool
  /-- no residence or permanent stay in Republika Srpska or BiH (RS čl. 235 st. 6) -/
  noResidence : Bool
  /-- pregnant after three months, or a mother within the time of RS čl. 42 st. 4 -/
  pregnantOrMother : Bool
  /-- the person can prove that they are not able to pay -/
  provesCannotPay : Bool
  deriving Repr

/-- Days of deprivation of liberty the court orders because the fine was not paid (0: none), of either kind. -/
structure Order where
  prisonInPlaceOfFine : Nat
  detentionToCollect : Nat
  deriving Repr

def Order.total (c : Order) : Nat := c.prisonInPlaceOfFine + c.detentionToCollect

/-- What the limits of state čl. 43 st. 2 and 3 cover. -/
inductive Limit where
  | everyLossOfLiberty
  | ownMeasureOnly
  deriving Repr, DecidableEq

/-- Whether the reference of state čl. 8 st. 1 to the entity law covers what follows from not paying. -/
inductive Reach where
  | notNonPayment
  | alsoNonPayment
  deriving Repr, DecidableEq

/-- RS čl. 235 st. 3: one day for each 50 KM begun, at least one and at most 60. -/
def replacementDays (km : Nat) : Nat := max 1 (min 60 ((km + 49) / 50))

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article }

/-- RS čl. 42 st. 4: 'niti se novčana kazna može zamijeniti kaznom zatvora'. -/
def motherhood : Exception UnpaidFine :=
  { source := rsSource "čl. 42 st. 4", holds := fun s => s.pregnantOrMother = true }

/-- RS čl. 235 st. 1 to 3 and 6 with čl. 7 st. 1. Conditions: a fine still unpaid and not collected by force, three years after it became final (at once without residence), imposed by the court or with a proposal of the issuing body. It covers misdemeanours
under laws of BiH and of Republika Srpska alike. Compliant: prison in place of the fine for the days of st. 3. -/
def replacement : Norm UnpaidFine Order :=
  { source := rsSource "čl. 235 st. 1, 3"
    enacted := 20140726
    scope := fun s => 0 < s.unpaidKM ∧ s.notCollected = true ∧ s.courtFineOrProposed = true ∧
      (3 ≤ s.yearsFinal ∨ s.noResidence = true)
    exceptions := [motherhood]
    deontic := .duty fun s c => c.prisonInPlaceOfFine = replacementDays s.unpaidKM }

/-- State čl. 8 st. 1 on the reading that it hands non-payment to the RS law: every case here is before a court in Republika Srpska. -/
def referral (r : Reach) : Exception UnpaidFine :=
  { source := stateSource "čl. 8 st. 1", holds := fun _ => r = .alsoNonPayment }

/-- The days a limit counts. -/
def counted : Limit → Order → Nat
  | .everyLossOfLiberty, c => c.total
  | .ownMeasureOnly, c => c.detentionToCollect

/-- State čl. 43 st. 2 and 3, with čl. 18 st. 2 tač. d. Conditions: an unpaid fine for a misdemeanour under a law or other regulation of BiH. Compliant: at most 15 days, and none for a person who can prove that they cannot pay. -/
def limit (l : Limit) (r : Reach) : Norm UnpaidFine Order :=
  { source := stateSource "čl. 43 st. 2, 3"
    enacted := 20070612
    scope := fun s => s.stateMisdemeanour = true ∧ 0 < s.unpaidKM
    exceptions := [referral r]
    deontic := .duty fun s c => counted l c ≤ 15 ∧ (s.provesCannotPay = true → counted l c = 0) }

theorem replacement_applies {s : UnpaidFine} (h : replacement.scope s) (hm : s.pregnantOrMother = false) :
    replacement.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [replacement, List.mem_singleton] at he
  subst he
  simp [motherhood, hm]

theorem limit_applies (l : Limit) {s : UnpaidFine} (h : (limit l .notNonPayment).scope s) :
    (limit l .notNonPayment).applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [limit, List.mem_singleton] at he
  subst he
  simp [referral]

theorem unsettled (l : Limit) (r : Reach) :
    ¬ Settled replacement (limit l r) ∧ ¬ Settled (limit l r) replacement :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- A fine of 3.000 KM under a law of BiH, imposed by the court, three years final, not collected; the person has residence and can prove that they cannot pay. -/
def witness : UnpaidFine := ⟨true, 3000, 3, true, true, false, false, true⟩

/-- The same person, able to pay. -/
def witnessAble : UnpaidFine := { witness with provesCannotPay := false }

/-- The witness in words: a court in Republika Srpska fined a person 3.000 KM under a law of BiH. Three years after the decision became final nothing could be collected, because the person has no means, which they can prove. The RS law has the court replace
the fine with 60 days of prison; under the state law it may not take their liberty for the unpaid fine at all. -/
theorem conflict : GenuineConflict replacement (limit .everyLossOfLiberty .notNonPayment) := by
  refine ⟨witness, ⟨replacement_applies (by simp [replacement, witness]) rfl, limit_applies _ (by simp [limit, witness]), ?_⟩, unsettled _ _⟩
  intro c ⟨h1, h2⟩
  have h3 : counted .everyLossOfLiberty c ≤ 15 := h2.1
  have h4 : c.prisonInPlaceOfFine = 60 := h1
  simp only [counted, Order.total] at h3
  omega

/-- For a person able to pay the norms collide too: 60 days against at most 15. -/
theorem conflict_able_to_pay :
    GenuineConflictAt replacement (limit .everyLossOfLiberty .notNonPayment) witnessAble := by
  refine ⟨⟨replacement_applies (by simp [replacement, witness, witnessAble]) rfl, limit_applies _ (by simp [limit, witness, witnessAble]), ?_⟩, unsettled _ _⟩
  intro c ⟨h1, h2⟩
  have h3 : counted .everyLossOfLiberty c ≤ 15 := h2.1
  have h4 : c.prisonInPlaceOfFine = 60 := h1
  simp only [counted, Order.total] at h3
  omega

/-- For a person who cannot pay they collide whatever the amount: the RS law asks for one day at least. -/
theorem collide_cannot_pay (s : UnpaidFine) (hr : replacement.applies s) (hs : s.stateMisdemeanour = true)
    (hp : s.provesCannotPay = true) : Collide replacement (limit .everyLossOfLiberty .notNonPayment) s := by
  refine ⟨hr, limit_applies _ ⟨hs, hr.1.1⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h3 : counted .everyLossOfLiberty c = 0 := h2.2 hp
  have h4 : c.prisonInPlaceOfFine = replacementDays s.unpaidKM := h1
  simp only [counted, Order.total] at h3
  have h5 : 1 ≤ replacementDays s.unpaidKM := Nat.le_max_left _ _
  omega

/-! ## Controls -/

/-- If čl. 8 st. 1 hands non-payment to the RS law, čl. 43 gives way and nothing collides. -/
theorem no_conflict_if_referred (l : Limit) : ¬ GenuineConflict replacement (limit l .alsoNonPayment) :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨referral .alsoNonPayment, by simp [limit], rfl⟩) h

/-- If čl. 43 limits only the detention it lays down itself, the court can order the prison of the RS law and no such detention. -/
theorem no_conflict_if_own_measure_only (r : Reach) : ¬ GenuineConflict replacement (limit .ownMeasureOnly r) := by
  intro ⟨s, h, _⟩
  exact h.2.2 ⟨replacementDays s.unpaidKM, 0⟩ ⟨rfl, Nat.zero_le _, fun _ => rfl⟩

/-- A misdemeanour under a law of Republika Srpska is not the state law's matter. -/
theorem no_collision_if_entity_misdemeanour (l : Limit) (r : Reach) (s : UnpaidFine) (h : s.stateMisdemeanour = false) :
    ¬ Collide replacement (limit l r) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.1)

/-- Up to 750 KM and with a person able to pay, the days fit under the state limit. -/
theorem no_clash_if_small_and_able (s : UnpaidFine) (r : Reach) (hk : s.unpaidKM ≤ 750) (hp : s.provesCannotPay = false) :
    ¬ Collide replacement (limit .everyLossOfLiberty r) s := by
  intro h
  refine h.2.2 ⟨replacementDays s.unpaidKM, 0⟩ ⟨rfl, ?_, fun hq => Bool.noConfusion (hp.symm.trans hq)⟩
  show replacementDays s.unpaidKM + 0 ≤ 15
  have h1 : (s.unpaidKM + 49) / 50 ≤ 15 := by omega
  have h2 : replacementDays s.unpaidKM ≤ 15 :=
    Nat.max_le.2 ⟨by decide, Nat.le_trans (Nat.min_le_right _ _) h1⟩
  omega

end BihLaw.Findings.Bih3878
