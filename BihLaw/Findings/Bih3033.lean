import BihLaw.Defeasible

/-!
# BIH-3033: fingerprints of the holder in the register of driving licences: recorded (state Pravilnik o sadržaju i načinu vođenja evidencija čl. 27 tač. d) vs biometric data to identify a person forbidden without a law or consent (state Zakon o zaštiti ličnih podataka čl. 11 st. 1, 57a st. 1)

Formalized in MH-2690.

**The rulebook** (55/15, Council of Ministers) čl. 27: 'Evidencija vozačkih dozvola sadrži sljedeće podatke u svakom pojedinačnom zapisu: … d) podaci o otiscima prstiju (jpg, wsq, do 200Kb)'. No condition. Čl. 26: the register serves, among others, 'Nadzor nad
izdavanjem vozačkih dozvola i sprječavanje izdavanja dvostrukih vozačkih dozvola' and 'Dokazivanje valjanosti vozačke dozvole': a print serves these only by telling one person from another.

**The data protection law** (12/25) čl. 11 st. 1: 'obrada … biometrijskih podataka u svrhu jedinstvene identifikacije lica … je zabranjena'; čl. 4 tač. r names 'daktiloskopski podaci', tač. c counts recording and keeping as processing.
* Exceptions, čl. 11 st. 2: explicit consent (tač. a); vital interests of a person who cannot consent (tač. c); an important public interest 'na osnovu zakona koji je proporcionalan legitimnom cilju' and has 'primjerene i posebne mjere' of protection (tač. g). The
  others (labour and social security law, associations, published data, legal claims, medicine, public health, archives) do not fit a register of licences. Čl. 5 st. 3: Part Two does not reach a competent authority acting against crime; help in
  investigations is one purpose of the register (čl. 26 tač. f), but the entry is made for every driver.
* Čl. 57a st. 1 also asks for a law, or for need to protect persons, property or secrets or to identify users of services (then st. 2 wants explicit consent). It adds conditions (čl. 11 st. 4) and lifts no ban of čl. 11.

**Is there a law?** For the identity card and the passport a law names the prints (identity card law čl. 6, travel documents law čl. 19c). The law on road traffic safety, which governs driving licences, does not; its čl. 10 st. 3, 187 st. 3 and 252a leave the content
of the registers to bylaws. The law on the Agency has the register of driving licences (čl. 8 st. 3 tač. e, 20 st. 1 tač. e) and lets the Council of Ministers define the 'sadržaj evidencije' (čl. 21 tač. b) and 'posebne procedure razmjene i zaštite biometrijskih i
drugih ličnih podataka' (tač. g). Taken here: these powers are no law of tač. g, for they do not say that prints of drivers are kept, nor why, and hold no safeguards themselves. That is a reading and the main objection:
`no_collision_if_delegation_suffices`.

**Dates.** The law applies from 5. 10. 2025 (čl. 120). Čl. 116 st. 1 speaks to lawmakers and names laws. St. 2 gives until 8. 3. 2027 for processing already begun: `alignment`, an exception.

**Priority.** A bylaw against a law of the same legal order: *superior* decides and does not reconcile.
-/

namespace BihLaw.Findings.Bih3033

open BihLaw

/-- The record of a driver in the central register of driving licences. -/
structure Driver where
  /-- the day of the entry, YYYYMMDD -/
  day : Nat
  /-- this processing had begun before the law applied (čl. 116 st. 2) -/
  begunBefore : Bool
  /-- a driving licence is issued to the person -/
  licensed : Bool
  /-- the prints are kept to tell the person from others (rulebook čl. 26) -/
  toIdentify : Bool
  /-- explicit consent to the keeping of the prints -/
  consents : Bool
  /-- vital interests are at stake and the person cannot consent -/
  vitalInterest : Bool
  /-- a law, other than by the powers named above, provides for it with safeguards for an important public interest (čl. 11 st. 2 tač. g) -/
  lawWithSafeguards : Bool
  /-- processing by a competent authority to prevent or prosecute crime (čl. 5 st. 3) -/
  crimePurpose : Bool
  deriving Repr

/-- What the record holds. -/
inductive Content where
  | withPrints
  | withoutPrints
  deriving DecidableEq, Repr

def rulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o sadržaju i načinu vođenja evidencija", gazette := "Službeni glasnik BiH 55/15"
    article := "čl. 27 tač. d" }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- Rulebook čl. 27 tač. d (quoted above): the record of every licence has the prints. -/
def recordPrints : Norm Driver Content :=
  { source := rulebook
    enacted := 20150721
    scope := fun d => d.licensed = true
    deontic := .duty fun _ c => c = .withPrints }

def alignment : Exception Driver :=
  { source := dataLaw "čl. 116 st. 2", holds := fun d => d.begunBefore = true ∧ d.day ≤ 20270308 }

/-- `delegation`: whether the law on the Agency, by the powers of čl. 21 tač. b and g, is a law of čl. 11 st. 2 tač. g for this register. -/
def exceptions (delegation : Prop) : List (Exception Driver) :=
  [alignment,
   { source := dataLaw "čl. 11 st. 2 tač. g", holds := fun d => d.lawWithSafeguards = true ∨ delegation },
   { source := dataLaw "čl. 11 st. 2 tač. a", holds := fun d => d.consents = true },
   { source := dataLaw "čl. 11 st. 2 tač. c", holds := fun d => d.vitalInterest = true },
   { source := dataLaw "čl. 5 st. 3", holds := fun d => d.crimePurpose = true }]

/-- Data protection law čl. 11 st. 1 (quoted above). Conditions: the law applies, and the purpose is to identify the person. -/
def banUnless (delegation : Prop) : Norm Driver Content :=
  { source := dataLaw "čl. 11 st. 1"
    enacted := 20250308
    scope := fun d => 20251005 ≤ d.day ∧ d.toIdentify = true
    exceptions := exceptions delegation
    deontic := .duty fun _ c => c ≠ .withPrints }

/-- The ban on the reading taken. -/
def noBiometrics : Norm Driver Content := banUnless False

def witness : Driver :=
  { day := 20260601, begunBefore := false, licensed := true, toIdentify := true, consents := false, vitalInterest := false, lawWithSafeguards := false
    crimePurpose := false }

theorem collide_of (d : Driver) (hl : d.licensed = true) (hd : 20251005 ≤ d.day) (hi : d.toIdentify = true) (ha : ¬ alignment.holds d) (hc : d.consents = false)
    (hv : d.vitalInterest = false) (hs : d.lawWithSafeguards = false) (hp : d.crimePurpose = false) : Collide recordPrints noBiometrics d := by
  refine ⟨Norm.applies_of_no_exceptions rfl hl, ⟨⟨hd, hi⟩, ?_⟩, fun _ h => h.2 h.1⟩
  intro e he
  simp only [noBiometrics, banUnless, exceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · exact ha
  all_goals simp [hc, hv, hs, hp]

theorem unsettled : ¬ Settled recordPrints noBiometrics ∧ ¬ Settled noBiometrics recordPrints :=
  unsettled_of_rank_ne (by simp [recordPrints, noBiometrics, banUnless, rulebook, dataLaw]) (fun h => h) (fun h => h)

/-- The witness in words: in June 2026 a person gets their first driving licence and has not agreed to have fingerprints kept. The rulebook wants the prints in the record of the licence; the law forbids keeping them to identify the person,
since no law provides for it. -/
theorem conflict : GenuineConflict recordPrints noBiometrics :=
  ⟨witness, collide_of _ rfl (by decide) rfl (by simp [alignment, witness]) rfl rfl rfl rfl, unsettled⟩

/-- After 8. 3. 2027 it does not matter when the record was opened. -/
theorem conflict_after_alignment (d : Driver) (hl : d.licensed = true) (hd : 20270308 < d.day) (hi : d.toIdentify = true) (hc : d.consents = false)
    (hv : d.vitalInterest = false) (hs : d.lawWithSafeguards = false) (hp : d.crimePurpose = false) : GenuineConflictAt recordPrints noBiometrics d :=
  ⟨collide_of d hl (by omega) hi (fun h => by have := h.2; omega) hc hv hs hp, unsettled⟩

/-! ## Controls -/

/-- The other reading: the powers of the law on the Agency are a sufficient law. Then nothing collides. -/
theorem no_collision_if_delegation_suffices (d : Driver) : ¬ Collide recordPrints (banUnless True) d :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) (Or.inr trivial)

/-- Nor where another law provides for the prints. -/
theorem no_collision_if_law (d : Driver) (h : d.lawWithSafeguards = true) : ¬ Collide recordPrints noBiometrics d :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) (Or.inl h)

/-- Nor where the driver explicitly consents. -/
theorem no_collision_if_consent (d : Driver) (h : d.consents = true) : ¬ Collide recordPrints noBiometrics d :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))) h

/-- Nor if the prints were kept for something other than identifying the person. -/
theorem no_collision_if_not_to_identify (d : Driver) (h : d.toIdentify = false) : ¬ Collide recordPrints noBiometrics d :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih3033
