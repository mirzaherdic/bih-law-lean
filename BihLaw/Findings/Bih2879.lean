import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2879: voluntary hand-in of a prohibited weapon: the police station does not act under the criminal code (ŽP Zakon o oružju i streljivu čl. 65 st. 4) vs it must report the offence and inform the prosecutor (FBiH Zakon o krivičnom postupku čl. 228 st. 1, 233 st. 3)

Formalized in MH-2037, with the reading MH-1985 took for the same rule of Unsko-sanski kanton (BIH-2778).

**The cantonal law**: Zakon o oružju i streljivu, Narodne novine Županije Posavske 4/18, 11/22, 8/25.
* čl. 65 st. 1: 'Osoba koje dođe u posjed oružja, bitnih dijelova i streljiva kategorije A mora takvo oružje, bitne dijelove i streljivo, uz prethodnu
  najavu, dobrovoljno predati nadležnoj policijskoj stanici.'
* čl. 65 st. 4: 'Ako protiv osobe iz stavka (1) ovog članka, prije dobrovoljne predaje oružja, bitnih dijelova i streljiva kategorije A, nije zaprimljena
  prijava zbog nedozvoljenog nabavljanja, posjedovanja, držanja ili nošenja, trgovine …, nadležna policijska stanica neće postupati u skladu sa
  odredbama Kaznenog zakona Federacije Bosne i Hercegovine.'
* čl. 65 st. 5: 'U slučaju da osoba iz stavka (1) ovog članka dobrovoljno ne preda oružje …, nadležna policijska stanica će postupiti u skladu sa
  odredbama Kaznenog zakona Federacije Bosne i Hercegovine.'
* čl. 3 takes out weapons for the needs of the armed forces, the police and other state bodies.
* čl. 6 st. 1 and čl. 8 st. 2 ban category A; čl. 6 st. 2 and 10 let some semi-automatic weapons of it be approved. The witness has an automatic one
  (čl. 7 tač. a item 3).

**The federal laws.**
* Zakon o krivičnom postupku (ZKP) čl. 228 st. 1: 'Službene i odgovorne osobe u svim organima vlasti u Federaciji, … dužne su da prijave krivična djela o
  kojima su obaviještene ili za koja saznaju na koji drugi način. … i obavijestit će ovlaštenu službenu osobu ili tužilaštvo bez odlaganja.' No reservation.
* ZKP čl. 233 st. 3: 'Ako postoje osnovi sumnje da je izvršeno krivično djelo za koje je zakonom propisana kazna zatvora do pet godina, ovlaštena službena
  osoba je dužna obavijestiti tužitelja o svim raspoloživim informacijama, radnjama i mjerama koje je preduzela najkasnije sedam dana …'
* Krivični zakon (KZ) čl. 371 st. 1: 'Ko neovlašćeno … nabavi … vatreno oružje …, ili ko neovlašćeno drži vatreno oružje … čija nabavka građanima uopće
  nije dozvoljena, kaznit će se kaznom zatvora do tri godine'. St. 3: 'Ko dobrovoljno preda sredstva iz stava 1. … može se blaže kazniti.'

**The reading it rests on** (`Reading.staysOut`). A police station applies the KZ only by dealing with its offences: receiving and investigating them and
informing the prosecutor. St. 5 orders just that where the weapon is not handed in; st. 4 forbids what st. 5 orders. An inference: st. 4 names the KZ, not
the ZKP. If it left the report alone, nothing would collide (`no_conflict_if_report_untouched`), but then st. 4 would forbid the station nothing.

**Not relied on.** The prosecutor is not bound by st. 4. Čl. 64 st. 2 (category B, 'neće odgovarati za nelegalno posjedovanje').

**Priority.** Two legal orders (`unsettled_of_order_ne`); neither federal article yields to other laws.
-/

namespace BihLaw.Findings.Bih2879

/-- A person who hands a firearm in at a police station of the canton. -/
structure HandIn where
  /-- Category A. -/
  categoryA : Bool
  /-- Citizens may not acquire it at all (KZ čl. 371 st. 1), such as an automatic rifle. -/
  barredToCitizens : Bool
  /-- Held for the needs of the armed forces, the police or another body of čl. 3. -/
  forStateBody : Bool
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
  /-- 'neće postupati u skladu sa odredbama Kaznenog zakona': the station does not deal with the offence. -/
  | staysOut
  /-- Only the KZ itself is set aside; reports under the ZKP are untouched. -/
  | reportUntouched
  deriving Repr, DecidableEq

def cantonalSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Posavske 4/18, 11/22, 8/25", article := "čl. 65 st. 4" }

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
  s.acquiredUnauthorised = true ∨ (s.heldUnauthorised = true ∧ s.barredToCitizens = true)

/-- ŽP čl. 65 st. 4 (quoted above). Conditions: a category A weapon, not one of čl. 3, handed in voluntarily after an announcement, no report received
before. -/
def stationStaysOut (r : Reading) : Norm HandIn Conduct :=
  { source := cantonalSource
    scope := fun s => s.categoryA = true ∧ s.forStateBody = false ∧ s.handedIn = true ∧ s.announced = true ∧ s.earlierReport = false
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
  { categoryA := true, barredToCitizens := true, forStateBody := false, acquiredUnauthorised := false, heldUnauthorised := true, handedIn := true,
    announced := true, earlierReport := false, officerKnows := true, largerQuantity := false }

theorem cantonal_applies (r : Reading) : (stationStaysOut r).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem contents_clash {c : Conduct} (h1 : c = .staySilent) (h2 : c = .inform) : False := by
  rw [h1] at h2
  exact Conduct.noConfusion h2

/-- In `witness` the officer learns of an offence of KZ čl. 371 st. 1 and must report it; the cantonal law keeps the station from acting on it. Rests on
`Reading.staysOut`. -/
theorem conflict : GenuineConflict (stationStaysOut .staysOut) mustReport :=
  ⟨witness,
    ⟨cantonal_applies _, Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, rfl⟩, rfl⟩, fun _ hc => contents_clash (hc.1 rfl) hc.2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same with the authorised officer's duty to inform the prosecutor within seven days, where there are grounds for suspicion. -/
theorem conflict_prosecutor (h : Determined [grounds] witness) : GenuineConflict (stationStaysOut .staysOut) mustInformProsecutor :=
  ⟨witness,
    ⟨cantonal_applies _, Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, rfl⟩, rfl, h _ (List.mem_singleton.2 rfl)⟩,
      fun _ hc => contents_clash (hc.1 rfl) hc.2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Controls -/

/-- If čl. 65 st. 4 leaves reports under the ZKP alone, the station honours both laws by reporting. -/
theorem no_conflict_if_report_untouched :
    ¬ GenuineConflict (stationStaysOut .reportUntouched) mustReport ∧
      ¬ GenuineConflict (stationStaysOut .reportUntouched) mustInformProsecutor :=
  ⟨fun ⟨_, h, _⟩ => h.2.2 .inform ⟨fun e => Reading.noConfusion e, rfl⟩,
   fun ⟨_, h, _⟩ => h.2.2 .inform ⟨fun e => Reading.noConfusion e, rfl⟩⟩

/-- Where a report was received before, st. 4 keeps the station from nothing. -/
theorem no_collision_after_report (r : Reading) (s : HandIn) (h : s.earlierReport = true) : ¬ Collide (stationStaysOut r) mustReport s := by
  intro hc
  have hb : s.earlierReport = false := hc.1.1.2.2.2.2
  rw [h] at hb
  cases hb

end BihLaw.Findings.Bih2879
