import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3155, cross-check (MH-2403)

Second formalization, written without reading `BihLaw.Findings.Bih3155` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2403 and the texts in `corpus/`: the state Pravilnik o izdavanju garancije 7/14
("the state rulebook"), the RS evidence rulebook 86/14 ("the RS rulebook"), the RS Закон о општем управном поступку ("ZUP"), the RS
Zakon o upravnim sporovima 109/05, 63/11 ("ZUS"), and the citizenship laws of BiH (22/16) and Republika Srpska (59/14).

**One document, two forms.** The guarantee of citizenship is issued by the entity's authority, in Republika Srpska the Ministry of
Administration and Local Self-Government: state rulebook čl. 2 st. 1 names it, RS rulebook čl. 9 st. 1 too. Each rulebook makes its form
binding: the state form 'čini njegov sastavni dio' (čl. 6 st. 1), and 'Sadržaj garancije propisuje Ministarstvo' of Civil Affairs; the
guarantee 'се издаје на обрасцу … у Прилогу 1' (RS čl. 12 st. 1). Both print the notice on the legal remedy. Its period is printed text and
no blank, unlike the name of the court.

**Which foreigners.** State čl. 3 st. 1 names čl. 9, 10, 11, 12 st. 2 and 12a of the old numbering, now čl. 9 (general), 10 (spouse), 11
(child), 13 st. 2 (spouse of a returned emigrant) and 14 (reacquisition). RS čl. 8 st. 1 names RS čl. 11, 12, 13, 15 and 28. A returned
emigrant (state čl. 13 st. 1) gets no guarantee under state čl. 5 st. 1. No guarantee is issued to one from a country with a treaty on
dual citizenship or to one released from it (state čl. 5; RS čl. 11).

**The guarantee is a ruling.** It decides on a request (state čl. 3 st. 2; RS čl. 8 st. 2), has a 'диспозитив' (RS čl. 9 st. 2), reasons and
a notice on the remedy, and both forms send the foreigner to an administrative dispute. So ZUP čl. 198 st. 3 governs the notice.

**The true period.** The Ministry is a body of Republika Srpska, so its acts are reviewed under the RS ZUS (čl. 1, 4, 5), with 30 days for the
claim (čl. 15 st. 2). The 60 days of the state law on administrative disputes (čl. 19 st. 2) are for acts of institutions of BiH only
(its čl. 1, 4, 8). Neither citizenship law sets a period (state čl. 34 st. 2, RS čl. 32 st. 2).

**Two months are never 30 days.** ZUP čl. 88 counts days and months differently; the shortest two months in a row have 59 days. ZUP
čl. 198 st. 4 protects a party misled by the notice; it does not make a wrong notice right.
-/

namespace BihLaw.Findings.Bih3155CrossCheck

open BihLaw

inductive Issuer where
  /-- Ministarstvo uprave i lokalne samouprave Republike Srpske -/
  | rsMinistry
  /-- Federalno ministarstvo unutrašnjih poslova -/
  | federalMinistry
  deriving DecidableEq, Repr

/-- On what ground the foreigner asks for citizenship. -/
inductive Ground where
  | general
  | spouse
  | child
  | returnedEmigrant
  | spouseOfReturnedEmigrant
  | reacquisition
  deriving DecidableEq, Repr

/-- A guarantee is being written for a foreigner. -/
structure Situation where
  issuer : Issuer
  ground : Ground
  /-- has a foreign citizenship -/
  foreignCitizen : Bool
  /-- meets the conditions of the law for the guarantee -/
  conditionsMet : Bool
  /-- from a country with a treaty on dual citizenship with BiH -/
  dualCitizenshipTreaty : Bool
  /-- released from the guarantee because the former citizenship cannot be given up -/
  released : Bool
  /-- a special law sets another period for the claim (ZUP čl. 2, 3) -/
  specialPeriod : Bool
  deriving DecidableEq, Repr

/-- The period for the claim, as the notice in the guarantee states it. -/
inductive Period where
  | days (n : Nat)
  | months (n : Nat)
  deriving DecidableEq, Repr

def stateRulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o izdavanju garancije u postupku sticanja državljanstva Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 7/14", article }

def rsRulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем"
    gazette := "Službeni glasnik Republike Srpske 86/14", article }

def zup (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Закон о општем управном поступку"
    gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article }

/-- State rulebook čl. 6 st. 1: "Obrazac garancije se nalazi u prilogu ovog pravilnika i čini njegov sastavni dio"; Prilog: "Protiv ove odluke
nije dozvoljena žalba, ali se ista može osporavati u upravnom sporu podnošenjem tužbe kod suda ___ (naziv suda) u roku od dva mjeseca
od dana uručenja." Conditions: čl. 2 st. 1 (issuers), čl. 3 st. 1 (who gets it). Exceptions: čl. 5. -/
def stateForm : Norm Situation Period :=
  { source := stateRulebook "čl. 6 st. 1; Prilog"
    enacted := 20140129
    scope := fun s => s.foreignCitizen = true ∧ s.conditionsMet = true ∧ (s.issuer = .rsMinistry ∨ s.issuer = .federalMinistry)
    exceptions :=
      [{ source := stateRulebook "čl. 5 st. 1", holds := fun s => s.dualCitizenshipTreaty = true ∨ s.ground = .returnedEmigrant },
       { source := stateRulebook "čl. 5 st. 2", holds := fun s => s.released = true }]
    deontic := .duty fun _ c => c = .months 2 }

/-- RS rulebook čl. 12 st. 1: "Гаранција се издаје на обрасцу … који се налази у Прилогу 1. овог правилника, који чини његов саставни дио";
Prilog 1: "Против ове гаранције није дозвољена жалба, али се може тужбом покренути управни спор пред надлежним окружним судом ___ (назив
суда) у року од 30 дана од дана уручења." Conditions: čl. 8 st. 1, čl. 9 st. 1. Exceptions: čl. 11. -/
def rsForm : Norm Situation Period :=
  { source := rsRulebook "čl. 12 st. 1; Prilog 1"
    enacted := 20141007
    scope := fun s => s.foreignCitizen = true ∧ s.conditionsMet = true ∧ s.issuer = .rsMinistry
    exceptions :=
      [{ source := rsRulebook "čl. 11 st. 1", holds := fun s => s.dualCitizenshipTreaty = true },
       { source := rsRulebook "čl. 11 st. 2", holds := fun s => s.released = true }]
    deontic := .duty fun _ c => c = .days 30 }

/-- ZUP čl. 198 st. 3: "Кад се против решења може покренути управни спор, у упутству се наводи ком се суду тужба подноси, у ком року …"; the
period is that of ZUS čl. 15 st. 2: "Tužba se podnosi u roku od 30 dana od dana dostavljanja upravnog akta stranci koja podnosi tužbu." A
guarantee is written only where none of the exceptions of the rulebooks holds; that is the setting, not a condition of the law. -/
def rsLaw : Norm Situation Period :=
  { source := zup "čl. 198 st. 3, with Zakon o upravnim sporovima čl. 15 st. 2"
    scope := fun s => s.issuer = .rsMinistry
    exceptions := [{ source := zup "čl. 2", holds := fun s => s.specialPeriod = true }]
    deontic := .duty fun _ c => c = .days 30 }

/-- A foreigner with permanent residence in Republika Srpska for five years, a citizen of a country without a treaty on dual citizenship,
meets the conditions of the general ground; the RS Ministry writes the guarantee. -/
def witness : Situation :=
  { issuer := .rsMinistry, ground := .general, foreignCitizen := true, conditionsMet := true
    dualCitizenshipTreaty := false, released := false, specialPeriod := false }

theorem state_applies : stateForm.applies witness :=
  ⟨⟨rfl, rfl, Or.inl rfl⟩, by simp [stateForm, witness]⟩

theorem periods_differ {c : Period} (h : c = .months 2 ∧ c = .days 30) : False :=
  Period.noConfusion (h.1.symm.trans h.2)

/-- **The conflict.** The RS Ministry writes one guarantee. The state form makes its notice give two months for the claim, the form of
the RS rulebook 30 days. -/
theorem conflict : GenuineConflict stateForm rsForm :=
  ⟨witness, ⟨state_applies, ⟨⟨rfl, rfl, rfl⟩, by simp [rsForm, witness]⟩, fun _ h => periods_differ h⟩,
    unsettled_of_order_ne (by simp [stateForm, rsForm, stateRulebook, rsRulebook]) id id⟩

/-- The same against the RS laws: the notice has to give the period of ZUS čl. 15 st. 2. -/
theorem conflict_law : GenuineConflict stateForm rsLaw :=
  ⟨witness, ⟨state_applies, ⟨rfl, by simp [rsLaw, witness]⟩, fun _ h => periods_differ h⟩,
    unsettled_of_order_ne (by simp [stateForm, rsLaw, stateRulebook, zup]) id id⟩

/-- Control: the RS form and the RS laws give the same period; they never collide. -/
theorem rs_agree (s : Situation) : ¬ Collide rsForm rsLaw s :=
  fun hc => hc.2.2 (.days 30) ⟨rfl, rfl⟩

/-- Control: a guarantee of the Federal Ministry is outside the RS norms. -/
theorem no_collision_federal {s : Situation} (h : s.issuer = .federalMinistry) :
    ¬ Collide stateForm rsForm s ∧ ¬ Collide stateForm rsLaw s :=
  ⟨fun hc => Issuer.noConfusion (h.symm.trans hc.2.1.1.2.2), fun hc => Issuer.noConfusion (h.symm.trans hc.2.1.1)⟩

/-- The reading not taken: only the elements listed in state čl. 6 st. 1 tač. a to g bind, the notice in the form being a model. Then the
state norm leaves the period open and nothing collides. -/
def stateFormElementsOnly : Norm Situation Period :=
  { stateForm with deontic := .duty fun _ _ => True }

theorem no_collision_if_notice_is_model (s : Situation) : ¬ Collide stateFormElementsOnly rsForm s :=
  fun hc => hc.2.2 (.days 30) ⟨trivial, rfl⟩

end BihLaw.Findings.Bih3155CrossCheck
