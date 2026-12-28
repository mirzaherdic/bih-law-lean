import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2918: weapons misdemeanour of a dealer in Bosansko-podrinjski kanton: ban on the activity always, for six months (Закон о набављању, држању и ношењу оружја и муниције čl. 76 st. 3, čl. 77 st. 3) vs left to the court (FBiH Zakon o prekršajima čl. 29 st. 2, čl. 32 st. 3–4)

Formalized in MH-2043, on the shape of BIH-2782.

**The cantonal law** ("BPK"): Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23 (čl. 76 and 77 are of 10/17, in force 26. 10. 2017; the amending
laws leave them alone).
* čl. 77 st. 1: 'Новчаном казном од 5.000,00 до 10.000,00 КМ казниће се за прекршај: … ј) овлаштени трговац оружја који прода муницију лицу које нема важећу исправу о
  оружју …'. St. 3: 'а за прекршаје из става (1) тачка ј) изрећи ће се и заштитна мјера забране вршења дјелатности у трајању од шест мјесеци.'
* čl. 76 st. 3: 'а за прекршаје из става (1) тачке б), ц), г), и), у), в), з), аа), цц), дд), ее), фф) и изрећи ће се и заштитна мјера забране вршења дјелатности у трајању од шест
  мјесеци.'
* čl. 5 tač. б) item 14: an authorised dealer is a 'правно лице или подузетник'; item 13: '“Самостални подузетник” је физичко лице које на основу посебних прописа обавља
  регистровану дјелатност'.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25.
* čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv,
  djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati
  počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine …'
* čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci koja se ukažu odgovarajućim u
  sprečavanju budućeg činjenja prekršaja.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

* čl. 29 st. 2: 'Trajanje zaštitne mjere predstavlja najkraći period potreban da se okrivljeni spriječi da počini sličan prekršaj, kao što je određeno od suda, …'

**The collision.** The ZP lets the court leave the ban out in every case; the BPK law orders it ('изрећи ће се'), already for a first misdemeanour. `conflict` (an entrepreneur) and
`conflict_legal` (a company) need no open term. Where the court makes no forecast of new offences, the ban on an entrepreneur is not even allowed
(`conflict_without_forecast`, a hypothesis). **The length** collides too: the BPK law fixes six months, and ZP čl. 29 st. 2 orders the shortest period that is needed, 'kao što je određeno od
suda'. Where the court finds two months enough, no ban honours both (`conflict_length`, a hypothesis). Unlike in BIH-2782, where the law says 'do šest mjeseci'.

**An entrepreneur is a 'fizičko lice' of čl. 32 st. 3.** ZP čl. 2 st. 6 knows only natural and legal persons as offenders, and the BPK law itself calls the
entrepreneur a natural person. ZP čl. 22 st. 4 and 6 name craftsmen apart for the amount of the fine only.

**The reading not taken.** ZP čl. 28 st. 1 has laws lay protective measures down, and čl. 30 speaks of measures 'za koje je propisano da će se izreći
u određenom trajanju', the very shape of the BPK rule. If the court's power gave way where a special law orders the measure, nothing would collide
(`no_conflict_if_law_may_order`). Against it: čl. 32 st. 2 reserves other rules of the special law for the responsible person, st. 3 and 4 do not, and čl. 12 st. 2 lets
lawmakers lay measures down only 'u granicama koje određuje ovaj zakon'.

**Left out.** The responsible person (čl. 76 and 77 st. 2), whom st. 3 does not name.

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect
in the framework only within one order; a cantonal law outside the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2918

inductive Offender where
  /-- 'правно лице'. -/
  | legalPerson
  /-- 'подузетник', a natural person. -/
  | craftsman
  deriving Repr, DecidableEq

/-- The misdemeanours for which the BPK law orders the ban: the twelve items of čl. 76 st. 3 (Latin letters here) and item ј) of čl. 77 st. 1; `other` is any other. -/
inductive Item where
  | b | c | g | i | u | v | z | aa | cc | dd | ee | ff
  | j77
  | other
  deriving Repr, DecidableEq

/-- A court's decision on an offender found responsible for a misdemeanour of BPK čl. 76 or 77. -/
structure Sentencing where
  offender : Offender
  item : Item
  /-- Committed 'vršeći takav poziv, djelatnost ili dužnost' (ZP čl. 32 st. 3). -/
  whilePerforming : Bool
  /-- At least 18: ZP čl. 40 st. 1 does not list čl. 32 among the articles applied to minors. No part for a legal person. -/
  adult : Bool
  deriving Repr, DecidableEq

/-- What the court does about the ban on the activity. -/
inductive Decision where
  | noBan
  | ban (months : Nat)
  deriving Repr, DecidableEq

def cantonalSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о набављању, држању и ношењу оружја и муниције",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23", article := "čl. 76 st. 3, čl. 77 st. 3" }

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

/-- That two months are 'najkraći period potreban'. -/
def twoMonthsEnough : OpenTerm Sentencing :=
  { term := "najkraći period potreban da se okrivljeni spriječi da počini sličan prekršaj"
    source := federalSource "čl. 29 st. 2"
    decidedBy := "the misdemeanour court"
    why := "the law has the court fix the period, weighing the mitigating and aggravating circumstances" }

/-- BPK čl. 76 st. 3 and čl. 77 st. 3 (quoted above). Condition: a listed misdemeanour. Compliant: a ban of six months. -/
def mandatory : Norm Sentencing Decision :=
  { source := cantonalSource
    enacted := 20171026
    scope := fun s => s.item ≠ .other
    deontic := .duty fun _ d => d = .ban 6 }

/-- ZP čl. 113 st. 2: the ZP applies where other laws in the Federation are contrary to it. -/
def clause (src : Source) : Prop :=
  src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"

/-- ZP čl. 32 st. 3 (quoted above). Conditions: an adult natural person who committed the misdemeanour while performing the activity. Allowed: no ban; or,
if the court makes the forecast, a ban of three months to a year. -/
def courtMayNatural : Norm Sentencing Decision :=
  { source := federalSource "čl. 32 st. 3"
    enacted := 20140814
    scope := fun s => s.offender = .craftsman ∧ s.whilePerforming = true ∧ s.adult = true
    overrides := clause
    deontic := .permission fun s d => d = .noBan ∨ (forecast.Holds s ∧ ∃ m, d = .ban m ∧ 3 ≤ m ∧ m ≤ 12) }

/-- ZP čl. 32 st. 4 (quoted above). Condition: a legal person. Allowed: no ban; or, if the court finds it suitable, a ban of up to six months. -/
def courtMayLegal : Norm Sentencing Decision :=
  { source := federalSource "čl. 32 st. 4"
    enacted := 20140814
    scope := fun s => s.offender = .legalPerson
    overrides := clause
    deontic := .permission fun s d => d = .noBan ∨ (suitable.Holds s ∧ ∃ m, d = .ban m ∧ 0 < m ∧ m ≤ 6) }

/-- An authorised dealer, an entrepreneur, sold ammunition once to a buyer without a weapon document (čl. 77 st. 1 tač. ј). -/
def dealer : Sentencing := { offender := .craftsman, item := .j77, whilePerforming := true, adult := true }

/-- An authorised dealer that is a company did the same. -/
def company : Sentencing := { offender := .legalPerson, item := .j77, whilePerforming := true, adult := true }

theorem mandatory_dealer : mandatory.applies dealer := Norm.applies_of_no_exceptions rfl (show Item.j77 ≠ .other by decide)

theorem mandatory_company : mandatory.applies company := Norm.applies_of_no_exceptions rfl (show Item.j77 ≠ .other by decide)

/-- The witness in words: a dealer, an entrepreneur, is fined for one sale of ammunition to a buyer without a document. ZP čl. 32 st. 3 lets the court leave the ban on the
activity out; BPK čl. 77 st. 3 orders it. -/
theorem conflict : GenuineConflict courtMayNatural mandatory :=
  ⟨dealer,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_dealer, .noBan, Or.inl rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same for a company: ZP čl. 32 st. 4. -/
theorem conflict_legal : GenuineConflict courtMayLegal mandatory :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, mandatory_company, .noBan, Or.inl rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- ZP čl. 29 st. 2 (quoted above) where two months are enough: a ban lasts no longer. -/
def shortestPeriod : Norm Sentencing Decision :=
  { source := federalSource "čl. 29 st. 2"
    enacted := 20140814
    scope := fun s => twoMonthsEnough.Holds s
    overrides := clause
    deontic := .duty fun _ d => ∀ m, d = .ban m → m ≤ 2 }

/-- Where the court finds two months enough for the company, the ZP forbids the six the BPK law orders. -/
theorem conflict_length (h : Determined [twoMonthsEnough] company) : GenuineConflict shortestPeriod mandatory :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)), mandatory_company, fun _ hc => absurd (hc.1 6 hc.2) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## The limit of the power -/

/-- ZP čl. 32 st. 3 as the limit it sets the court: a ban only with the forecast, for three months to a year. -/
def banOnlyWithForecast : Norm Sentencing Decision :=
  { courtMayNatural with deontic := .duty fun s d => ∀ m, d = .ban m → forecast.Holds s ∧ 3 ≤ m ∧ m ≤ 12 }

/-- Where the court finds no danger of new offences, one law orders the ban and the other forbids it. -/
theorem conflict_without_forecast (h : ¬ forecast.Holds dealer) : GenuineConflict banOnlyWithForecast mandatory :=
  ⟨dealer,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_dealer, fun _ ⟨hb, hd⟩ => h (hb 6 hd).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Where the court does find it and finds six months needed, a ban of six months honours both. -/
theorem shared_ban (h : forecast.Holds dealer) :
    (∀ m, Decision.ban 6 = .ban m → forecast.Holds dealer ∧ 3 ≤ m ∧ m ≤ 12) ∧ Decision.ban 6 = .ban 6 :=
  ⟨fun m hm => by cases hm; exact ⟨h, by decide, by decide⟩, rfl⟩

/-! ## The reading not taken -/

/-- The court's power if it gave way wherever a law orders the measure (čl. 28 st. 1 and čl. 30 so read). -/
def givingWay (n : Norm Sentencing Decision) : Norm Sentencing Decision :=
  { n with exceptions := [{ source := federalSource "čl. 28 st. 1", holds := mandatory.scope }] }

theorem no_conflict_if_law_may_order (n : Norm Sentencing Decision) : ¬ GenuineConflict (givingWay n) mandatory :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1

end BihLaw.Findings.Bih2918
