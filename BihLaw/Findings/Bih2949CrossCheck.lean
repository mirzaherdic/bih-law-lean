import BihLaw.Defeasible

/-!
# BIH-2949, cross-check (MH-3978)

Second formalization, made from the claim and the law alone (`docs/method/cross-check.md`).

Weapons law of Srednjobosanski kanton, čl. 7 as replaced by 10/22. A long weapon that joins smooth and rifled barrels and fires
single shots stands in category B (tač. b item 12, also item 10 for its rifled barrel) and in category C (tač. c item 2). Other
items take out what stands elsewhere ('osim onog navedenog u …', tač. b items 5, 8, tač. c items 1, 3); these do not.
A category B weapon may not be acquired without the document for it (čl. 8 st. 3), which for acquiring is the approval (čl. 3
tač. c item 1, čl. 8 st. 1 tač. b). A category C weapon may be acquired, and is reported within eight days (čl. 28 st. 1, 2).
-/

namespace BihLaw.Findings.Bih2949CrossCheck

/-- How the weapon is made ready for the next shot (čl. 3 tač. a items 9 to 12). -/
inductive Action where
  | singleShot | repeating | semiAutomatic | automatic
  deriving DecidableEq

structure Weapon where
  /-- 'dugocijevno' / 'dugo vatreno oružje'. -/
  long : Bool
  smoothBarrels : Nat
  rifledBarrels : Nat
  action : Action
  /-- 'sa središnjom udarnom iglom' (true) or 's ivičnim paljenjem' (false). -/
  centreFire : Bool
  totalLengthCm : Nat
  /-- It falls under an item of category B not written out below (1, 4 to 9, 11). -/
  otherItemOfB : Bool
  /-- It falls under an item of category C not written out below (1, 3, 5 to 7). -/
  otherItemOfC : Bool

/-- Tač. b item 2: 'jednostrijelno kratkocijevno vatreno oružje sa središnjom udarnom iglom'. -/
def b2 (w : Weapon) : Prop := w.action = .singleShot ∧ w.long = false ∧ w.centreFire = true

/-- Tač. b item 3: 'jednostrijelno kratkocijevno … s ivičnim paljenjem, ukupne dužine do 28 cm'. -/
def b3 (w : Weapon) : Prop :=
  w.action = .singleShot ∧ w.long = false ∧ w.centreFire = false ∧ w.totalLengthCm ≤ 28

/-- Tač. b item 10: 'dugocijevno oružje s jednom ili više jednostrijelnih olučenih (užlijebljenih) cijevi'. -/
def b10 (w : Weapon) : Prop := w.long = true ∧ w.action = .singleShot ∧ 1 ≤ w.rifledBarrels

/-- Tač. b item 12: 'dugocijevno oružje s kombinacijom glatkih i užlijebljenih cijevi za jedinačnu paljbu'. 'Za jedinačnu
paljbu' is read as every weapon that is not automatic, the widest sense; a single-shot weapon is such in any sense. -/
def b12 (w : Weapon) : Prop :=
  w.long = true ∧ 1 ≤ w.smoothBarrels ∧ 1 ≤ w.rifledBarrels ∧ w.action ≠ .automatic

def categoryB (w : Weapon) : Prop := b2 w ∨ b3 w ∨ b10 w ∨ b12 w ∨ w.otherItemOfB = true

/-- Tač. c item 2: 'jednostrijelno dugocijevno oružje s kombinacijom glatkih i užlijebljenih cijevi'. -/
def c2 (w : Weapon) : Prop :=
  w.action = .singleShot ∧ w.long = true ∧ 1 ≤ w.smoothBarrels ∧ 1 ≤ w.rifledBarrels

/-- Tač. c item 4: 'jednostrijelno kratkocijevno oružje s ivičnim paljenjem ukupne dužine najmanje 28 cm'. -/
def c4 (w : Weapon) : Prop :=
  w.action = .singleShot ∧ w.long = false ∧ w.centreFire = false ∧ 28 ≤ w.totalLengthCm

def categoryC (w : Weapon) : Prop := c2 w ∨ c4 w ∨ w.otherItemOfC = true

/-- Someone wants a weapon. -/
structure Case where
  weapon : Weapon
  /-- A natural person (true) or a legal person. -/
  natural : Bool
  ageYears : Nat
  /-- 'lice koje već ima dozvolu za posjedovanje i nošenje oružja' (čl. 7 tač. c, last sentence). -/
  hasLicence : Bool
  /-- Čl. 2 st. 3: soldiers, police and the like, under the rules of their service. -/
  underServiceRules : Bool

structure Conduct where
  acquires : Bool
  /-- With an approval to acquire this weapon ('odobrenje za nabavku'). -/
  withApproval : Bool
  /-- Reported to the police station within eight days (čl. 28 st. 1, 2). -/
  reported : Bool

def act (article : String) : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .law
  act := "Zakon o nabavci, držanju i nošenju oružja i municije"
  gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22"
  article := article

/-- Čl. 8 st. 3: 'Zabranjeno je nabavljati, držati i nositi oružja B kategorije bez odgovarajuće isprave o oružju.' -/
def ban : Norm Case Conduct where
  source := act "čl. 8 st. 3; čl. 7 tač. b items 10, 12"
  scope := fun s => s.underServiceRules = false ∧ categoryB s.weapon
  deontic := .duty fun _ c => c.acquires = true → c.withApproval = true

/-- Čl. 28 st. 1: 'Nabavljati i držati oružje C kategorije smije fizičko lice starije od 18 godina i pravno lice, s tim da su
obavezni to prijaviti nadležnoj policijskoj stanici.' Čl. 7 tač. c, last sentence: 'Pravo na nabavku oružja C kategorije
ostvaruje lice koje već ima dozvolu za posjedovanje i nošenje oružja.' -/
def freedom : Norm Case Conduct where
  source := act "čl. 28 st. 1; čl. 7 tač. c item 2"
  scope := fun s => s.underServiceRules = false ∧ categoryC s.weapon ∧ (s.natural = true → 18 < s.ageYears) ∧
    s.hasLicence = true
  deontic := .permission fun _ c => c.acquires = true ∧ c.reported = true

/-- A single-shot break-action gun with one smooth and one rifled barrel. -/
def combinationGun : Weapon := ⟨true, 1, 1, .singleShot, true, 110, false, false⟩

/-- A hunter of 40 with a licence for another weapon wants to buy it. -/
def witness : Case := ⟨combinationGun, true, 40, true, false⟩

/-- A repeating pistol: category B only (item 1). -/
def pistolCase : Case := ⟨⟨false, 0, 1, .repeating, true, 20, true, false⟩, true, 40, true, false⟩

/-- A single-shot rimfire pistol of 35 cm: category C only (item 4). -/
def longPistolCase : Case := ⟨⟨false, 0, 1, .singleShot, false, 35, false, false⟩, true, 40, true, false⟩

theorem ban_applies : ban.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [ban, witness, categoryB, b10, combinationGun])

theorem freedom_applies : freedom.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [freedom, witness, categoryC, c2, combinationGun])

theorem ban_not_narrower : ¬ MoreSpecific ban freedom :=
  not_moreSpecific_of (t := pistolCase) (by simp [ban, pistolCase, categoryB])
    (by simp [freedom, pistolCase, categoryC, c2, c4])

theorem freedom_not_narrower : ¬ MoreSpecific freedom ban :=
  not_moreSpecific_of (t := longPistolCase) (by simp [freedom, longPistolCase, categoryC, c4])
    (by simp [ban, longPistolCase, categoryB, b2, b3, b10, b12])

/-- The hunter of `witness` buys the combination gun without an approval and reports it within eight days. As a category C weapon
he may; as a category B weapon it is forbidden. Each norm speaks of its whole category and each category has weapons the other
lacks, so neither is the special one; they stand in one act, and no clause says which category prevails. -/
theorem conflict : GenuineConflict ban freedom :=
  ⟨witness, ⟨ban_applies, freedom_applies, ⟨true, false, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_within_act_of_incomparable rfl ban_not_narrower freedom_not_narrower
      (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

/-- Every weapon of tač. c item 2 is one of tač. b item 12 and of item 10: the overlap is the whole item, no rare case. -/
theorem every_c2_is_b12_and_b10 {w : Weapon} (h : c2 w) : b12 w ∧ b10 w := by
  obtain ⟨ha, hl, hs, hr⟩ := h
  exact ⟨⟨hl, hs, hr, by simp [ha]⟩, hl, ha, hr⟩

/-- Added after the comparison (the first module's main objection: item 2 is the narrower description, so it takes its weapons out of
item 12). Item 12 would then keep only repeating guns, which item 9 of category B ('repetirajuće dugocijevno vatreno oružje') already
covers, and semi-automatic ones, which have items of their own (tač. b items 4, 6 to 8, tač. c item 3). -/
theorem what_item12_keeps {w : Weapon} (h : b12 w) (hc : ¬ c2 w) :
    w.long = true ∧ (w.action = .repeating ∨ w.action = .semiAutomatic) := by
  obtain ⟨hl, hs, hr, ha⟩ := h
  refine ⟨hl, ?_⟩
  cases hw : w.action with
  | singleShot => exact absurd ⟨hw, hl, hs, hr⟩ hc
  | repeating => exact Or.inl rfl
  | semiAutomatic => exact Or.inr rfl
  | automatic => exact absurd hw ha

/-- Control: with an approval nothing is broken. -/
theorem approval_keeps_both : ∃ c : Conduct, c.acquires = true ∧ c.reported = true ∧
    (c.acquires = true → c.withApproval = true) := ⟨⟨true, true, true⟩, rfl, rfl, fun _ => rfl⟩

/-- The reading not taken: only the shared item is compared, not the categories. Then the freedom, which asks for an adult with a
licence, is the narrower rule and prevails. -/
def banOnItem : Norm Case Conduct :=
  { ban with scope := fun s => s.underServiceRules = false ∧ c2 s.weapon }

def freedomOnItem : Norm Case Conduct :=
  { freedom with scope := fun s => s.underServiceRules = false ∧ c2 s.weapon ∧
      (s.natural = true → 18 < s.ageYears) ∧ s.hasLicence = true }

theorem settled_if_item_alone : Settled freedomOnItem banOnItem :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, ⟨combinationGun, true, 40, false, false⟩,
      by simp [banOnItem, c2, combinationGun], by simp [freedomOnItem]⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

/-- The reading not taken: tač. b leaves out what tač. c names, as other items say 'osim onog navedenog'. Nothing collides then;
but items 10 and 12 have no such words. -/
theorem no_collision_if_c_taken_out (s : Case) :
    ¬ Collide { ban with scope := fun s => ban.scope s ∧ ¬ categoryC s.weapon } freedom s :=
  fun h => h.1.1.2 h.2.1.1.2.1

end BihLaw.Findings.Bih2949CrossCheck
