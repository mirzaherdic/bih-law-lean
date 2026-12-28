import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2941: ban on the activity for weapons misdemeanours in Srednjobosanski kanton, mandatory (SBK weapons law čl. 70 st. 3, 71 st. 4, 72 st. 2) vs left to the court (FBiH Zakon o prekršajima čl. 32 st. 3 and 4)

Formalized in MH-2049, on the shape of BIH-1779 and BIH-2795.

**The cantonal law** ("SBK"): Zakon o nabavci, držanju i nošenju oružja i municije, Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22 (the
amendments leave čl. 70 to 72 alone).
* čl. 70 st. 3: 'Za prekršaj iz tačaka a) i b) stava (1) ovoga člana obrtniku se obavezno izriče sigurnosna mjera zabrana obavljanja djelatnosti.'
* čl. 71 st. 4: 'Za prekršaje iz stava (1) ovoga člana obrtniku se obavezno izriče sigurnosna mjera zabrana obavljanja djelatnosti.'
* čl. 72 st. 1: a fine for a 'pravno lice koje nabavi, drži ili proda oružje i municiju protivno odredbama člana 54 ovoga zakona'. St. 2: 'Za
  prekršaje iz stava (1) ovoga člana, uz novčanu kaznu, izriče se i sigurnosna mjera zabrana obavljanja djelatnosti i oduzimanje oružja i municije.'
* čl. 54 st. 5: 'Ne može se stavljati u promet vatreno oružje koje nije ispitano i obilježeno.'

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left čl. 32 and 113 alone).
* čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv,
  djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati
  počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine …'
* čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci koja se ukažu odgovarajućim u
  sprečavanju budućeg činjenja prekršaja.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The ZP lets the court leave the ban out in every case; the cantonal law orders it. `conflict` (legal persons) and
`conflict_craftsman` need no open term. Where the court finds no danger of new offences, the ban on a craftsman is not even allowed
(`conflict_without_forecast`).

**Readings.**
* 'Izriče se' (čl. 72 st. 2) is mandatory without 'obavezno': where this law leaves the ban to the court it writes 'može se izreći' (čl. 75 st. 4). If
  it only named the measure, nothing would collide for a legal person (`no_conflict_if_only_named`); čl. 70 and 71 have 'obavezno'.
* 'Sigurnosna mjera' is the ZP's 'zaštitna mjera' (čl. 28 st. 2 tač. 2): the same content, the ban on performing the activity. A further kind of
  measure (st. 3) would be one the list lacks.
* A craftsman ('obrtnik') is a natural person. ZP čl. 22 st. 4 and 6 name craftsmen apart for fines; if čl. 32 st. 3 did not mean them, the ZP would
  have no rule on a ban for them and only `conflict` would remain.
* ZP čl. 28 st. 1 has laws lay protective measures down. If the court's power gave way wherever a law orders the measure, nothing would collide
  (`no_conflict_if_law_may_order`). Against it: čl. 32 st. 2 reserves other rules of the special law for the responsible person, st. 3 and 4 do not.

**Left out.** The length: the cantonal articles give none and ZP čl. 32 can supply it. The other measure (taking the weapons).

**Priority.** Two legal orders; no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect in the framework only within one order; a
cantonal law outside the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2941

inductive Offender where
  | legalPerson
  /-- 'obrtnik', a natural person who runs a trade. -/
  | craftsman
  /-- Any other natural person. -/
  | citizen
  /-- 'odgovorno lice u pravnom licu'. -/
  | responsible
  deriving Repr, DecidableEq

/-- The offences, by the article that lays them down. -/
inductive Offence where
  /-- čl. 70 st. 1 tač. a, b. -/
  | art70
  /-- čl. 71 st. 1 tač. a to e. -/
  | art71
  /-- čl. 72 st. 1. -/
  | art72
  /-- Any other. -/
  | other
  deriving Repr, DecidableEq

/-- An offender whom the court finds responsible and fines. -/
structure Sentencing where
  offender : Offender
  offence : Offence
  /-- Committed 'vršeći takav poziv, djelatnost ili dužnost' (ZP čl. 32 st. 3). -/
  whilePerforming : Bool
  /-- At least 18: ZP čl. 40 st. 1 does not list čl. 32 among the articles applied to minors. No part for a legal person. -/
  adult : Bool
  deriving Repr

/-- What the court does about the ban on the activity. -/
inductive Decision where
  | noBan
  | ban (months : Nat)
  deriving Repr, DecidableEq

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o nabavci, držanju i nošenju oružja i municije",
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22", article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- The court's forecast of new offences (natural person). -/
def forecast : OpenTerm Sentencing :=
  { term := "ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u budućnosti"
    source := federalSource "čl. 32 st. 3"
    decidedBy := "the misdemeanour court"
    why := "the law leaves the forecast to the court in each case" }

/-- The court's view that the measure suits the prevention of new offences (legal person). -/
def suitable : OpenTerm Sentencing :=
  { term := "koja se ukažu odgovarajućim u sprečavanju budućeg činjenja prekršaja"
    source := federalSource "čl. 32 st. 4"
    decidedBy := "the misdemeanour court"
    why := "the law leaves the choice of a suitable measure to the court in each case" }

/-- SBK čl. 72 st. 2 (quoted above). Conditions: a legal person, an offence of čl. 72 st. 1. Compliant: a ban, of whatever length. The day of
publication of 12/14 is not recorded in `corpus/`, so `enacted` is left 0 here and below; between two legal orders it has no effect. -/
def mandatoryLegal : Norm Sentencing Decision :=
  { source := cantonalSource "čl. 72 st. 2"
    scope := fun s => s.offender = .legalPerson ∧ s.offence = .art72
    deontic := .duty fun _ d => ∃ m, d = .ban m ∧ 0 < m }

/-- SBK čl. 70 st. 3 and čl. 71 st. 4 (quoted above). Conditions: a craftsman, an offence of st. 1 of either article. Compliant: a ban. -/
def mandatoryCraftsman : Norm Sentencing Decision :=
  { source := cantonalSource "čl. 70 st. 3, čl. 71 st. 4"
    scope := fun s => s.offender = .craftsman ∧ (s.offence = .art70 ∨ s.offence = .art71)
    deontic := .duty fun _ d => ∃ m, d = .ban m ∧ 0 < m }

/-- ZP čl. 113 st. 2: the ZP applies where other laws in the Federation are contrary to it. -/
def clause (src : Source) : Prop :=
  src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"

/-- ZP čl. 32 st. 4 (quoted above). Condition: a legal person. Allowed: no ban; or, if the court finds it suitable, a ban of up to six months. -/
def courtMayLegal : Norm Sentencing Decision :=
  { source := federalSource "čl. 32 st. 4"
    enacted := 20140814
    scope := fun s => s.offender = .legalPerson
    overrides := clause
    deontic := .permission fun s d => d = .noBan ∨ (suitable.Holds s ∧ ∃ m, d = .ban m ∧ 0 < m ∧ m ≤ 6) }

/-- ZP čl. 32 st. 3 (quoted above). Conditions: an adult natural person, not a responsible person (st. 2), who committed the offence while performing
the activity. Allowed: no ban; or, if the court makes the forecast, a ban of three months to a year. -/
def courtMayNatural : Norm Sentencing Decision :=
  { source := federalSource "čl. 32 st. 3"
    enacted := 20140814
    scope := fun s => (s.offender = .craftsman ∨ s.offender = .citizen) ∧ s.whilePerforming = true ∧ s.adult = true
    overrides := clause
    deontic := .permission fun s d => d = .noBan ∨ (forecast.Holds s ∧ ∃ m, d = .ban m ∧ 3 ≤ m ∧ m ≤ 12) }

/-- An approved dealer, a company, sells a hunting rifle that was not tested and marked (čl. 54 st. 5). -/
def company : Sentencing := { offender := .legalPerson, offence := .art72, whilePerforming := true, adult := true }

/-- A craftsman sells a barrel of a category B weapon to a buyer without a document (čl. 71 st. 1 tač. c). -/
def craftsman : Sentencing := { offender := .craftsman, offence := .art71, whilePerforming := true, adult := true }

theorem craftsman_mandatory : mandatoryCraftsman.applies craftsman := Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩

/-- The witness in words: an approved weapons dealer, a company, sells one rifle that was not tested and marked. ZP čl. 32 st. 4 lets the court fine
it and leave the ban on the activity out; SBK čl. 72 st. 2 orders the ban beside the fine. -/
theorem conflict : GenuineConflict courtMayLegal mandatoryLegal :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same for a craftsman who once sells a barrel to a buyer without a document: ZP čl. 32 st. 3 against SBK čl. 71 st. 4. -/
theorem conflict_craftsman : GenuineConflict courtMayNatural mandatoryCraftsman :=
  ⟨craftsman,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, craftsman_mandatory,
      .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## The limit of the power -/

/-- ZP čl. 32 st. 3 as the limit it sets the court: a ban only with the forecast, for three months to a year. -/
def banOnlyWithForecast : Norm Sentencing Decision :=
  { courtMayNatural with deontic := .duty fun s d => ∀ m, d = .ban m → forecast.Holds s ∧ 3 ≤ m ∧ m ≤ 12 }

/-- Where the court finds no danger of new offences, one law orders the ban and the other forbids it. -/
theorem conflict_without_forecast (h : ¬ forecast.Holds craftsman) : GenuineConflict banOnlyWithForecast mandatoryCraftsman :=
  ⟨craftsman,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, craftsman_mandatory, fun _ ⟨hb, m, hd, _⟩ => h (hb m hd).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## The readings not taken -/

/-- The court's power if it gave way wherever the cantonal law orders the measure (ZP čl. 28 st. 1 so read). -/
def givingWay (n m : Norm Sentencing Decision) : Norm Sentencing Decision :=
  { n with exceptions := [{ source := federalSource "čl. 28 st. 1", holds := m.scope }] }

theorem no_conflict_if_law_may_order (n m : Norm Sentencing Decision) : ¬ GenuineConflict (givingWay n m) m :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1

/-- Čl. 72 st. 2 if 'izriče se' only named the measure and left it to the court. -/
def namedOnly : Norm Sentencing Decision :=
  { mandatoryLegal with deontic := .permission fun _ _ => True }

theorem no_conflict_if_only_named : ¬ GenuineConflict courtMayLegal namedOnly :=
  fun ⟨_, h, _⟩ => h.2.2

end BihLaw.Findings.Bih2941
