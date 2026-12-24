import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1600: ban on performing a craft for a repeated offence, mandatory (FBiH Zakon o obrtu i srodnim djelatnostima čl. 79 st. 2) vs left to the court (FBiH Zakon o prekršajima čl. 32 st. 3)

Formalized in MH-1166. Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine (ZO): Službene novine Federacije BiH 75/21, in
force 30. 9. 2021. Zakon o prekršajima (ZP): Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014; 19/25 changed neither čl. 32 nor
čl. 113, so the date of their enactment is that of 63/14.

* ZO čl. 79 st. 2: 'Za ponovljene prekršaje iz stava (1) ovog člana obrtniku, odnosno licu koje obavlja srodnu djelatnost izreći će se zaštitna
  mjera zabrane obavljanja obrta, odnosno srodne djelatnosti u trajanju od tri do šest mjeseci.'
* ZP čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav
  poziv, djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo
  rezultirati počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine, …'
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The ZP lets the court leave the ban out in every case: without the forecast of new offences it may not impose it, and with
the forecast it still 'može'. The ZO orders the ban ('izreći će se') for every repeated offence. So `conflict` rests on no determination of the
open term. Where the court does not make the forecast, the ban the ZO orders is not even allowed (`ban_not_allowed_without_forecast`).

**Priority.** The ZO is the later law. The clause of ZP čl. 113 st. 2 is aimed at contrary laws of the Federation and points to the ZP. The
rules point opposite ways, which `docs/method/conflicts.md` ("Čl. 113 of the FBiH misdemeanour law") keeps as a finding for a federal law
later than 63/14. If the clause did not reach later laws, the ZO would prevail (`settled_if_clause_not_prospective`).

**No reservation for the special law.** ZP čl. 28 st. 1 lets laws prescribe protective measures and čl. 28 st. 2 tač. 2 names this one; how
it is imposed is čl. 32's matter. St. 2 of čl. 32 (responsible persons) opens with 'Ako propisom kojim se određuje prekršaj nije drugačije
određeno'; st. 3 has no such words, so `yields` is unset. Čl. 30 speaks of measures 'za koje je propisano da će se izreći u određenom trajanju',
which may show that the ZP reckons with mandatory ones; it is a rule on adding up durations and does not name čl. 32 st. 3.

**The offence.** The ZP asks that it was committed 'vršeći … djelatnost'. Not every item of ZO čl. 79 st. 1 need be such a case (tač. l, a
notice not given), so neither norm is the narrower one (`not_special`). The witness is tač. a, working with people without a contract.
-/

namespace BihLaw.Findings.Bih1600

/-- A court's decision on a person found responsible for a misdemeanour. -/
structure Sentencing where
  /-- The accused is a natural person (ZP čl. 32 st. 3); a craftsman always is (ZO čl. 2 tač. b). -/
  naturalPerson : Bool
  /-- 'obrtnik, odnosno lice koje obavlja srodnu djelatnost'. -/
  craftsman : Bool
  /-- An offence of ZO čl. 79 st. 1. -/
  offenceOf79 : Bool
  /-- 'ponovljeni' (ZO čl. 79 st. 2). -/
  repeated : Bool
  /-- Committed 'vršeći takav poziv, djelatnost ili dužnost' (ZP čl. 32 st. 3). -/
  whilePerforming : Bool
  deriving Repr

/-- What the court does about the ban. -/
inductive Decision where
  | noBan
  | ban (months : Nat)
  deriving Repr, DecidableEq

def craftsSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/21", article := "čl. 79 st. 2" }

def misdemeanourSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 32 st. 3" }

/-- The court's forecast of new offences. -/
def forecast : OpenTerm Sentencing :=
  { term := "ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u budućnosti"
    source := misdemeanourSource
    decidedBy := "the misdemeanour court"
    why := "the law leaves the forecast to the court in each case" }

/-- ZO čl. 79 st. 2 (quoted above). Conditions: a craftsman or a person with a related activity, an offence of st. 1, repeated. Compliant: a ban
of three to six months. -/
def mandatoryBan : Norm Sentencing Decision :=
  { source := craftsSource
    enacted := 20210930
    scope := fun s => s.naturalPerson = true ∧ s.craftsman = true ∧ s.offenceOf79 = true ∧ s.repeated = true
    deontic := .duty fun _ d => ∃ m, d = .ban m ∧ 3 ≤ m ∧ m ≤ 6 }

/-- ZP čl. 32 st. 3 (quoted above). Conditions: a natural person who committed the offence while performing the activity. Allowed: no ban; or,
if the court makes the forecast, a ban of three months to a year. It overrides contrary laws of the Federation (čl. 113 st. 2). -/
def courtMay : Norm Sentencing Decision :=
  { source := misdemeanourSource
    enacted := 20140814
    scope := fun s => s.naturalPerson = true ∧ s.whilePerforming = true
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .permission fun s d => d = .noBan ∨ (forecast.Holds s ∧ ∃ m, d = .ban m ∧ 3 ≤ m ∧ m ≤ 12) }

/-- A craftsman found responsible for the second time for working with people without a contract. -/
def witness : Sentencing :=
  { naturalPerson := true, craftsman := true, offenceOf79 := true, repeated := true, whilePerforming := true }

/-- The clause of čl. 113 st. 2 points to the ZP. -/
theorem clause_for_misdemeanour_law : PrevailsBy .express courtMay mandatoryBan :=
  Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩

/-- *Lex posterior* points to the ZO. -/
theorem later_crafts_law : PrevailsBy .posterior mandatoryBan courtMay :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The rules point opposite ways, so neither norm is settled over the other. -/
theorem unsettled : ¬ Settled courtMay mandatoryBan ∧ ¬ Settled mandatoryBan courtMay :=
  ⟨fun h => h.2 .posterior later_crafts_law, fun h => h.2 .express clause_for_misdemeanour_law⟩

/-- The witness in words: a craftsman is found responsible a second time for working with people without an employment contract (ZO čl. 79 st. 1
tač. a). ZP čl. 32 st. 3 lets the court leave the ban on the craft out; ZO čl. 79 st. 2 orders it for three to six months. -/
theorem conflict : GenuineConflict courtMay mandatoryBan :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled⟩

/-- Where the court does not make the forecast, no ban the ZO orders is among what the ZP allows. -/
theorem ban_not_allowed_without_forecast (s : Sentencing) (h : ¬ forecast.Holds s) (m : Nat) :
    ¬ (Decision.ban m = .noBan ∨ (forecast.Holds s ∧ ∃ k, Decision.ban m = .ban k ∧ 3 ≤ k ∧ k ≤ 12)) := by
  intro hp
  rcases hp with h1 | h2
  · exact Decision.noConfusion h1
  · exact h h2.1

/-- Neither norm is the narrower: an offence of čl. 79 not committed while performing the craft, and another person's offence. -/
theorem not_special : ¬ MoreSpecific mandatoryBan courtMay ∧ ¬ MoreSpecific courtMay mandatoryBan :=
  ⟨not_moreSpecific_of (t := { witness with whilePerforming := false }) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.false_ne_true h.2),
    not_moreSpecific_of (t := { witness with craftsman := false }) ⟨rfl, rfl⟩ (fun h => Bool.false_ne_true h.2.1)⟩

/-- The reading not taken: čl. 113 st. 2 does not bind a later legislator. -/
def courtMayNoClause : Norm Sentencing Decision := { courtMay with overrides := fun _ => False }

/-- On that reading the later crafts law prevails and the collision is no defect. -/
theorem settled_if_clause_not_prospective : Settled mandatoryBan courtMayNoClause := by
  refine ⟨⟨.posterior, rfl, later_crafts_law⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_special.2 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih1600
