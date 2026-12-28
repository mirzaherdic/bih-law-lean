import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2960: ban on the activity after a repeated public order offence, mandatory (HNK Zakon o javnom redu i miru čl. 11 st. 2) vs left to the court (FBiH Zakon o prekršajima čl. 32 st. 3)

Formalized in MH-2055, on the shape of BIH-1600, BIH-1779 and BIH-2795.

**The cantonal law** ("HNK"): Zakon o javnom redu i miru, Službene novine Hercegovačko-neretvanskog kantona 9/09 of 31. 12. 2009, in force on the eighth
day after publication (čl. 19): 8. 1. 2010.
* čl. 11 st. 1: 'Za prekršaje iz člana 5. stav (4) tačka d), g) i h); člana 7. i člana 8. ovog Zakona, privrednom društvu, drugom pravnom licu i
  posjedniku radnje može se izreći i zaštitna mjera zabrane obavljanja djelatnosti u trajanju do 6 (šest) mjeseci.'
* čl. 11 st. 2: 'U slučaju ponovljenog prekršaja iz stava (1), u roku od 1 godine, odgovornom licu ili posjedniku radnje, obavezno će se izreći zaštitna
  mjera zabrane obavljanja djelatnosti od 3 (tri) mjeseca do 6 (šest) mjeseci.'
* 'Posjednik radnje' is read as a natural person: čl. 7 and 8 name and fine that person apart from the company and its responsible person.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left čl. 32 and 113 alone).
* čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv,
  djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati
  počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine …'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The ZP lets the court leave the ban out in every case; the HNK law orders it ('obavezno'). `conflict` needs no open term. Where the
court makes no forecast of new offences, the ban is not even allowed (`conflict_without_forecast`, which takes that as a hypothesis).

**The reading not taken.** ZP čl. 28 st. 1 has laws lay protective measures down, and čl. 30 speaks of measures 'za koje je propisano da će se izreći
u određenom trajanju'. If the court's power gave way where a special law orders the measure, nothing would collide (`no_conflict_if_law_may_order`).
Against it: čl. 32 st. 2 reserves other rules of the special law for the responsible person, st. 3 does not.

**'Ponovljeni prekršaj'.** Read narrowly, as the same offence again; the act does not say whether another offence of st. 1 is enough. The witness repeats
the same one, so it falls under both readings.

**Left out.** The responsible person, for whom ZP čl. 32 st. 2 yields to the special law. Companies: HNK čl. 11 st. 2 does not name them. The length:
three to six months lie within the three months to a year of the ZP. HNK čl. 11 st. 3 (whoever breaks a ban).

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect
in the framework only within one order; a cantonal law outside the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2960

/-- The offender, among the persons of HNK čl. 11. -/
inductive Offender where
  /-- 'privredno društvo, drugo pravno lice' (st. 1 only). -/
  | legalPerson
  /-- 'posjednik radnje', a natural person. -/
  | shopOwner
  /-- 'odgovorno lice'. -/
  | responsible
  deriving Repr, DecidableEq

/-- The offence, by the provision of the HNK. -/
inductive Offence where
  /-- Čl. 5 st. 4 tač. d: gambling, premises for it. -/
  | gambling
  /-- Čl. 5 st. 4 tač. g: procuring sexual services, premises for them. -/
  | procuring
  /-- Čl. 5 st. 4 tač. h: 'puštanjem preglasne muzike … bez odobrenja ili suprotno odobrenju'. -/
  | loudMusic
  /-- Čl. 7: no limiter on the music devices, and others. -/
  | cl7
  /-- Čl. 8: no measures to keep order on the premises, no report to the police. -/
  | cl8
  /-- Any other offence of the act. -/
  | other
  deriving Repr, DecidableEq

/-- The offences of HNK čl. 11 st. 1. -/
def Listed (o : Offence) : Prop := o ≠ .other

/-- A court's decision on an offender found responsible. -/
structure Sentencing where
  offender : Offender
  offence : Offence
  /-- The offender committed the same offence before, within one year. -/
  repeatedWithinYear : Bool
  /-- Committed 'vršeći takav poziv, djelatnost ili dužnost' (ZP čl. 32 st. 3). -/
  whilePerforming : Bool
  /-- At least 18: ZP čl. 40 st. 1 does not list čl. 32 among the articles applied to minors. -/
  adult : Bool
  deriving Repr

/-- What the court does about the ban on the activity. -/
inductive Decision where
  | noBan
  | ban (months : Nat)
  deriving Repr, DecidableEq

def cantonalSource : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 9/09", article := "čl. 11 st. 2" }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- The court's forecast of new offences (natural person). -/
def forecast : OpenTerm Sentencing :=
  { term := "ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u budućnosti"
    source := federalSource "čl. 32 st. 3"
    decidedBy := "the misdemeanour court"
    why := "the law leaves the forecast to the court in each case" }

/-- HNK čl. 11 st. 2 (quoted above). Conditions: a responsible person or shop owner, an offence of st. 1, the same offence committed before within one year.
Compliant: a ban of three to six months. -/
def mandatory : Norm Sentencing Decision :=
  { source := cantonalSource
    enacted := 20100108
    scope := fun s => s.offender ≠ .legalPerson ∧ Listed s.offence ∧ s.repeatedWithinYear = true
    deontic := .duty fun _ d => ∃ m, d = .ban m ∧ 3 ≤ m ∧ m ≤ 6 }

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

/-- A café owner found responsible for playing far too loud music in the café without approval (čl. 5 st. 4 tač. h), who did the same eight months before. -/
def cafeOwner : Sentencing :=
  { offender := .shopOwner, offence := .loudMusic, repeatedWithinYear := true, whilePerforming := true, adult := true }

theorem mandatory_applies : mandatory.applies cafeOwner :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, by show Offence.loudMusic ≠ .other; decide, rfl⟩

/-- The witness in words: a café owner is found responsible for far too loud music and did the same eight months before. ZP čl. 32 st. 3 lets the court
leave the ban on the activity out; HNK čl. 11 st. 2 orders it. -/
theorem conflict : GenuineConflict courtMayNatural mandatory :=
  ⟨cafeOwner,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_applies,
      .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## The limit of the power -/

/-- ZP čl. 32 st. 3 as the limit it sets the court: a ban only with the forecast, for three months to a year. -/
def banOnlyWithForecast : Norm Sentencing Decision :=
  { courtMayNatural with deontic := .duty fun s d => ∀ m, d = .ban m → forecast.Holds s ∧ 3 ≤ m ∧ m ≤ 12 }

/-- Where the court finds no danger of new offences, one law orders the ban and the other forbids it. -/
theorem conflict_without_forecast (h : ¬ forecast.Holds cafeOwner) : GenuineConflict banOnlyWithForecast mandatory :=
  ⟨cafeOwner,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, mandatory_applies, fun _ ⟨hb, m, hd, _⟩ => h (hb m hd).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Where the court does find it, a ban of three months honours both, so the lengths do not collide. -/
theorem shared_ban (h : forecast.Holds cafeOwner) :
    (∀ m, Decision.ban 3 = .ban m → forecast.Holds cafeOwner ∧ 3 ≤ m ∧ m ≤ 12) ∧ ∃ m, Decision.ban 3 = .ban m ∧ 3 ≤ m ∧ m ≤ 6 :=
  ⟨fun m hm => by cases hm; exact ⟨h, by decide, by decide⟩, 3, rfl, by decide, by decide⟩

/-! ## The reading not taken -/

/-- The court's power if it gave way wherever a law orders the measure (čl. 28 st. 1 and čl. 30 so read). -/
def givingWay (n : Norm Sentencing Decision) : Norm Sentencing Decision :=
  { n with exceptions := [{ source := federalSource "čl. 28 st. 1", holds := mandatory.scope }] }

theorem no_conflict_if_law_may_order (n : Norm Sentencing Decision) : ¬ GenuineConflict (givingWay n) mandatory :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1

end BihLaw.Findings.Bih2960
