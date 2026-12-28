import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2778: voluntary hand-in of a prohibited weapon: the police station does not act under the Krivični zakon (USK Zakon o oružju i municiji čl. 80 st. 4) vs it must report the offence and inform the prosecutor (FBiH Zakon o krivičnom postupku čl. 228 st. 1, 233 st. 3)

Formalized in MH-1985.

**The cantonal law**: Zakon o oružju i municiji Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 15/21, 16/22.
* čl. 80 st. 1: 'Lice koje dođe u posjed oružja, bitnih dijelova i municije kategorije A, mora takvo oružje, bitne dijelove i municiju, uz prethodnu
  najavu, dobrovoljno predati nadležnoj policijskoj stanici.'
* čl. 80 st. 4: 'Ako protiv lica iz stava (1) ovog člana, prije dobrovoljne predaje oružja, bitnih dijelova i municije kategorije A, nije zaprimljena
  prijava zbog nedozvoljenog nabavljanja, posjedovanja, držanja ili nošenja …, nadležna policijska stanica neće postupati u skladu sa odredbama Krivičnog
  zakona Federacije Bosne i Hercegovine.'
* čl. 80 st. 5: 'U slučaju da lice iz stava (1) ovog člana dobrovoljno ne preda oružje …, nadležna policijska stanica će postupiti u skladu sa odredbama
  Krivičnog zakona Federacije Bosne i Hercegovine.'
* čl. 7 st. 1 bans category A; st. 2 lets sports shooters have one kind of semi-automatic weapon. The witness has an automatic one.

**The federal laws.**
* Zakon o krivičnom postupku (ZKP) čl. 228 st. 1: 'Službene i odgovorne osobe u svim organima vlasti u Federaciji, … dužne su da prijave krivična djela o
  kojima su obaviještene ili za koja saznaju na koji drugi način. … i obavijestit će ovlaštenu službenu osobu ili tužilaštvo bez odlaganja.' No reservation.
* ZKP čl. 233 st. 3: 'Ako postoje osnovi sumnje da je izvršeno krivično djelo za koje je zakonom propisana kazna zatvora do pet godina, ovlaštena službena
  osoba je dužna obavijestiti tužitelja o svim raspoloživim informacijama, radnjama i mjerama koje je preduzela najkasnije sedam dana …'
* Krivični zakon (KZ) čl. 371 st. 1: unauthorised acquisition of a firearm, or holding one 'čija nabavka građanima uopće nije dozvoljena', prison up to three
  years. St. 3: 'Ko dobrovoljno preda sredstva iz stava 1. … može se blaže kazniti', which leaves the hand-in to the court.

**The reading it rests on** (`Reading.staysOut`). A police station applies the KZ only by dealing with its offences: receiving and investigating them and
informing the prosecutor. St. 5 says so for the opposite case: where the weapon is not handed in, the station 'će postupiti u skladu sa odredbama' of the
same law, which can only mean that it reports and investigates. St. 4 forbids what st. 5 orders. An inference: st. 4 names the KZ, not the ZKP. If it left
the report alone, nothing would collide (`no_conflict_if_report_untouched`), but then st. 4 would forbid the station nothing.

**Not relied on.** The prosecutor is not bound by st. 4. Čl. 81 st. 2 and 10 (categories B and C) lift only the canton's own offence.

**Priority.** Two legal orders (`unsettled_of_order_ne`); neither federal article yields to other laws.
-/

namespace BihLaw.Findings.Bih2778

/-- A person who hands a firearm in at a police station of the canton. -/
structure HandIn where
  /-- Category A, and citizens may not acquire it at all (an automatic rifle). -/
  prohibited : Bool
  /-- Acquired without authority. -/
  acquiredUnauthorised : Bool
  /-- Held without authority. -/
  heldUnauthorised : Bool
  /-- Handed in voluntarily. -/
  handedIn : Bool
  /-- 'uz prethodnu najavu'. -/
  announced : Bool
  /-- A report for unlawful acquisition, holding, carrying or trade was received before the hand-in. -/
  earlierReport : Bool
  /-- The officer learns how the person came by the weapon and held it. -/
  officerKnows : Bool
  /-- A 'veća količina' (KZ čl. 371 st. 2, up to ten years), which falls under ZKP čl. 233 st. 1 and 2 instead of st. 3. One rifle is none. -/
  largerQuantity : Bool
  deriving Repr, DecidableEq

/-- What the station does after taking the weapon over. -/
inductive Conduct where
  /-- It reports the offence and informs the prosecutor (within the time limits). -/
  | inform
  /-- It issues the receipt, records the weapon and does nothing about the offence. -/
  | staySilent
  deriving Repr, DecidableEq

inductive Reading where
  /-- 'neće postupati u skladu sa odredbama Krivičnog zakona': the station does not deal with the offence. -/
  | staysOut
  /-- Only the KZ itself is set aside; reports under the ZKP are untouched. -/
  | reportUntouched
  deriving Repr, DecidableEq

def cantonalSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o oružju i municiji Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/21, 16/22", article := "čl. 80 st. 4" }

def procedureSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

/-- Whether what the officer knows gives grounds for suspicion. -/
def grounds : OpenTerm HandIn :=
  { term := "postoje osnovi sumnje", source := procedureSource "čl. 233 st. 3",
    decidedBy := "the authorised officer, under the prosecutor's supervision",
    why := "how much must be known for grounds for suspicion is weighed in each case" }

/-- KZ čl. 371 st. 1. -/
def Offence (s : HandIn) : Prop :=
  s.acquiredUnauthorised = true ∨ (s.heldUnauthorised = true ∧ s.prohibited = true)

/-- USK čl. 80 st. 4 (quoted above). Conditions: a category A weapon, handed in voluntarily after an announcement, no report received before. -/
def stationStaysOut (r : Reading) : Norm HandIn Conduct :=
  { source := cantonalSource
    scope := fun s => s.prohibited = true ∧ s.handedIn = true ∧ s.announced = true ∧ s.earlierReport = false
    deontic := .duty fun _ c => r = .staysOut → c = .staySilent }

/-- ZKP čl. 228 st. 1 (quoted above). Conditions: an offence of which an official of an authority in the Federation learns. -/
def mustReport : Norm HandIn Conduct :=
  { source := procedureSource "čl. 228 st. 1"
    scope := fun s => Offence s ∧ s.officerKnows = true
    deontic := .duty fun _ c => c = .inform }

/-- ZKP čl. 233 st. 3 (quoted above). Conditions: grounds for suspicion of an offence with prison up to five years (KZ čl. 371 st. 1). -/
def mustInformProsecutor : Norm HandIn Conduct :=
  { source := procedureSource "čl. 233 st. 3"
    scope := fun s => Offence s ∧ s.largerQuantity = false ∧ grounds.Holds s
    deontic := .duty fun _ c => c = .inform }

/-- A man against whom no report was received announces and hands in an automatic rifle he has held for years without authority, and says so. -/
def witness : HandIn :=
  { prohibited := true, acquiredUnauthorised := false, heldUnauthorised := true, handedIn := true, announced := true, earlierReport := false,
    officerKnows := true, largerQuantity := false }

theorem cantonal_applies (r : Reading) : (stationStaysOut r).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

/-- In `witness` the officer learns of an offence of KZ čl. 371 st. 1 and must report it; the cantonal law keeps the station from acting on it. Rests on
`Reading.staysOut`. -/
theorem conflict : GenuineConflict (stationStaysOut .staysOut) mustReport := by
  refine ⟨witness, ⟨cantonal_applies _, Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, rfl⟩, rfl⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩
  intro c hc
  have h1 : c = Conduct.staySilent := hc.1 rfl
  have h2 : c = Conduct.inform := hc.2
  rw [h1] at h2
  exact Conduct.noConfusion h2

/-- The same with the authorised officer's duty to inform the prosecutor within seven days, where there are grounds for suspicion. -/
theorem conflict_prosecutor (h : Determined [grounds] witness) : GenuineConflict (stationStaysOut .staysOut) mustInformProsecutor := by
  refine ⟨witness, ⟨cantonal_applies _,
    Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, rfl⟩, rfl, h _ (List.mem_singleton.2 rfl)⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩
  intro c hc
  have h1 : c = Conduct.staySilent := hc.1 rfl
  have h2 : c = Conduct.inform := hc.2
  rw [h1] at h2
  exact Conduct.noConfusion h2

/-! ## Controls -/

/-- If čl. 80 st. 4 leaves reports under the ZKP alone, the station honours both laws by reporting. -/
theorem no_conflict_if_report_untouched :
    ¬ GenuineConflict (stationStaysOut .reportUntouched) mustReport ∧
      ¬ GenuineConflict (stationStaysOut .reportUntouched) mustInformProsecutor :=
  ⟨fun ⟨_, h, _⟩ => h.2.2 .inform ⟨fun e => Reading.noConfusion e, rfl⟩,
   fun ⟨_, h, _⟩ => h.2.2 .inform ⟨fun e => Reading.noConfusion e, rfl⟩⟩

/-- Where a report was received before, st. 4 keeps the station from nothing. -/
theorem no_collision_after_report (r : Reading) (s : HandIn) (h : s.earlierReport = true) : ¬ Collide (stationStaysOut r) mustReport s := by
  intro hc
  have hb : s.earlierReport = false := hc.1.1.2.2.2
  rw [h] at hb
  cases hb

end BihLaw.Findings.Bih2778
