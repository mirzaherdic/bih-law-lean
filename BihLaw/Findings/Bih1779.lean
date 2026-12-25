import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1779: ban on the activity for misdemeanours with games of chance, mandatory (FBiH Zakon o igrama na sreću čl. 129 st. 3, čl. 132 st. 2) vs left to the court (FBiH Zakon o prekršajima čl. 32 st. 3–4)

Formalized in MH-1286, decided as BIH-1600 (MH-1166). Zakon o igrama na sreću (ZIS): Službene novine Federacije BiH 48/15, 60/15 (a correction),
published 24. 6. 2015, in force on the eighth day after (čl. 137): 2. 7. 2015. Zakon o prekršajima (ZP): Službene novine Federacije BiH 63/14,
19/25, in force 14. 8. 2014; 19/25 changed neither čl. 32 nor čl. 113, so the date of their enactment is that of 63/14.

* ZIS čl. 129 st. 3: 'Pored novčane kazne pravnom i fizičkom licu za učinjene prekršaje iz ovog člana, izreći će se i zaštitna mjera oduzimanja
  sredstava i predmeta …, kao i zabrana obavljanja djelatnosti.'
* ZIS čl. 132 st. 2: 'Pored novčane kazne fizičkom licu za učinjene prekršaje iz stava 1. ovog člana izreći će se i zaštitna mjera …, kao i
  zabrana obavljanja djelatnosti priređivanja igara na sreću.'
* ZP čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav
  poziv, djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo
  rezultirati počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine, …'
* ZP čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti ili narediti zatvaranje poslovnih prostorija ili
  nametnuti druga ograničenja u vršenju djelatnosti pravnom licu u periodu do šest mjeseci koja se ukažu odgovarajućim u sprečavanju budućeg
  činjenja prekršaja.'
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The ZP lets the court leave the ban out in every case; the ZIS orders it ('izreći će se') with every fine for these offences.
Neither theorem needs a determination of an open term: where the court finds no danger, the ban is not even allowed
(`legal_ban_not_allowed`, `natural_ban_not_allowed`).

**Two pairs.** Legal persons (ZIS čl. 129 st. 3, ZP čl. 32 st. 4; `conflict`) and natural persons who organise games (ZIS čl. 132 st. 2, ZP
čl. 32 st. 3; `conflict_natural`). The responsible person of čl. 129 st. 2 is left out: ZP čl. 32 st. 2 yields to the special law there ('Ako
propisom kojim se određuje prekršaj nije drugačije određeno').

**Priority.** The ZIS is later and, for legal persons, strictly narrower (`games_law_special`). The clause of ZP čl. 113 st. 2 is aimed at
contrary laws of the Federation and points to the ZP. The rules point opposite ways, which `docs/method/conflicts.md` ("Čl. 113 of the FBiH
misdemeanour law") keeps as a finding for a federal law later than 63/14. If the clause did not reach later laws, the ZIS would prevail
(`settled_if_clause_not_prospective`).

**Length.** The ZIS gives no length, so any ban meets its words; the limits of ZP čl. 32 fill that in and are no part of the conflict.
-/

namespace BihLaw.Findings.Bih1779

/-- A court's decision on a person found responsible for a misdemeanour. -/
structure Sentencing where
  /-- 'pravno lice'; otherwise a natural person. -/
  legalPerson : Bool
  /-- An offence of ZIS čl. 129 st. 1. -/
  offenceOf129 : Bool
  /-- An offence of ZIS čl. 132 st. 1: a natural person organises games of chance. -/
  offenceOf132 : Bool
  /-- A fine is imposed ('Pored novčane kazne'), not a reprimand or a conditional sentence. -/
  fined : Bool
  /-- Committed 'vršeći takav poziv, djelatnost ili dužnost' (ZP čl. 32 st. 3). -/
  whilePerforming : Bool
  /-- At least 18 (ZP čl. 40 st. 1); plays no part for a legal person. -/
  adult : Bool
  deriving Repr

/-- What the court does about the ban. -/
inductive Decision where
  | noBan
  | ban (months : Nat)
  deriving Repr, DecidableEq

def gamesSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o igrama na sreću",
    gazette := "Službene novine Federacije BiH 48/15, 60/15", article }

def misdemeanourSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- The court's forecast of new offences (natural person). -/
def forecast : OpenTerm Sentencing :=
  { term := "ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u budućnosti"
    source := misdemeanourSource "čl. 32 st. 3"
    decidedBy := "the misdemeanour court"
    why := "the law leaves the forecast to the court in each case" }

/-- The court's view that the measure suits the prevention of new offences (legal person). -/
def suitable : OpenTerm Sentencing :=
  { term := "koja se ukažu odgovarajućim u sprečavanju budućeg činjenja prekršaja"
    source := misdemeanourSource "čl. 32 st. 4"
    decidedBy := "the misdemeanour court"
    why := "the law leaves the choice of a suitable measure to the court in each case" }

/-- ZIS čl. 129 st. 3 (quoted above), for legal persons. Conditions: a legal person, an offence of čl. 129, a fine. Compliant: a ban. -/
def mandatoryLegal : Norm Sentencing Decision :=
  { source := gamesSource "čl. 129 st. 3"
    enacted := 20150702
    scope := fun s => s.legalPerson = true ∧ s.offenceOf129 = true ∧ s.fined = true
    deontic := .duty fun _ d => ∃ m, d = .ban m ∧ 0 < m }

/-- ZIS čl. 132 st. 2 (quoted above). Conditions: a natural person, an offence of čl. 132 st. 1, a fine. Compliant: a ban. -/
def mandatoryNatural : Norm Sentencing Decision :=
  { source := gamesSource "čl. 132 st. 2"
    enacted := 20150702
    scope := fun s => s.legalPerson = false ∧ s.offenceOf132 = true ∧ s.fined = true
    deontic := .duty fun _ d => ∃ m, d = .ban m ∧ 0 < m }

/-- ZP čl. 113 st. 2: the ZP applies where other laws of the Federation are contrary to it. -/
def clause (src : Source) : Prop :=
  src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"

/-- ZP čl. 32 st. 4 (quoted above). Condition: a legal person. Allowed: no ban; or, if the court finds it suitable, a ban of up to six months. -/
def courtMayLegal : Norm Sentencing Decision :=
  { source := misdemeanourSource "čl. 32 st. 4"
    enacted := 20140814
    scope := fun s => s.legalPerson = true
    overrides := clause
    deontic := .permission fun s d => d = .noBan ∨ (suitable.Holds s ∧ ∃ m, d = .ban m ∧ 0 < m ∧ m ≤ 6) }

/-- ZP čl. 32 st. 3 (quoted above). Conditions: an adult natural person who committed the offence while performing the activity (čl. 40 st. 1 lists
the articles that apply to minors, and čl. 32 is not among them; condition added in the cross-check, MH-1584). Allowed: no ban; or, if the court
makes the forecast, a ban of three months to a year. -/
def courtMayNatural : Norm Sentencing Decision :=
  { source := misdemeanourSource "čl. 32 st. 3"
    enacted := 20140814
    scope := fun s => s.legalPerson = false ∧ s.whilePerforming = true ∧ s.adult = true
    overrides := clause
    deontic := .permission fun s d => d = .noBan ∨ (forecast.Holds s ∧ ∃ m, d = .ban m ∧ 3 ≤ m ∧ m ≤ 12) }

/-- A company fined for not publishing the report on the draw (ZIS čl. 129 st. 1 tač. 6). -/
def company : Sentencing :=
  { legalPerson := true, offenceOf129 := true, offenceOf132 := false, fined := true, whilePerforming := true, adult := true }

/-- A natural person fined for running games of chance (ZIS čl. 132 st. 1). -/
def organiser : Sentencing :=
  { legalPerson := false, offenceOf129 := false, offenceOf132 := true, fined := true, whilePerforming := true, adult := true }

/-- The clause points to the ZP and *lex posterior* to the ZIS, so neither norm is settled over the other. -/
theorem unsettled_legal : ¬ Settled courtMayLegal mandatoryLegal ∧ ¬ Settled mandatoryLegal courtMayLegal :=
  ⟨fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩,
    fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩)⟩

theorem unsettled_natural : ¬ Settled courtMayNatural mandatoryNatural ∧ ¬ Settled mandatoryNatural courtMayNatural :=
  ⟨fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩,
    fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩)⟩

/-- The witness in words: a company is fined for not publishing the report on the draw. ZP čl. 32 st. 4 lets the court leave the ban on the
activity out; ZIS čl. 129 st. 3 orders it beside the fine. -/
theorem conflict : GenuineConflict courtMayLegal mandatoryLegal :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_legal⟩

/-- The same for a natural person fined for running games of chance: ZP čl. 32 st. 3 against ZIS čl. 132 st. 2. -/
theorem conflict_natural : GenuineConflict courtMayNatural mandatoryNatural :=
  ⟨organiser,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      .noBan, Or.inl rfl, fun ⟨_, h, _⟩ => Decision.noConfusion h⟩,
    unsettled_natural⟩

/-- Where the court finds no measure suitable, no ban on the company is among what the ZP allows. -/
theorem legal_ban_not_allowed (s : Sentencing) (h : ¬ suitable.Holds s) (m : Nat) :
    ¬ (Decision.ban m = .noBan ∨ (suitable.Holds s ∧ ∃ k, Decision.ban m = .ban k ∧ 0 < k ∧ k ≤ 6)) := by
  intro hp
  rcases hp with h1 | h2
  · exact Decision.noConfusion h1
  · exact h h2.1

/-- Where the court does not make the forecast, no ban on the natural person is among what the ZP allows. -/
theorem natural_ban_not_allowed (s : Sentencing) (h : ¬ forecast.Holds s) (m : Nat) :
    ¬ (Decision.ban m = .noBan ∨ (forecast.Holds s ∧ ∃ k, Decision.ban m = .ban k ∧ 3 ≤ k ∧ k ≤ 12)) := by
  intro hp
  rcases hp with h1 | h2
  · exact Decision.noConfusion h1
  · exact h h2.1

/-- For legal persons the ZIS is also the narrower law: ZP čl. 32 st. 4 covers every misdemeanour of a legal person. -/
theorem games_law_special : MoreSpecific mandatoryLegal courtMayLegal :=
  ⟨fun _ h => h.1, { company with offenceOf129 := false }, rfl, fun h => Bool.false_ne_true h.2.1⟩

/-- The reading not taken: čl. 113 st. 2 does not bind a later legislator. -/
def courtMayNoClause : Norm Sentencing Decision := { courtMayLegal with overrides := fun _ => False }

/-- On that reading the later and special ZIS prevails and the collision is no defect. -/
theorem settled_if_clause_not_prospective : Settled mandatoryLegal courtMayNoClause := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨hb, ha⟩ => ha (games_law_special.1 t hb)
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

end BihLaw.Findings.Bih1779
