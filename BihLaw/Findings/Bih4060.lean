import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4060: a new ban on the activity of whoever broke the first one: ordered (HNK Zakon o javnom redu i miru čl. 11 st. 3) vs left to the court (FBiH Zakon o prekršajima čl. 32 st. 3)

Formalized in MH-3548, on the shape of BIH-2960 (st. 2 of the same article).

**The cantonal law** ("HNK"): Zakon o javnom redu i miru, Službene novine Hercegovačko-neretvanskog kantona 9/09 of 31. 12. 2009, in force 8. 1. 2010.
* čl. 11 st. 1: 'Za prekršaje iz člana 5. stav (4) tačka d), g) i h); člana 7. i člana 8. ovog Zakona, privrednom društvu, drugom pravnom licu i posjedniku
  radnje može se izreći i zaštitna mjera zabrane obavljanja djelatnosti u trajanju do 6 (šest) mjeseci.'
* st. 2: 'U slučaju ponovljenog prekršaja iz stava (1), u roku od 1 godine, odgovornom licu ili posjedniku radnje, obavezno će se izreći …'
* st. 3: 'Ista mjera će se izreći i ako lice iz stava (1) ovog člana postupi suprotno izrečenoj zaštitnoj mjeri.'
* 'Posjednik radnje' is read as a natural person: čl. 7 and 8 name and fine that person apart from the company and its responsible person.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014.
* čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv, djelatnost
  ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u
  budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine …'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The ZP lets the court leave the ban out in every case; st. 3 orders it. `conflict` needs no open term. Where the court makes no forecast of new
offences, the ban is not even allowed (`conflict_without_forecast`).

**'Će se izreći'.** Read as an order, as in BIH-2941 and BIH-2943, although st. 2 writes 'obavezno' and st. 3 does not: st. 1 has 'može' where a power is meant. An
inference. As a power it would not meet the court's power to leave the ban out (`no_conflict_if_power`), but still its limit (`power_meets_limit`).

**'Ista mjera'.** The measure of st. 1 (up to six months) or of st. 2 (three to six). St. 1 is the wider, so it is written; the other changes nothing
(`conflict_if_measure_of_st2`).

**The offence.** St. 3 asks for none beside the breach of the ban, and the act has no fine for that breach; ZP čl. 32 st. 3 asks for one committed while
performing the activity. In the witness the breach is such an offence, too loud music. The first offence lies more than a year back, so st. 2 does not order
the ban as well (`st2_silent`).

**The reading not taken.** ZP čl. 28 st. 1 has laws lay protective measures down, and čl. 30 speaks of measures 'za koje je propisano da će se izreći'. If the
court's power gave way where a law orders the measure, nothing would collide (`no_conflict_if_law_may_order`). Against it: čl. 32 st. 2 reserves other rules of the
special law for the responsible person, st. 3 does not.

**Left out.** Companies: čl. 32 st. 4 of the ZP has its own power for them.

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect in the
framework only within one order; a cantonal law outside the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih4060

/-- The offender. -/
inductive Offender where
  /-- 'privredno društvo, drugo pravno lice' -/
  | legalPerson
  /-- 'posjednik radnje', a natural person -/
  | shopOwner
  /-- 'odgovorno lice': named in st. 2, not in st. 1 -/
  | responsible
  | other
  deriving Repr, DecidableEq

/-- A court's decision on an offender found responsible for a public order offence. -/
structure Sentencing where
  offender : Offender
  /-- The offence is one of čl. 11 st. 1 (čl. 5 st. 4 tač. d, g, h; čl. 7; čl. 8). -/
  listed : Bool
  /-- The same offence was committed before, within one year (st. 2). -/
  repeatedWithinYear : Bool
  /-- The offender acted against a ban on the activity imposed earlier and still running (st. 3). -/
  brokeBan : Bool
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

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 9/09", article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- The court's forecast of new offences. -/
def forecast : OpenTerm Sentencing :=
  { term := "ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u budućnosti"
    source := federalSource "čl. 32 st. 3"
    decidedBy := "the misdemeanour court"
    why := "the law leaves the forecast to the court in each case" }

/-- HNK čl. 11 st. 3 (quoted above). Conditions: a person of st. 1 who acted against a ban imposed on them. Compliant: a ban of up to six months. -/
def afterBreach : Norm Sentencing Decision :=
  { source := cantonalSource "čl. 11 st. 3"
    enacted := 20100108
    scope := fun s => (s.offender = .legalPerson ∨ s.offender = .shopOwner) ∧ s.brokeBan = true
    deontic := .duty fun _ d => ∃ m, d = .ban m ∧ 0 < m ∧ m ≤ 6 }

/-- ZP čl. 113 st. 2: the ZP applies where other laws in the Federation are contrary to it. -/
def clause (src : Source) : Prop :=
  src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"

/-- ZP čl. 32 st. 3 (quoted above). Conditions: an adult natural person, not a responsible person (st. 2), who committed the offence while performing the activity.
Allowed: no ban; or, if the court makes the forecast, a ban of three months to a year. -/
def courtMay : Norm Sentencing Decision :=
  { source := federalSource "čl. 32 st. 3"
    enacted := 20140814
    scope := fun s => (s.offender = .shopOwner ∨ s.offender = .other) ∧ s.whilePerforming = true ∧ s.adult = true
    overrides := clause
    deontic := .permission fun s d => d = .noBan ∨ (forecast.Holds s ∧ ∃ m, d = .ban m ∧ 3 ≤ m ∧ m ≤ 12) }

/-- A café owner, banned from the activity for far too loud music more than a year ago, opens during the ban and plays too loud music again. -/
def cafeOwner : Sentencing :=
  { offender := .shopOwner, listed := true, repeatedWithinYear := false, brokeBan := true, whilePerforming := true, adult := true }

theorem afterBreach_applies : afterBreach.applies cafeOwner :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩

theorem courtMay_applies : courtMay.applies cafeOwner :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩

/-- The witness in words: a café owner acts against a ban on the activity and plays far too loud music again. ZP čl. 32 st. 3 lets the court leave a new ban out;
HNK čl. 11 st. 3 orders it. -/
theorem conflict : GenuineConflict courtMay afterBreach :=
  ⟨cafeOwner,
    ⟨courtMay_applies, afterBreach_applies, .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- HNK čl. 11 st. 2, the order of BIH-2960. -/
def afterRepetition : Norm Sentencing Decision :=
  { source := cantonalSource "čl. 11 st. 2"
    enacted := 20100108
    scope := fun s => (s.offender = .responsible ∨ s.offender = .shopOwner) ∧ s.listed = true ∧ s.repeatedWithinYear = true
    deontic := .duty fun _ d => ∃ m, d = .ban m ∧ 3 ≤ m ∧ m ≤ 6 }

/-- St. 2 does not govern the witness: this is a case of st. 3 alone. -/
theorem st2_silent : ¬ afterRepetition.applies cafeOwner := fun h => Bool.noConfusion h.1.2.2

/-! ## The limit of the power -/

/-- ZP čl. 32 st. 3 as the limit it sets the court: a ban only with the forecast, for three months to a year. -/
def banOnlyWithForecast : Norm Sentencing Decision :=
  { courtMay with deontic := .duty fun s d => ∀ m, d = .ban m → forecast.Holds s ∧ 3 ≤ m ∧ m ≤ 12 }

/-- Where the court finds no danger of new offences, one law orders the ban and the other forbids it. -/
theorem conflict_without_forecast (h : ¬ forecast.Holds cafeOwner) : GenuineConflict banOnlyWithForecast afterBreach :=
  ⟨cafeOwner,
    ⟨courtMay_applies, afterBreach_applies, fun _ ⟨hb, m, hd, _⟩ => h (hb m hd).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Where the court does find it, a ban of three months honours both, so the lengths do not collide. -/
theorem shared_ban (h : forecast.Holds cafeOwner) :
    (∀ m, Decision.ban 3 = .ban m → forecast.Holds cafeOwner ∧ 3 ≤ m ∧ m ≤ 12) ∧ ∃ m, Decision.ban 3 = .ban m ∧ 0 < m ∧ m ≤ 6 :=
  ⟨fun m hm => by cases hm; exact ⟨h, by decide, by decide⟩, 3, rfl, by decide, by decide⟩

/-! ## The other readings -/

/-- St. 3 if 'ista mjera' is the measure of st. 2, three to six months. -/
def measureOfSt2 : Norm Sentencing Decision := { afterBreach with deontic := afterRepetition.deontic }

theorem conflict_if_measure_of_st2 : GenuineConflict courtMay measureOfSt2 :=
  ⟨cafeOwner,
    ⟨courtMay_applies, afterBreach_applies, .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- St. 3 if 'će se izreći' only gives a power. -/
def asPower : Norm Sentencing Decision :=
  { afterBreach with deontic := .permission fun _ d => d = .noBan ∨ ∃ m, d = .ban m ∧ 0 < m ∧ m ≤ 6 }

/-- Two powers never clash. -/
theorem no_conflict_if_power : ¬ GenuineConflict courtMay asPower :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h

/-- But the power meets the limit of the ZP where the court finds no danger. -/
theorem power_meets_limit (h : ¬ forecast.Holds cafeOwner) : GenuineConflict banOnlyWithForecast asPower :=
  ⟨cafeOwner,
    ⟨courtMay_applies, afterBreach_applies, .ban 3, Or.inr ⟨3, rfl, by decide, by decide⟩, fun hb => h (hb 3 rfl).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The court's power if it gave way wherever a law orders the measure (ZP čl. 28 st. 1 and čl. 30 so read). -/
def givingWay (n : Norm Sentencing Decision) : Norm Sentencing Decision :=
  { n with exceptions := [{ source := federalSource "čl. 28 st. 1", holds := afterBreach.scope }] }

theorem no_conflict_if_law_may_order (n : Norm Sentencing Decision) : ¬ GenuineConflict (givingWay n) afterBreach :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1

end BihLaw.Findings.Bih4060
