import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2893: ban on the activity after a repeated public order offence, mandatory (ŽZH Zakon o javnom redu i miru čl. 21 st. 2) vs left to the court (FBiH Zakon o prekršajima čl. 32 st. 3–4)

Formalized in MH-2033, on the shape of BIH-1600, BIH-1779 and BIH-2795.

**The cantonal law** ("ŽZH"): Zakon o javnom redu i miru, Narodne novine Županije Zapadnohercegovačke 4/09 of 18. 3. 2009, in force on the eighth day
after publication (čl. 28): 26. 3. 2009. No amendment found.
* čl. 21 st. 1: 'Gospodarskom društvu ili drugoj pravnoj osobi osoba, odgovornoj osobi u pravnoj osobi, osobi koja obavlja samostalnu poslovnu
  djelatnost i osobi kojoj je povjereno vođenje radnje za prekršaje iz članka 10. stavka (1) točke h). članka 11. stavka (1) točke a), b), članka 12.
  stavka (1) točke a), f), članka 14. i članka 18. ovog Zakona može se izreći zaštitna mjera zabrane vršenja poziva, djelatnosti ili dužnosti u
  razdoblju do šest mjeseci.'
* čl. 21 st. 2: 'Ako se prilikom izricanja kazni za prekršaje iz [the same list] utvrdi da je osoba iz stavka (1) ovog članka u tijeku posljednje dvije
  godine bila kažnjena pravomoćnom odlukom za neki od prekršaja predviđenih u navedenim člancima, toj osobi će se obvezno izreći zaštitna mjera iz
  stavka (1) ovog članka.'

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left čl. 32 and 113 alone).
* čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv,
  djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati
  počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine …'
* čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci koja se ukažu odgovarajućim u
  sprečavanju budućeg činjenja prekršaja.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The ZP lets the court leave the ban out in every case; the ŽZH law orders it ('obvezno'). `conflict` (natural persons) and
`conflict_legal` need no open term. Where the court makes no forecast of new offences, the ban on a natural person is not even allowed
(`conflict_without_forecast`, which takes that as a hypothesis).

**The reading not taken.** ZP čl. 28 st. 1 has laws lay protective measures down, and čl. 30 speaks of measures 'za koje je propisano da će se izreći
u određenom trajanju'. If the court's power gave way where a special law orders the measure, nothing would collide (`no_conflict_if_law_may_order`).
Against it: čl. 32 st. 2 reserves other rules of the special law for the responsible person, st. 3 and 4 do not.

**Left out.** The responsible person, for whom čl. 32 st. 2 yields to the special law; and the person entrusted with running the shop, who may be
one. The length: both laws have bans of three to six months, so it is no part of the conflict.

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect
in the framework only within one order; a cantonal law outside the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2893

/-- The offender, among the persons of ŽZH čl. 21 st. 1. -/
inductive Offender where
  /-- 'gospodarsko društvo ili druga pravna osoba'. -/
  | legalPerson
  /-- 'osoba koja obavlja samostalnu poslovnu djelatnost', a natural person. -/
  | shopOwner
  /-- 'odgovorna osoba u pravnoj osobi', 'osoba kojoj je povjereno vođenje radnje'. -/
  | responsible
  deriving Repr, DecidableEq

/-- The offence, by the provision of the ŽZH. -/
inductive Offence where
  /-- Čl. 10 tač. h: loud music in public. -/
  | cl10h
  /-- Čl. 11 tač. a: a fight. -/
  | cl11a
  /-- Čl. 11 tač. b: gambling in public. -/
  | cl11b
  /-- Čl. 12 tač. a: hindering or disobeying officials. -/
  | cl12a
  /-- Čl. 12 tač. f: alcohol to a minor (fined for businesses by čl. 16). -/
  | cl12f
  /-- Čl. 14: no measures to keep order on the premises, no report to the police. -/
  | cl14
  /-- Čl. 18: not stopping the music on a police order. -/
  | cl18
  /-- Any other offence of the act. -/
  | other
  deriving Repr, DecidableEq

/-- The offences of ŽZH čl. 21 st. 2. -/
def Listed (o : Offence) : Prop := o ≠ .other

/-- A court's decision on an offender found responsible. -/
structure Sentencing where
  offender : Offender
  offence : Offence
  /-- A penalty is imposed ('prilikom izricanja kazni'). -/
  penaltyImposed : Bool
  /-- An earlier offence for which the offender was punished by a final decision within the last two years. -/
  earlier : Option Offence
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

def cantonalSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09", article := "čl. 21 st. 2" }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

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

/-- ŽZH čl. 21 st. 2 (quoted above). Conditions: a person of st. 2, a penalty for a listed offence, an earlier final punishment for one of the listed
offences within two years. Compliant: a ban of up to six months. -/
def mandatory : Norm Sentencing Decision :=
  { source := cantonalSource
    enacted := 20090326
    scope := fun s => Listed s.offence ∧ s.penaltyImposed = true ∧ ∃ o, s.earlier = some o ∧ Listed o
    deontic := .duty fun _ d => ∃ m, d = .ban m ∧ 0 < m ∧ m ≤ 6 }

/-- ZP čl. 113 st. 2: the ZP applies where other laws in the Federation are contrary to it. -/
def clause (src : Source) : Prop :=
  src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"

/-- ZP čl. 32 st. 3 (quoted above). Conditions: an adult natural person, not a responsible person (st. 2), who committed the offence while performing
the activity. Allowed: no ban; or, if the court makes the forecast, a ban of three months to a year. -/
def courtMayNatural : Norm Sentencing Decision :=
  { source := federalSource "čl. 32 st. 3"
    enacted := 20140814
    scope := fun s => s.offender = .shopOwner ∧ s.whilePerforming = true ∧ s.adult = true
    overrides := clause
    deontic := .permission fun s d => d = .noBan ∨ (forecast.Holds s ∧ ∃ m, d = .ban m ∧ 3 ≤ m ∧ m ≤ 12) }

/-- ZP čl. 32 st. 4 (quoted above). Condition: a legal person. Allowed: no ban; or, if the court finds it suitable, a ban of up to six months. -/
def courtMayLegal : Norm Sentencing Decision :=
  { source := federalSource "čl. 32 st. 4"
    enacted := 20140814
    scope := fun s => s.offender = .legalPerson
    overrides := clause
    deontic := .permission fun s d => d = .noBan ∨ (suitable.Holds s ∧ ∃ m, d = .ban m ∧ 0 < m ∧ m ≤ 6) }

/-- A café owner fined for serving alcohol to a minor (čl. 12 tač. f, čl. 16), finally punished for the same a year before. -/
def cafeOwner : Sentencing :=
  { offender := .shopOwner, offence := .cl12f, penaltyImposed := true, earlier := some (.cl12f), whilePerforming := true, adult := true }

/-- A company in the same position. -/
def company : Sentencing := { cafeOwner with offender := .legalPerson }

theorem mandatory_applies (o : Offender) : mandatory.applies { cafeOwner with offender := o } :=
  Norm.applies_of_no_exceptions rfl ⟨by show Offence.cl12f ≠ .other; decide, rfl, .cl12f, rfl, by show Offence.cl12f ≠ .other; decide⟩

/-- The witness in words: a café owner is fined for serving alcohol to a minor and was finally punished for the same a year before. ZP čl. 32 st. 3
lets the court leave the ban on the activity out; ŽZH čl. 21 st. 2 orders it. -/
theorem conflict : GenuineConflict courtMayNatural mandatory :=
  ⟨cafeOwner,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_applies .shopOwner,
      .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same for a company: ZP čl. 32 st. 4 against ŽZH čl. 21 st. 2. -/
theorem conflict_legal : GenuineConflict courtMayLegal mandatory :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, mandatory_applies .legalPerson,
      .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## The limit of the power -/

/-- ZP čl. 32 st. 3 as the limit it sets the court: a ban only with the forecast, for three months to a year. -/
def banOnlyWithForecast : Norm Sentencing Decision :=
  { courtMayNatural with deontic := .duty fun s d => ∀ m, d = .ban m → forecast.Holds s ∧ 3 ≤ m ∧ m ≤ 12 }

/-- Where the court finds no danger of new offences, one law orders the ban and the other forbids it. -/
theorem conflict_without_forecast (h : ¬ forecast.Holds cafeOwner) : GenuineConflict banOnlyWithForecast mandatory :=
  ⟨cafeOwner,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_applies .shopOwner, fun _ ⟨hb, m, hd, _⟩ => h (hb m hd).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Where the court does find it, a ban of three months honours both, so the lengths do not collide. -/
theorem shared_ban (h : forecast.Holds cafeOwner) :
    (∀ m, Decision.ban 3 = .ban m → forecast.Holds cafeOwner ∧ 3 ≤ m ∧ m ≤ 12) ∧ ∃ m, Decision.ban 3 = .ban m ∧ 0 < m ∧ m ≤ 6 :=
  ⟨fun m hm => by cases hm; exact ⟨h, by decide, by decide⟩, 3, rfl, by decide, by decide⟩

/-! ## The reading not taken -/

/-- The court's power if it gave way wherever a law orders the measure (čl. 28 st. 1 and čl. 30 so read). -/
def givingWay (n : Norm Sentencing Decision) : Norm Sentencing Decision :=
  { n with exceptions := [{ source := federalSource "čl. 28 st. 1", holds := mandatory.scope }] }

theorem no_conflict_if_law_may_order (n : Norm Sentencing Decision) : ¬ GenuineConflict (givingWay n) mandatory :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1

end BihLaw.Findings.Bih2893
