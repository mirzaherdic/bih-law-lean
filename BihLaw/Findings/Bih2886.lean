import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2886: ban on the activity of weapons dealers, mandatory (ŽZH Zakon o oružju i streljivu čl. 79 st. 3, 80 st. 4, 81 st. 4) vs left to the court (FBiH Zakon o prekršajima čl. 32 st. 3–4)

Formalized in MH-2037, on the shape of BIH-2795 and BIH-2782.

**The cantonal law** ("ŽZH"): Zakon o oružju i streljivu, Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21.
* čl. 81 st. 4: 'Za prekršaje iz stavka (1) ovoga članka pravnoj osobi i obrtniku iz članka 73. stavak (1) ovoga Zakona se obvezno izriče sigurnosna mjera
  zabrane obavljanja djelatnosti.' St. 1 tač. c: 'ako postupi suprotno odredbama članka 32. i članka 73. st. (5) i (10)' (the monthly report on what was
  sold, due by the 10th). St. 1 fines the legal person, st. 2 the craftsman.
* čl. 80 st. 4: 'Za prekršaje iz stavka (1) točka a) ovog članka pravnoj osobi i obrtniku iz članka 70. ovog Zakona obvezno se izriče sigurnosna mjera zabrane
  obavljanja djelatnosti.' (acquiring, selling, holding or handing over category B weapons without a document)
* čl. 79 st. 3: 'Za prekršaje iz stavka (1) ovoga članka uz novčanu kaznu izriče se sigurnosna mjera zabrane obavljanja djelatnosti i oduzimanja oružja i
  streljiva.' St. 1 fines the 'pravna osoba iz članka 70.' that acquires, holds or sells goods against čl. 72.
* čl. 70 and 73 st. 1: legal persons and craftsmen authorised to trade in weapons.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25.
* čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv,
  djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati
  počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine …'
* čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci koja se ukažu odgovarajućim u
  sprečavanju budućeg činjenja prekršaja.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The ZP lets the court leave the ban out in every case; the ŽZH law orders it ('obvezno se izriče'). `conflict` (a company, čl. 81),
`conflict_every_article` and `conflict_craftsman` need no open term. Where the court finds no danger of new offences, or no ban suitable, the ban is not
even allowed (`conflict_without_forecast`, `conflict_if_unsuitable`, which take that as a hypothesis).

**'Sigurnosna mjera'.** The content is that of the protective measure of ZP čl. 28 st. 2 tač. 2 ('zabrana vršenja poziva, djelatnosti ili dužnosti'), so čl. 32
governs it. ZP čl. 28 st. 3 lets laws add further kinds of measures; a ban on the activity is none.

**Čl. 79 st. 3** has 'izriče se' without 'obvezno'. It is read as an order too: the measure 'is imposed' beside the fine, with no 'može'. `conflict` does not
rest on it.

**A craftsman is a 'fizičko lice' of čl. 32 st. 3.** ZP čl. 2 st. 6 knows only natural and legal persons as offenders, and the FBiH Zakon o obrtu i srodnim
djelatnostima (75/21) čl. 2 tač. b calls the craftsman a 'fizičko lice'. ZP čl. 22 st. 4 and 6 name craftsmen apart for the amount of the fine only.
`conflict` does not need this.

**The reading not taken.** ZP čl. 28 st. 1 has laws lay protective measures down, and čl. 30 speaks of measures 'za koje je propisano da će se izreći
u određenom trajanju'. If the court's power gave way where a special law orders the measure, nothing would collide (`no_conflict_if_law_may_order`).
Against it: čl. 32 st. 2 reserves other rules of the special law for the responsible person, st. 3 and 4 do not.

**Left out.** The length: the ŽZH law gives none, so a ban within the ZP's limits honours both (`shared_ban`). The responsible person, for whom ZP čl. 32 st. 2
gives way to the special law. The craftsman under čl. 79, whom st. 1 and 3 do not name.

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect
in the framework only within one order; a cantonal law outside the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2886

inductive Offender where
  | legalPerson
  /-- 'obrtnik', a natural person. -/
  | craftsman
  deriving Repr, DecidableEq

/-- The three cantonal rules. -/
inductive Article where
  /-- čl. 79 st. 3, for the misdemeanours of st. 1. -/
  | a79
  /-- čl. 80 st. 4, for those of st. 1 tač. a. -/
  | a80
  /-- čl. 81 st. 4, for those of st. 1. -/
  | a81
  deriving Repr, DecidableEq

/-- A court's decision on an offender found responsible. -/
structure Sentencing where
  offender : Offender
  /-- Authorised to trade in weapons (čl. 70, čl. 73 st. 1). -/
  dealer : Bool
  /-- The article whose st. 1 the act breaches. -/
  breach : Article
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

def Article.citation : Article → String
  | .a79 => "čl. 79 st. 3"
  | .a80 => "čl. 80 st. 4"
  | .a81 => "čl. 81 st. 4"

def cantonalSource (a : Article) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21", article := a.citation }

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

/-- The three ŽZH rules (quoted above). Conditions: a dealer, a misdemeanour of the article's st. 1, for čl. 79 a legal person and a fine beside the ban.
Compliant: a ban, of whatever length. -/
def mandatory (a : Article) : Norm Sentencing Decision :=
  { source := cantonalSource a
    scope := fun s => s.dealer = true ∧ s.breach = a ∧ (a = .a79 → s.offender = .legalPerson ∧ s.fined = true)
    deontic := .duty fun _ d => ∃ m, d = .ban m ∧ 0 < m }

/-- A company that trades in weapons, fined for a misdemeanour of the article; for čl. 81: it sent the monthly report on ammunition sold after the 10th. -/
def company (a : Article) : Sentencing :=
  { offender := .legalPerson, dealer := true, breach := a, fined := true, whilePerforming := true, adult := true }

/-- A craftsman who trades in weapons and sent that report late. -/
def trader : Sentencing :=
  { offender := .craftsman, dealer := true, breach := .a81, fined := true, whilePerforming := true, adult := true }

theorem mandatory_company (a : Article) : (mandatory a).applies (company a) :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun _ => ⟨rfl, rfl⟩⟩

theorem mandatory_trader : (mandatory .a81).applies trader :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => Article.noConfusion h⟩

/-- Each of the three rules, against a company: the ZP lets the court leave the ban on the activity out, the cantonal article orders it. -/
theorem conflict_every_article (a : Article) : GenuineConflict courtMayLegal (mandatory a) :=
  ⟨company a,
    ⟨Norm.applies_of_no_exceptions rfl rfl, mandatory_company a, .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The witness in words: a company that trades in weapons is fined for a late monthly report. ZP čl. 32 st. 4 lets the court leave the ban on the activity
out; ŽZH čl. 81 st. 4 orders it. -/
theorem conflict : GenuineConflict courtMayLegal (mandatory .a81) :=
  conflict_every_article .a81

/-- The same for a craftsman: ZP čl. 32 st. 3 against ŽZH čl. 81 st. 4. -/
theorem conflict_craftsman : GenuineConflict courtMayNatural (mandatory .a81) :=
  ⟨trader,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_trader, .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## The limit of the power -/

/-- Where the court finds no danger of new offences by the craftsman, one law orders the ban and the other forbids it. -/
theorem conflict_without_forecast (h : ¬ forecast.Holds trader) : GenuineConflict banOnlyWithForecast (mandatory .a81) :=
  ⟨trader,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_trader, fun _ ⟨hb, m, hd, _⟩ => h (hb m hd).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same where the court finds a ban on the company unsuitable. -/
theorem conflict_if_unsuitable (a : Article) (h : ¬ suitable.Holds (company a)) : GenuineConflict banOnlyIfSuitable (mandatory a) :=
  ⟨company a,
    ⟨Norm.applies_of_no_exceptions rfl rfl, mandatory_company a, fun _ ⟨hb, m, hd, _⟩ => h (hb m hd).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Where the court does find the danger, or the ban suitable, a ban of three months honours both laws. -/
theorem shared_ban (s : Sentencing) :
    (∃ m, Decision.ban 3 = .ban m ∧ 0 < m) ∧
      (forecast.Holds s → ∀ m, Decision.ban 3 = .ban m → forecast.Holds s ∧ 3 ≤ m ∧ m ≤ 12) ∧
      (suitable.Holds s → ∀ m, Decision.ban 3 = .ban m → suitable.Holds s ∧ 0 < m ∧ m ≤ 6) :=
  ⟨⟨3, rfl, by decide⟩, fun h m hm => by cases hm; exact ⟨h, by decide, by decide⟩,
    fun h m hm => by cases hm; exact ⟨h, by decide, by decide⟩⟩

/-! ## The reading not taken -/

/-- The court's power if it gave way wherever a law orders the measure (čl. 28 st. 1 and čl. 30 so read). -/
def givingWay (n : Norm Sentencing Decision) (a : Article) : Norm Sentencing Decision :=
  { n with exceptions := [{ source := federalSource "čl. 28 st. 1", holds := (mandatory a).scope }] }

theorem no_conflict_if_law_may_order (n : Norm Sentencing Decision) (a : Article) : ¬ GenuineConflict (givingWay n a) (mandatory a) :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1

end BihLaw.Findings.Bih2886
