import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2917: repeated weapons misdemeanour in Kanton Sarajevo: ban on the activity obligatory (Zakon o nabavljanju, držanju i nošenju oružja i municije čl. 79 st. 4) vs left to the court (FBiH Zakon o prekršajima čl. 32 st. 3–4)

Formalized in MH-2043, on the shape of BIH-2782.

**The cantonal law** ("KS"): Službene novine Kantona Sarajevo 18/26.
* čl. 79 st. 1: 'Novčanom kaznom od 10.000,00 do 20.000,00 KM kaznit će se za prekršaj: … u) pravno lice i obrtnik koji se bave popravljanjem i prepravljanjem oružja,
  koji postupe suprotno odredbama člana 59. ovog zakona; …'. Čl. 59 st. 1: only a weapon with a valid document may be taken in for repair.
* čl. 79 st. 3 (any such misdemeanour): 'može se izreći i zaštitna mjera zabrane vršenja djelatnosti u trajanju do šest mjeseci'.
* čl. 79 st. 4: 'a za ponovljene prekršaje iz stava (1) tač. b), c), d), g), k), n), r), s), t), u), v), z), aa), bb), cc), dd) i ee) obavezno se izriče i zaštitna mjera
  zabrane vršenja djelatnosti u trajanju do šest mjeseci.'
* čl. 5 st. 1 tač. d item 5: '"obrtnik" je fizičko lice koje obavlja djelatnost u svoje ime i za svoj račun …'.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25.
* čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv,
  djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati
  počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine …'
* čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci koja se ukažu odgovarajućim u
  sprečavanju budućeg činjenja prekršaja.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The ZP lets the court leave the ban out in every case; the KS law orders it for a repeated misdemeanour ('obavezno se izriče'). `conflict` (a craftsman) and
`conflict_legal` (a company) need no open term. Where the court makes no forecast of new offences, the ban on a craftsman is not even allowed
(`conflict_without_forecast`, which takes that as a hypothesis).

**A craftsman is a 'fizičko lice' of čl. 32 st. 3.** ZP čl. 2 st. 6 knows only natural and legal persons as offenders, and the KS law itself calls the
craftsman a natural person. ZP čl. 22 st. 4 and 6 name the craftsman apart for the amount of the fine only.

**The readings not taken.** (1) That 'obavezno' only names the measure and leaves the conditions to the ZP: st. 3 and 4 of one article set 'može se izreći' against
'obavezno se izriče', so st. 4 takes the choice away. (2) ZP čl. 28 st. 1 has laws lay protective measures down, and čl. 30 speaks of measures 'za koje je propisano da će
se izreći u određenom trajanju'. If the court's power gave way where a special law orders the measure, nothing would collide (`no_conflict_if_law_may_order`).
Against it: čl. 32 st. 2 reserves other rules of the special law for the responsible person, st. 3 and 4 do not.

**Left out.** The length: a ban of three to six months honours both laws (`shared_ban`), so 'do šest mjeseci' is no part of the conflict. When a misdemeanour is
'ponovljen': the law does not define it; the witness was finally fined for the same item before. The first misdemeanour, where the court may choose
(`first_offence_free`). The responsible person (čl. 79 st. 2), whom st. 4 does not name.

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect
in the framework only within one order; a cantonal law outside the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2917

inductive Offender where
  /-- 'pravno lice'. -/
  | legalPerson
  /-- 'obrtnik', a natural person. -/
  | craftsman
  deriving Repr, DecidableEq

/-- The items of KS čl. 79 st. 1 for which st. 4 orders the ban; `other` is any other item. -/
inductive Item where
  | b | c | d | g | k | n | r | s | t | u | v | z | aa | bb | cc | dd | ee | other
  deriving Repr, DecidableEq

/-- A court's decision on an offender found responsible for a misdemeanour of KS čl. 79 st. 1. -/
structure Sentencing where
  offender : Offender
  item : Item
  /-- 'Ponovljeni prekršaj': the offender was finally fined for the same misdemeanour before. -/
  repeated : Bool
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
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Kantona Sarajevo 18/26", article := "čl. 79 st. 4" }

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

/-- KS čl. 79 st. 4 (quoted above). Conditions: a listed misdemeanour, repeated. Compliant: a ban of up to six months. -/
def mandatory : Norm Sentencing Decision :=
  { source := cantonalSource
    enacted := 20260515
    scope := fun s => s.item ≠ .other ∧ s.repeated = true
    deontic := .duty fun _ d => ∃ m, d = .ban m ∧ 0 < m ∧ m ≤ 6 }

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

/-- A gunsmith, a craftsman, took in for repair a weapon without a document (tač. u), for the second time. -/
def gunsmith : Sentencing := { offender := .craftsman, item := .u, repeated := true, whilePerforming := true, adult := true }

/-- A company that repairs weapons did the same. -/
def company : Sentencing := { offender := .legalPerson, item := .u, repeated := true, whilePerforming := true, adult := true }

theorem mandatory_gunsmith : mandatory.applies gunsmith := Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩

theorem mandatory_company : mandatory.applies company := Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩

/-- The witness in words: a gunsmith is fined for the second time for taking in a weapon without a document. ZP čl. 32 st. 3 lets the court leave the ban on the activity out;
KS čl. 79 st. 4 orders it. -/
theorem conflict : GenuineConflict courtMayNatural mandatory :=
  ⟨gunsmith,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_gunsmith, .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same for a company: ZP čl. 32 st. 4 against KS čl. 79 st. 4. -/
theorem conflict_legal : GenuineConflict courtMayLegal mandatory :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, mandatory_company, .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- For a misdemeanour that is not repeated st. 4 orders nothing. -/
theorem first_offence_free (n : Norm Sentencing Decision) (s : Sentencing) (h : s.repeated = false) : ¬ Collide n mandatory s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-! ## The limit of the power -/

/-- ZP čl. 32 st. 3 as the limit it sets the court: a ban only with the forecast, for three months to a year. -/
def banOnlyWithForecast : Norm Sentencing Decision :=
  { courtMayNatural with deontic := .duty fun s d => ∀ m, d = .ban m → forecast.Holds s ∧ 3 ≤ m ∧ m ≤ 12 }

/-- Where the court finds no danger of new offences, one law orders the ban and the other forbids it. -/
theorem conflict_without_forecast (h : ¬ forecast.Holds gunsmith) : GenuineConflict banOnlyWithForecast mandatory :=
  ⟨gunsmith,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_gunsmith, fun _ ⟨hb, m, hd, _⟩ => h (hb m hd).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Where the court does find it, a ban of three months honours both, so the lengths do not collide. -/
theorem shared_ban (h : forecast.Holds gunsmith) :
    (∀ m, Decision.ban 3 = .ban m → forecast.Holds gunsmith ∧ 3 ≤ m ∧ m ≤ 12) ∧ ∃ m, Decision.ban 3 = .ban m ∧ 0 < m ∧ m ≤ 6 :=
  ⟨fun m hm => by cases hm; exact ⟨h, by decide, by decide⟩, 3, rfl, by decide, by decide⟩

/-! ## The reading not taken -/

/-- The court's power if it gave way wherever a law orders the measure (čl. 28 st. 1 and čl. 30 so read). -/
def givingWay (n : Norm Sentencing Decision) : Norm Sentencing Decision :=
  { n with exceptions := [{ source := federalSource "čl. 28 st. 1", holds := mandatory.scope }] }

theorem no_conflict_if_law_may_order (n : Norm Sentencing Decision) : ¬ GenuineConflict (givingWay n) mandatory :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1

end BihLaw.Findings.Bih2917
