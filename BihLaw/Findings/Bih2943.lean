import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2943: ban on the activity for weapons misdemeanours of companies and entrepreneurs in Hercegovačko-neretvanski kanton, ordered for six months (HNK weapons law čl. 69 st. 4) vs left to the court (FBiH Zakon o prekršajima čl. 32 st. 3 and 4)

Formalized in MH-2687, on the shape of BIH-2885 and BIH-2941.

**The cantonal law** ("HNK"): Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu, Službene novine Hercegovačko-neretvanskog kantona 5/17,
5/20 (5/20 leaves čl. 69 alone).
* čl. 69 st. 1: 'Novčanom kaznom od 10.000,00 do 25.000,00 KM kaznit će pravno lice, ako: … b) ne obavijesti nadležni organ o prodaji oružja i municije u
  propisanom roku (član 29. stav (2)); … t) radi popravljanja i prepravljanja primi oružje za koje nije izdata odgovarajuća isprava (član 56.); …'
* čl. 69 st. 3: 'Za prekršaje iz stava (1) ovog člana kaznit će se novčanom kaznom od 2.000,00 KM do 3.000,00 KM odgovorno lice u pravnoj osobi i
  poduzenik.' (so printed; the heading has 'pravnog lica i poduzetnika')
* čl. 69 st. 4: 'Za prekršaje iz stava (1) ovog člana, uz novčanu kaznu, izriče se i zaštitna mjera zabrane obavljanja djelatnosti prometa, popravljanja i
  prepravljanja oružja ili vođenja civilnog strelišta, u trajanju od šest mjeseci.'
* čl. 29 st. 2: the authorised dealer reports a sale 'u roku od osam dana od dana prodaje'. Čl. 56: 'Pravno lice i poduzetnik iz člana 55. … može primiti
  radi popravljanja i prepravljanja samo oružje za koje je izdata odgovarajuća isprava o oružju.'

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left čl. 32 and 113 alone).
* čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv,
  djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati
  počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine …'
* čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci koja se ukažu odgovarajućim u
  sprečavanju budućeg činjenja prekršaja.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The ZP lets the court leave the ban out in every case; the HNK law orders it. `conflict` (a company) and `conflict_entrepreneur` need
no open term. Where the court finds no danger of new offences, or no ban suitable, the ban is not even allowed (`conflict_without_forecast`,
`conflict_if_unsuitable`, which take that as a hypothesis).

**The length.** Six months lie within both ranges of the ZP, so a ban of six months honours both laws (`shared_ban`). The fixed length collides only with the
court's power to choose a shorter one, where it finds a ban suitable (`conflict_length`). `conflict` does not rest on it.

**Readings.**
* 'Izriče se' is read as an order: the measure 'is imposed' beside the fine, without 'može'. The doubt is stronger here than in the sister findings:
  čl. 65 st. 3, 66 st. 2 and 67 st. 2 of the same law write 'obavezno' ('obvezno') 'se izriče', čl. 68 to 70 do not, and nowhere does the law write 'može se
  izreći' for a contrast. Against a mere naming: čl. 68 st. 2, 69 st. 2 and 70 st. 2 pick out by letter the misdemeanours for which the measure 'izriče se',
  and st. 4 fixes the length. On the other reading nothing collides (`no_conflict_if_only_named`).
* ZP čl. 28 st. 1 has laws lay protective measures down, and čl. 30 speaks of measures 'za koje je propisano da će se izreći u određenom trajanju'. If the
  court's power gave way wherever a law orders the measure, nothing would collide (`no_conflict_if_law_may_order`). Against it: čl. 32 st. 2 reserves
  other rules of the special law for the responsible person, st. 3 and 4 do not.
* An entrepreneur ('poduzetnik') is a natural person here: the HNK law names them beside the 'pravno lice' throughout, ZP čl. 2 st. 6 knows only natural and
  legal persons as offenders, and the FBiH Zakon o obrtu i srodnim djelatnostima (75/21) čl. 2 tač. b calls the craftsman a 'fizičko lice'. ZP čl. 22
  st. 4 and 6 name those who run a trade apart for the amount of the fine only. `conflict` does not need this.
* St. 4 covers the entrepreneur, whom st. 3 fines 'za prekršaje iz stava (1)'. `conflict` does not need this either.

**Left out.** The responsible person, for whom ZP čl. 32 st. 2 gives way to the special law. The taking of the weapons (st. 2). The ministry's own power to
ban the activity in supervision (čl. 62 st. 1 tač. b, c), which is no sanction of the court.

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect
in the framework only within one order; a cantonal law outside the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2943

inductive Offender where
  | legalPerson
  /-- 'poduzetnik', a natural person who runs a business. -/
  | entrepreneur
  /-- 'odgovorno lice u pravnoj osobi'. -/
  | responsible
  /-- Any other natural person. -/
  | citizen
  deriving Repr, DecidableEq

/-- The misdemeanour. -/
inductive Offence where
  /-- čl. 69 st. 1 tač. b: a sale not reported in time. -/
  | saleNotReported
  /-- čl. 69 st. 1 tač. t: a weapon without a document taken in for repair. -/
  | repairWithoutDocument
  /-- Any other item of čl. 69 st. 1. -/
  | otherOf69
  /-- A misdemeanour of another article (čl. 66 to 68, 70). -/
  | elsewhere
  deriving Repr, DecidableEq

/-- A court's decision on an offender found responsible. -/
structure Sentencing where
  offender : Offender
  offence : Offence
  /-- A fine is imposed ('uz novčanu kaznu'). -/
  fined : Bool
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
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20", article := "čl. 69 st. 4" }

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

/-- ZP čl. 32 st. 3 (quoted above). Conditions: an adult natural person who committed the misdemeanour while performing the activity (the responsible
person has st. 1 and 2). Allowed: no ban; or, if the court makes the forecast, a ban of three months to a year. -/
def courtMayNatural : Norm Sentencing Decision :=
  { source := federalSource "čl. 32 st. 3"
    enacted := 20140814
    scope := fun s => (s.offender = .entrepreneur ∨ s.offender = .citizen) ∧ s.whilePerforming = true ∧ s.adult = true
    overrides := clause
    deontic := .permission fun s d => d = .noBan ∨ (forecast.Holds s ∧ ∃ m, d = .ban m ∧ 3 ≤ m ∧ m ≤ 12) }

/-- ZP čl. 32 st. 4 as the limit it sets the court: a ban only where suitable, for at most six months. -/
def banOnlyIfSuitable : Norm Sentencing Decision :=
  { courtMayLegal with deontic := .duty fun s d => ∀ m, d = .ban m → suitable.Holds s ∧ 0 < m ∧ m ≤ 6 }

/-- ZP čl. 32 st. 3 as the limit it sets the court: a ban only with the forecast, for three months to a year. -/
def banOnlyWithForecast : Norm Sentencing Decision :=
  { courtMayNatural with deontic := .duty fun s d => ∀ m, d = .ban m → forecast.Holds s ∧ 3 ≤ m ∧ m ≤ 12 }

/-- HNK čl. 69 st. 4 (quoted above), in force 15. 6. 2017. Conditions: a misdemeanour of st. 1, by a legal person (st. 1) or an entrepreneur (st. 3), and a
fine. Compliant: a ban of six months. -/
def mandatory : Norm Sentencing Decision :=
  { source := cantonalSource
    enacted := 20170615
    scope := fun s => (s.offender = .legalPerson ∨ s.offender = .entrepreneur) ∧ s.offence ≠ .elsewhere ∧ s.fined = true
    deontic := .duty fun _ d => d = .ban 6 }

/-- A company that trades in weapons reported a sale on the ninth day (čl. 69 st. 1 tač. b, čl. 29 st. 2), and is fined. -/
def company : Sentencing :=
  { offender := .legalPerson, offence := .saleNotReported, fined := true, whilePerforming := true, adult := true }

/-- A gunsmith, an entrepreneur, took in for repair a weapon without a document (čl. 69 st. 1 tač. t, čl. 56), and is fined under st. 3. -/
def gunsmith : Sentencing :=
  { offender := .entrepreneur, offence := .repairWithoutDocument, fined := true, whilePerforming := true, adult := true }

theorem mandatory_company : mandatory.applies company :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, fun h => Offence.noConfusion h, rfl⟩

theorem mandatory_gunsmith : mandatory.applies gunsmith :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, fun h => Offence.noConfusion h, rfl⟩

/-- The witness in words: a company that trades in weapons is fined for reporting a sale a day late. ZP čl. 32 st. 4 lets the court leave the ban on the
activity out; HNK čl. 69 st. 4 orders it. -/
theorem conflict : GenuineConflict courtMayLegal mandatory :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, mandatory_company, .noBan, Or.inl rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same for an entrepreneur: ZP čl. 32 st. 3 against HNK čl. 69 st. 4. -/
theorem conflict_entrepreneur : GenuineConflict courtMayNatural mandatory :=
  ⟨gunsmith,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, mandatory_gunsmith, .noBan, Or.inl rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## The limit of the power -/

/-- Where the court finds a ban on the company unsuitable, one law orders it and the other forbids it. -/
theorem conflict_if_unsuitable (h : ¬ suitable.Holds company) : GenuineConflict banOnlyIfSuitable mandatory :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, mandatory_company, fun _ hc => h (hc.1 6 hc.2).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same where the court finds no danger of new offences by the entrepreneur. -/
theorem conflict_without_forecast (h : ¬ forecast.Holds gunsmith) : GenuineConflict banOnlyWithForecast mandatory :=
  ⟨gunsmith,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, mandatory_gunsmith, fun _ hc => h (hc.1 6 hc.2).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## The length -/

/-- Where the court makes the forecast, or finds the ban suitable, six months honour both laws. -/
theorem shared_ban (s : Sentencing) :
    (suitable.Holds s → ∀ m, Decision.ban 6 = .ban m → suitable.Holds s ∧ 0 < m ∧ m ≤ 6) ∧
      (forecast.Holds s → ∀ m, Decision.ban 6 = .ban m → forecast.Holds s ∧ 3 ≤ m ∧ m ≤ 12) :=
  ⟨fun h m hm => by cases hm; exact ⟨h, by decide, by decide⟩, fun h m hm => by cases hm; exact ⟨h, by decide, by decide⟩⟩

/-- The ZP's rule on the length alone: where the court bans a legal person, it may choose any length up to six months. -/
def courtChoosesLength : Norm Sentencing Decision :=
  { courtMayLegal with deontic := .permission fun s d => suitable.Holds s ∧ ∃ m, d = .ban m ∧ 0 < m ∧ m ≤ 6 }

/-- If the court finds a ban on the company suitable, the ZP allows one of two months, the HNK law only one of six. -/
theorem conflict_length (h : suitable.Holds company) : GenuineConflict courtChoosesLength mandatory :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, mandatory_company, .ban 2, ⟨h, 2, rfl, by decide, by decide⟩,
      fun h => absurd h (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## The readings not taken -/

/-- HNK čl. 69 st. 4 if 'izriče se' only named the measure and its length and left the decision to the court: no ban, or one of six months. -/
def onlyNamed : Norm Sentencing Decision :=
  { mandatory with deontic := .permission fun _ d => d = .noBan ∨ d = .ban 6 }

/-- Then nothing collides with the court's powers: two permissions. -/
theorem no_conflict_if_only_named :
    ¬ GenuineConflict courtMayLegal onlyNamed ∧ ¬ GenuineConflict courtMayNatural onlyNamed :=
  ⟨fun ⟨_, h, _⟩ => h.2.2, fun ⟨_, h, _⟩ => h.2.2⟩

/-- The court's power if it gave way wherever a law orders the measure (ZP čl. 28 st. 1 and čl. 30 so read). -/
def givingWay (n : Norm Sentencing Decision) : Norm Sentencing Decision :=
  { n with exceptions := [{ source := federalSource "čl. 28 st. 1", holds := mandatory.scope }] }

theorem no_conflict_if_law_may_order (n : Norm Sentencing Decision) : ¬ GenuineConflict (givingWay n) mandatory :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1

end BihLaw.Findings.Bih2943
