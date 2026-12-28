import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2910: ban on catering after a repeated public order offence, mandatory (KS čl. 10 st. 3) vs left to the court (FBiH Zakon o prekršajima čl. 32 st. 3–4)

Formalized in MH-2683, on the shape of BIH-1600, BIH-1779, BIH-2795 and BIH-2893.

**The cantonal law** ("KS"): Zakon o prekršajima protiv javnog reda i mira, Službene novine Kantona Sarajevo 18/07, 7/08, 34/20, of 24. 5. 2007, in force on the eighth day after
publication (čl. 16): 1. 6. 2007. 34/20 changed st. 2 only (tač. m).
* čl. 10 st. 2: 'Preduzeću ili drugom pravnom licu ili imaocu radnje koja se bavi ugostiteljskom djelatnošću, njihovom odgovornom licu ili licu kome je
  povjereno vođenje radnje, za prekršaje iz člana 8. stav (3) tačka h), stav (4) tač. a) i c), stav (5) tač. a), d), i) i m) i člana 9. stav (4) ovog
  zakona može se izreći zaštitna mjera zabrane vršenja ugostiteljske djelatnosti u periodu do šest mjeseci.'
* čl. 10 st. 3: 'Ako se prilikom izricanja kazni za prekršaje iz čl. 8. stav (3) tačka h), stav (4) tač. a) i c), stav (5) tačka d) i i) i člana 9.
  stav (4) ovog zakona utvrdi da je lice iz stava (2) ovog člana u toku posljednje dvije godine bilo kažnjeno pravosnažnom odlukom za neki od
  prekršaja predviđen u navedenim članovima, tom licu će se obavezno izreći zaštitna mjera iz stava (2) ovog člana.' Its list leaves out st. 5 tač. a
  and m, for which the ban stays a choice.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left čl. 32 and 113 alone).
* čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv,
  djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati
  počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine …'
* čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci koja se ukažu odgovarajućim u
  sprečavanju budućeg činjenja prekršaja.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The ZP lets the court leave the ban out in every case; the cantonal law orders it ('obavezno'). `conflict` (natural persons) and
`conflict_legal` need no open term. Where the court makes no forecast of new offences, the ban on a natural person is not even allowed
(`conflict_without_forecast`, which takes that as a hypothesis).

**The reading not taken.** ZP čl. 28 st. 1 has laws lay protective measures down, and čl. 30 speaks of measures 'za koje je propisano da će se izreći
u određenom trajanju'. If the court's power gave way where a special law orders the measure, nothing would collide (`no_conflict_if_law_may_order`).
Against it: čl. 32 st. 2 reserves other rules of the special law for the responsible person, st. 3 and 4 do not.

**Left out.** The responsible person, for whom čl. 32 st. 2 yields to the special law; and the person entrusted with running the shop, who may be
one. The length: both laws have bans of three to six months, so it is no part of the conflict. That measures can also be imposed where no penalty is
(st. 5) leaves st. 3 alone, which speaks of the imposing of a penalty.

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect
in the framework only within one order; a cantonal law outside the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2910

/-- The offender, among the persons of KS čl. 10 st. 2. -/
inductive Offender where
  /-- 'preduzeće ili drugo pravno lice'. -/
  | legalPerson
  /-- 'imalac radnje', a natural person. -/
  | shopOwner
  /-- 'odgovorno lice', 'lice kome je povjereno vođenje radnje'. -/
  | responsible
  deriving Repr, DecidableEq

/-- The offence, by the provision of the KS law. -/
inductive Offence where
  /-- Čl. 8 st. 3 tač. h: gambling, or letting a person under 18 gamble. -/
  | st3h
  /-- Čl. 8 st. 4 tač. a: alcohol to a drunk person, a minor or a person with a mental illness. -/
  | st4a
  /-- Čl. 8 st. 4 tač. c: needless noise in public. -/
  | st4c
  /-- Čl. 8 st. 5 tač. d: not obeying an order that closes or limits a place. -/
  | st5d
  /-- Čl. 8 st. 5 tač. i: taking drugs in public. -/
  | st5i
  /-- Čl. 9 st. 4: no measures to keep order on the premises, no report to the police. -/
  | cl9st4
  /-- Any other offence of the act. -/
  | other
  deriving Repr, DecidableEq

/-- The offences of KS čl. 10 st. 3. -/
def Listed (o : Offence) : Prop := o ≠ .other

/-- A court's decision on an offender found responsible. -/
structure Sentencing where
  offender : Offender
  offence : Offence
  /-- The business is in catering (st. 2). -/
  catering : Bool
  /-- A penalty is imposed ('prilikom izricanja kazni'). -/
  penaltyImposed : Bool
  /-- An earlier offence for which the offender was punished by a final decision within the last two years. -/
  earlier : Option Offence
  /-- Committed 'vršeći takav poziv, djelatnost ili dužnost' (ZP čl. 32 st. 3). -/
  whilePerforming : Bool
  /-- At least 18: ZP čl. 40 st. 1 does not list čl. 32 among the articles applied to minors. No part for a legal person. -/
  adult : Bool
  deriving Repr

/-- What the court does about the ban on catering. -/
inductive Decision where
  | noBan
  | ban (months : Nat)
  deriving Repr, DecidableEq

def cantonalSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prekršajima protiv javnog reda i mira",
    gazette := "Službene novine Kantona Sarajevo 18/07, 7/08, 34/20", article := "čl. 10 st. 3" }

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

/-- KS čl. 10 st. 3 (quoted above). Conditions: a person of st. 2 (the business is in catering), a penalty for a listed offence, an earlier final punishment for one of the listed
offences within two years (the narrow reading of the last words: a listed offence, not any offence of those articles). Compliant: a ban of up to six months. -/
def mandatory : Norm Sentencing Decision :=
  { source := cantonalSource
    enacted := 20070601
    scope := fun s => Listed s.offence ∧ s.catering = true ∧ s.penaltyImposed = true ∧ ∃ o, s.earlier = some o ∧ Listed o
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

/-- A café owner fined for serving alcohol to a minor (čl. 8 st. 4 tač. a), finally punished for the same a year before. -/
def cafeOwner : Sentencing :=
  { offender := .shopOwner, offence := .st4a, catering := true, penaltyImposed := true, earlier := some .st4a, whilePerforming := true, adult := true }

/-- A catering company in the same position (čl. 9 st. 2). -/
def company : Sentencing := { cafeOwner with offender := .legalPerson }

theorem mandatory_applies (o : Offender) : mandatory.applies { cafeOwner with offender := o } :=
  Norm.applies_of_no_exceptions rfl ⟨by show Offence.st4a ≠ .other; decide, rfl, rfl, .st4a, rfl, by show Offence.st4a ≠ .other; decide⟩

/-- The witness in words: a café owner is fined for serving alcohol to a minor and was finally punished for the same a year before. ZP čl. 32 st. 3
lets the court leave the ban on the activity out; KS čl. 10 st. 3 orders it. -/
theorem conflict : GenuineConflict courtMayNatural mandatory :=
  ⟨cafeOwner,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_applies .shopOwner,
      .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same for a company: ZP čl. 32 st. 4 against KS čl. 10 st. 3. -/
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

end BihLaw.Findings.Bih2910
