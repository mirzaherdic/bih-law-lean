import BihLaw.Defeasible

/-!
# BIH-2956, cross-check (MH-3978)

Second formalization, made from the claim and the law alone (`docs/method/cross-check.md`).

Weapons law of Kanton 10 (7/26), čl. 6. 'Poluautomatsko vatreno oružje za civilnu upotrebu koje je slično oružju s automatskim
mehanizmom', less items 6, 7 and 8 of category A, is item 11 of category A and, in the same words, item 9 of category B.
Čl. 7 st. 1 forbids acquiring a category A weapon, 'osim ako ovim zakonom nije drugačije propisano'. Čl. 9 st. 1 has the police
issue a natural person who meets the conditions the approval to acquire a category B weapon, and that approval is the document
'na temelju koje fizičke i pravne osobe mogu nabavljati vatreno oružje' (čl. 3 tač. aa).

The proviso of čl. 7 st. 1 is read as the provisions that let someone have a weapon of category A: čl. 7 st. 2, čl. 18 st. 3,
čl. 29 st. 7. Čl. 9 names category B only. That is an inference; `settled_if_proviso_reaches_b` is the other reading.
-/

namespace BihLaw.Findings.Bih2956CrossCheck

structure Weapon where
  /-- 'poluautomatsko vatreno oružje za civilnu upotrebu'. -/
  civilSemiAutomatic : Bool
  /-- 'slično oružju s automatskim mehanizmom', as the police find it. An open term in the first module (`similar`), noted in the
  comparison: the witness rests on that determination too. -/
  resemblesAutomatic : Bool
  /-- Category A items 6, 7, 8. -/
  itemA6 : Bool
  itemA7 : Bool
  itemA8 : Bool
  /-- Another item of category A (1 to 5, 9, 10, 12, 13). -/
  otherItemOfA : Bool
  /-- Another item of category B (1 to 8, 10 to 14). -/
  otherItemOfB : Bool
  /-- 'športsko oružje' (čl. 3 tač. fff): used in sport shooting under the rules of the federations. -/
  sporting : Bool
  /-- 'trajno je onesposobljeno' and no longer used by army or police (čl. 29 st. 7). -/
  deactivatedOldService : Bool

/-- The words of item 11 of category A and of item 9 of category B. -/
def lookalike (w : Weapon) : Prop :=
  w.civilSemiAutomatic = true ∧ w.resemblesAutomatic = true ∧
    w.itemA6 = false ∧ w.itemA7 = false ∧ w.itemA8 = false

def categoryA (w : Weapon) : Prop :=
  lookalike w ∨ w.itemA6 = true ∨ w.itemA7 = true ∨ w.itemA8 = true ∨ w.otherItemOfA = true

def categoryB (w : Weapon) : Prop := lookalike w ∨ w.otherItemOfB = true

/-- A natural person who asks for an approval and would buy the weapon with it. -/
structure Case where
  weapon : Weapon
  /-- Čl. 9 st. 2 tač. a: a citizen, or a foreigner with permanent residence or one of over a year in the canton. -/
  citizenOrResident : Bool
  ageYears : Nat
  /-- Čl. 9 st. 4: one of the cases in which 18 years are enough. -/
  lowerAgeCase : Bool
  /-- Čl. 9 st. 2 tač. d: no conviction or criminal proceedings that count. -/
  cleanCriminalRecord : Bool
  /-- Čl. 9 st. 2 tač. e: no misdemeanour, protective measure or proceedings that count. -/
  cleanMisdemeanourRecord : Bool
  /-- Čl. 9 st. 3 tač. a, b, c: health, knowledge, safe storage. -/
  healthy : Bool
  knowsWeapons : Bool
  safeStorage : Bool
  /-- Čl. 10 st. 3: a member of a sport shooting organisation who actively shoots, with its certificate. -/
  activeSportShooter : Bool
  /-- Čl. 7 st. 2: the sport shooter meets its conditions a) to c). -/
  meetsSt2Conditions : Bool
  /-- Čl. 18 st. 3: a museum activity, with the approval for category A. -/
  museumApproval : Bool
  /-- Čl. 29 st. 7: holder of an approval for old weapons or a collector's licence, with the safety measures. -/
  collector : Bool
  /-- Čl. 5: armed forces, police and the like under their own rules. -/
  underServiceRules : Bool

structure Conduct where
  acquires : Bool
  withApproval : Bool

def act (article : String) : Source where
  jurisdiction := .canton "10"
  rank := .law
  act := "Zakon o oružju i streljivu Hercegbosanske županije"
  gazette := "Narodne novine Hercegbosanske županije 7/26"
  article := article

/-- Čl. 9 st. 2 tač. c. Čl. 10 st. 3 decides it for an active sport shooter and a sporting weapon; otherwise it is open. -/
def justifiedReason : OpenTerm Case where
  term := "opravdani razlog za nabavljanje oružja"
  source := act "čl. 9 st. 2 tač. c"
  decidedBy := "nadležna policijska postaja, povjerenstvo iz čl. 9 st. 5"
  why := "čl. 10 st. 2 to 4 name cases; others are weighed by the commission"

/-- Čl. 9 st. 2 tač. f: the condition is that no such circumstances exist. -/
def riskOfMisuse : OpenTerm Case where
  term := "druge okolnosti koje ukazuju da bi oružje moglo biti zloupotrijebljeno"
  source := act "čl. 9 st. 2 tač. f"
  decidedBy := "nadležna policijska postaja"
  why := "the list is open ('kao što je … i slično') and rests on field checks (čl. 10 st. 7, 8)"

/-- Čl. 7 st. 1: 'Zabranjeno je nabavljanje, držanje ili nošenje … vatrenog oružja … kategorije A, osim ako ovim zakonom nije
drugačije propisano.' The exceptions are the provisions that allow a weapon of category A. -/
def ban : Norm Case Conduct where
  source := act "čl. 7 st. 1; čl. 6 tač. a item 11"
  scope := fun s => s.underServiceRules = false ∧ categoryA s.weapon
  exceptions := [
    { source := act "čl. 7 st. 2", holds := fun s => s.weapon.itemA7 = true ∧ s.meetsSt2Conditions = true },
    { source := act "čl. 18 st. 3", holds := fun s => s.museumApproval = true },
    { source := act "čl. 29 st. 7", holds := fun s => s.collector = true ∧ s.weapon.deactivatedOldService = true }]
  deontic := .duty fun _ c => c.acquires = false

/-- The general and special conditions of čl. 9 st. 2, 3 and 4. -/
def conditions (s : Case) : Prop :=
  s.citizenOrResident = true ∧ (21 ≤ s.ageYears ∨ (s.lowerAgeCase = true ∧ 18 ≤ s.ageYears)) ∧
    ((s.activeSportShooter = true ∧ s.weapon.sporting = true) ∨ justifiedReason.Holds s) ∧
    s.cleanCriminalRecord = true ∧ s.cleanMisdemeanourRecord = true ∧ ¬ riskOfMisuse.Holds s ∧
    s.healthy = true ∧ s.knowsWeapons = true ∧ s.safeStorage = true

/-- Čl. 9 st. 1: 'Nadležna policijska postaja izdat će fizičkoj osobi odobrenje za nabavljanje vatrenog oružja i bitnih dijelova
kategorije B, ukoliko ispunjava opće i posebne uvjete.' With it she may acquire the weapon (čl. 3 tač. aa, čl. 7 st. 5). -/
def approval : Norm Case Conduct where
  source := act "čl. 9 st. 1; čl. 6 tač. b item 9"
  scope := fun s => s.underServiceRules = false ∧ categoryB s.weapon ∧ conditions s
  deontic := .permission fun _ c => c.acquires = true ∧ c.withApproval = true

/-- A civilian semi-automatic rifle that looks like an assault rifle, none of items 6 to 8, used in sport shooting. -/
def rifle : Weapon := ⟨true, true, false, false, false, false, false, true, false⟩

/-- A citizen of 35, an active member of a shooting club, with a clean record, who meets the special conditions. -/
def witness : Case :=
  ⟨rifle, true, 35, false, true, true, true, true, true, true, false, false, false, false⟩

/-- The same person and a repeating pistol: category B only. -/
def pistolCase : Case :=
  { witness with weapon := ⟨false, false, false, false, false, false, true, true, false⟩ }

/-- An automatic weapon: category A only. -/
def automaticCase : Case :=
  { witness with weapon := ⟨false, false, false, false, false, true, false, false, false⟩ }

theorem ban_applies : ban.applies witness := by
  refine ⟨by simp [ban, witness, rifle, categoryA, lookalike], ?_⟩
  intro e he
  simp [ban] at he
  rcases he with rfl | rfl | rfl <;> simp [witness, rifle]

theorem approval_applies (h : ¬ riskOfMisuse.Holds witness) : approval.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨rfl, Or.inl ⟨rfl, rfl, rfl, rfl, rfl⟩, rfl, Or.inl (by decide), Or.inl ⟨rfl, rfl⟩, rfl, rfl, h, rfl, rfl, rfl⟩

theorem ban_not_narrower : ¬ MoreSpecific ban approval :=
  not_moreSpecific_of (t := automaticCase) (by simp [ban, automaticCase, witness, categoryA])
    (by simp [approval, automaticCase, witness, categoryB, lookalike])

theorem approval_not_narrower (h : ¬ riskOfMisuse.Holds pistolCase) : ¬ MoreSpecific approval ban :=
  not_moreSpecific_of (t := pistolCase)
    ⟨rfl, Or.inr rfl, rfl, Or.inl (by decide), Or.inl ⟨rfl, rfl⟩, rfl, rfl, h, rfl, rfl, rfl⟩
    (by simp [ban, pistolCase, witness, categoryA, lookalike])

/-- The sport shooter of `witness` asks for an approval for the rifle. As a category B weapon the police issue it and the rifle may
be bought; as a category A weapon buying it is forbidden, with or without an approval. None of the three provisions that open
category A covers the case. Each norm speaks of its whole category, both stand in one act, and čl. 9 does not say that it
departs from čl. 7. The hypotheses: the police find no risk of misuse in this person, whatever category B weapon is asked for. -/
theorem conflict (h : ¬ riskOfMisuse.Holds witness) (h' : ¬ riskOfMisuse.Holds pistolCase) :
    GenuineConflict ban approval :=
  ⟨witness, ⟨ban_applies, approval_applies h, ⟨true, true⟩, ⟨rfl, rfl⟩, fun hc => Bool.noConfusion hc⟩,
    unsettled_within_act_of_incomparable rfl ban_not_narrower (approval_not_narrower h')
      (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

/-- The overlap is total: whatever is under item 11 of category A is under item 9 of category B. -/
theorem every_lookalike_in_both {w : Weapon} (h : lookalike w) : categoryA w ∧ categoryB w := ⟨Or.inl h, Or.inl h⟩

/-- The reading not taken: čl. 9 st. 1 is itself a provision by which the law 'drugačije propisuje', so the ban yields. -/
def banYielding : Norm Case Conduct :=
  { ban with yields := fun src => src.article = approval.source.article }

theorem settled_if_proviso_reaches_b : Settled approval banYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact ban_not_narrower hp.2.2
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    exact hp.2 rfl
  | express =>
    rcases hp with hp | hp
    · exact hp
    · exact hp.1

/-- The reading not taken: only the shared item is compared. Then čl. 9, with its conditions on the person, is the narrower. -/
def banOnItem : Norm Case Conduct :=
  { ban with scope := fun s => s.underServiceRules = false ∧ lookalike s.weapon }

def approvalOnItem : Norm Case Conduct :=
  { approval with scope := fun s => s.underServiceRules = false ∧ lookalike s.weapon ∧ conditions s }

theorem settled_if_item_alone : Settled approvalOnItem banOnItem :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, { witness with healthy := false },
      by simp [banOnItem, witness, rifle, lookalike], fun h => by
        have := h.2.2.2.2.2.2.2.2.1
        exact Bool.noConfusion this⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

end BihLaw.Findings.Bih2956CrossCheck
