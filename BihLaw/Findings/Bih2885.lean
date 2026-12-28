import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2885: ban on the activity of dealers and repairers of weapons, mandatory (ŽP Zakon o oružju i streljivu čl. 63 st. 4) vs left to the court (FBiH Zakon o prekršajima čl. 32 st. 3–4)

Formalized in MH-2037, on the shape of BIH-2795 and BIH-2782.

**The cantonal law** ("ŽP"): Zakon o oružju i streljivu, Narodne novine Županije Posavske 4/18, 11/22, 8/25.
* čl. 63 st. 1: 'Novčanom kaznom od 3.000,00 do 15.000,00 KM, kaznit će se za prekršaj: … w) Pravna osoba koja se bavi prometom oružja i streljiva ako ne
  vodi evidenciju o nabavljenom i prodanom oružju i streljivu …, x) Pravna osoba ili obrtnik koji se bavi popravljanjem i prepravljanjem oružja postupe
  protivno odredbama članka 52. ovoga Zakona, …'. Most items name a legal person only; of those st. 4 lists, x), yb) and yd) name the craftsman too.
* čl. 63 st. 4: 'Za prekršaje iz stavka (1) točke a), c), d), g), h), i), j), k), l), m), n), p), r), s), t), u),v),w), x), y), yb), yd) i aa), uz
  novčanu kaznu izreći će se i zaštitna mjera zabrane obavljanja djelatnosti od 6 mjeseci.'

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25.
* čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv,
  djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati
  počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine …'
* čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci koja se ukažu odgovarajućim u
  sprečavanju budućeg činjenja prekršaja.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The ZP lets the court leave the ban out in every case; the ŽP law orders it ('izreći će se'). `conflict` (a company) and
`conflict_craftsman` need no open term. Where the court finds no danger of new offences, or no ban suitable, the ban is not even allowed
(`conflict_without_forecast`, `conflict_if_unsuitable`, which take that as a hypothesis).

**A craftsman is a 'fizičko lice' of čl. 32 st. 3.** ZP čl. 2 st. 6 knows only natural and legal persons as offenders, and the FBiH Zakon o obrtu i srodnim
djelatnostima (75/21) čl. 2 tač. b calls the craftsman a 'fizičko lice'. ZP čl. 22 st. 4 and 6 name craftsmen apart for the amount of the fine only.
`conflict` does not need this.

**The reading not taken.** ZP čl. 28 st. 1 has laws lay protective measures down, and čl. 30 speaks of measures 'za koje je propisano da će se izreći
u određenom trajanju'. If the court's power gave way where a special law orders the measure, nothing would collide (`no_conflict_if_law_may_order`).
Against it: čl. 32 st. 2 reserves other rules of the special law for the responsible person, st. 3 and 4 do not.

**Left out.** The length: six months lie within both ranges of the ZP (`shared_ban`), so the fixed length is no part of the conflict proved. The responsible
person (čl. 63 st. 2), for whom ZP čl. 32 st. 2 gives way to the special law. Whether the craftsman's fine is that of st. 1 or st. 2 (BIH-2884).

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect
in the framework only within one order; a cantonal law outside the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2885

inductive Offender where
  | legalPerson
  /-- 'obrtnik', a natural person. -/
  | craftsman
  deriving Repr, DecidableEq

/-- The items of ŽP čl. 63 st. 1 for which st. 4 orders the ban; `other` is any other item. -/
inductive Item where
  | a | c | d | g | h | i | j | k | l | m | n | p | r | s | t | u | v | w | x | y | yb | yd | aa | other
  deriving Repr, DecidableEq

/-- The misdemeanours of ŽP čl. 63 st. 4, by who can commit them. -/
def Listed : Offender → Item → Prop
  | .legalPerson, it => it ≠ .other
  | .craftsman, it => it = .x ∨ it = .yb ∨ it = .yd

/-- A court's decision on an offender found responsible. -/
structure Sentencing where
  offender : Offender
  item : Item
  /-- A fine is imposed. -/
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
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Posavske 4/18, 11/22, 8/25", article := "čl. 63 st. 4" }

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

/-- ZP čl. 32 st. 3 (quoted above). Conditions: an adult natural person who committed the misdemeanour while performing the activity. Allowed: no ban; or,
if the court makes the forecast, a ban of three months to a year. -/
def courtMayNatural : Norm Sentencing Decision :=
  { source := federalSource "čl. 32 st. 3"
    enacted := 20140814
    scope := fun s => s.offender = .craftsman ∧ s.whilePerforming = true ∧ s.adult = true
    overrides := clause
    deontic := .permission fun s d => d = .noBan ∨ (forecast.Holds s ∧ ∃ m, d = .ban m ∧ 3 ≤ m ∧ m ≤ 12) }

/-- ZP čl. 32 st. 3 as the limit it sets the court: a ban only with the forecast, for three months to a year. -/
def banOnlyWithForecast : Norm Sentencing Decision :=
  { courtMayNatural with deontic := .duty fun s d => ∀ m, d = .ban m → forecast.Holds s ∧ 3 ≤ m ∧ m ≤ 12 }

/-- ZP čl. 32 st. 4 as the limit it sets the court: a ban only where suitable, for at most six months. -/
def banOnlyIfSuitable : Norm Sentencing Decision :=
  { courtMayLegal with deontic := .duty fun s d => ∀ m, d = .ban m → suitable.Holds s ∧ 0 < m ∧ m ≤ 6 }

/-- ŽP čl. 63 st. 4 (quoted above). Conditions: a fine for a listed misdemeanour. Compliant: a ban of six months. -/
def mandatory : Norm Sentencing Decision :=
  { source := cantonalSource
    scope := fun s => Listed s.offender s.item ∧ s.fined = true
    deontic := .duty fun _ d => d = .ban 6 }

/-- A company that trades in weapons kept no record of what it bought and sold (item w), and is fined. -/
def company : Sentencing :=
  { offender := .legalPerson, item := .w, fined := true, whilePerforming := true, adult := true }

/-- A gunsmith, a craftsman, did not tell the police station of the registration within eight days (item x with čl. 52 st. 2), and is fined. -/
def gunsmith : Sentencing :=
  { offender := .craftsman, item := .x, fined := true, whilePerforming := true, adult := true }

theorem mandatory_company : mandatory.applies company :=
  Norm.applies_of_no_exceptions rfl ⟨fun h => Item.noConfusion h, rfl⟩

theorem mandatory_gunsmith : mandatory.applies gunsmith :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩

/-- The witness in words: a company that trades in weapons is fined for keeping no record. ZP čl. 32 st. 4 lets the court leave the ban on the activity
out; ŽP čl. 63 st. 4 orders it. -/
theorem conflict : GenuineConflict courtMayLegal mandatory :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, mandatory_company, .noBan, Or.inl rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same for a craftsman: ZP čl. 32 st. 3 against ŽP čl. 63 st. 4. -/
theorem conflict_craftsman : GenuineConflict courtMayNatural mandatory :=
  ⟨gunsmith,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_gunsmith, .noBan, Or.inl rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## The limit of the power -/

/-- Where the court finds no danger of new offences by the craftsman, one law orders the ban and the other forbids it. -/
theorem conflict_without_forecast (h : ¬ forecast.Holds gunsmith) : GenuineConflict banOnlyWithForecast mandatory :=
  ⟨gunsmith,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_gunsmith, fun _ hc => h (hc.1 6 hc.2).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same where the court finds a ban on the company unsuitable. -/
theorem conflict_if_unsuitable (h : ¬ suitable.Holds company) : GenuineConflict banOnlyIfSuitable mandatory :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, mandatory_company, fun _ hc => h (hc.1 6 hc.2).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Where the court does find the danger, or the ban suitable, six months honour both laws, so the lengths do not collide. -/
theorem shared_ban (s : Sentencing) :
    (forecast.Holds s → ∀ m, Decision.ban 6 = .ban m → forecast.Holds s ∧ 3 ≤ m ∧ m ≤ 12) ∧
      (suitable.Holds s → ∀ m, Decision.ban 6 = .ban m → suitable.Holds s ∧ 0 < m ∧ m ≤ 6) :=
  ⟨fun h m hm => by cases hm; exact ⟨h, by decide, by decide⟩, fun h m hm => by cases hm; exact ⟨h, by decide, by decide⟩⟩

/-! ## The reading not taken -/

/-- The court's power if it gave way wherever a law orders the measure (čl. 28 st. 1 and čl. 30 so read). -/
def givingWay (n : Norm Sentencing Decision) : Norm Sentencing Decision :=
  { n with exceptions := [{ source := federalSource "čl. 28 st. 1", holds := mandatory.scope }] }

theorem no_conflict_if_law_may_order (n : Norm Sentencing Decision) : ¬ GenuineConflict (givingWay n) mandatory :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1

end BihLaw.Findings.Bih2885
