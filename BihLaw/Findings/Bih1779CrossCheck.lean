import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1779, cross-check (MH-1584)

Second formalization, written without reading `BihLaw.Findings.Bih1779` or the finding's explanation (`docs/method/cross-check.md`), from the
claim in MH-1584 and the texts in `corpus/fbih/zakon-o-igrama-na-srecu/` and `corpus/fbih/zakon-o-prekrsajima/`.

**Zakon o igrama na sreću** (ZIS; Službene novine Federacije BiH 48/15 of 24. 6. 2015, corrected by 60/15; in force on the eighth day after
publication, čl. 137: 2. 7. 2015).

* čl. 129 st. 1 fines a legal person for twenty offences, st. 2 its responsible person. St. 3: 'Pored novčane kazne pravnom i fizičkom licu za
  učinjene prekršaje iz ovog člana, izreći će se i zaštitna mjera oduzimanja sredstava i predmeta …, kao i zabrana obavljanja djelatnosti.'
* čl. 132 st. 1 fines a natural person 'ako priređuje igre na sreću iz čl. 4., 51. i 109. ovog zakona'. St. 2: 'Pored novčane kazne fizičkom
  licu za učinjene prekršaje iz stava 1. ovog člana izreći će se i zaštitna mjera oduzimanja …, kao i zabrana obavljanja djelatnosti
  priređivanja igara na sreću.'

**Zakon o prekršajima** (ZP; 63/14 of 6. 8. 2014, in force on the eighth day after publication, čl. 114: 14. 8. 2014; 19/25 changed čl. 18, 56,
75 and 97 only).

* čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav
  poziv, djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo
  rezultirati počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine …'
* čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti ili narediti zatvaranje poslovnih prostorija ili
  nametnuti druga ograničenja u vršenju djelatnosti pravnom licu u periodu do šest mjeseci koja se ukažu odgovarajućim u sprečavanju budućeg
  činjenja prekršaja.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**Readings.**

* *'izreći će se' is a command, 'može' a discretion* (as is čl. 29 st. 1: 'Sud može … izreći jednu ili više zaštitnih mjera'). The conduct of
  leaving the ban out, which the ZP allows in every case, breaches the ZIS. The ban itself is what the ZP allows only on the court's finding;
  the collision does not need that finding, either way.
* *Two pairs.* Čl. 132 st. 2 meets čl. 32 st. 3 (a natural person; `conflict`), čl. 129 st. 3 meets čl. 32 st. 4 (a legal person;
  `conflict_legal_person`).
* *Responsible persons are left out of the collision.* The 'fizičko lice' of čl. 129 st. 3 can only be the responsible person of st. 2. For
  responsible persons ZP čl. 32 st. 2 gives way: 'Ako propisom kojim se određuje prekršaj nije drugačije određeno'. St. 3 and 4 have no
  such words, so `yields` is unset for them.
* *Minors.* ZP čl. 40 st. 1 lists the articles that apply to minors and čl. 32 is not among them, so čl. 32 st. 3 is read for adults.
* *The decision of a court.* A misdemeanour order (čl. 29 st. 3, 54 st. 2) is not modelled: every situation is a court's decision on an accused
  found responsible and fined.
* *Priority.* Both are laws of the Federation. The ZIS is later; čl. 113 st. 2 puts the ZP before contrary laws and is read as reaching later
  ones too, as `docs/method/conflicts.md` ("Čl. 113 of the FBiH misdemeanour law") decides. The rules point opposite ways. Without that reading
  the ZIS would prevail (`settled_without_clause`).
-/

namespace BihLaw.Findings.Bih1779CrossCheck

open BihLaw

/-- Whom the court found responsible. -/
inductive Offender where
  | legalPerson
  /-- 'odgovorno lice u pravnom licu' -/
  | responsiblePerson
  /-- a natural person acting for themself -/
  | naturalPerson
  deriving DecidableEq, Repr

/-- The provision that prescribes the offence. -/
inductive Offence where
  /-- ZIS čl. 129 st. 1 (and st. 2 for the responsible person) -/
  | zis129
  /-- ZIS čl. 132 st. 1 -/
  | zis132
  | other
  deriving DecidableEq, Repr

/-- A court's decision on an accused found responsible and fined for a misdemeanour. -/
structure Judgment where
  offender : Offender
  offence : Offence
  /-- At least 18 (ZP čl. 40 st. 1); plays no part for a legal person. -/
  adult : Bool
  /-- 'počinilo prekršaj vršeći takav poziv, djelatnost ili dužnost' (ZP čl. 32 st. 3) -/
  whilePerforming : Bool
  deriving Repr

/-- What the court does about the activity. -/
inductive Measure where
  | none
  | ban (months : Nat)
  /-- 'zatvaranje poslovnih prostorija' or 'druga ograničenja' (ZP čl. 32 st. 4) -/
  | otherRestriction (months : Nat)
  deriving DecidableEq, Repr

def zis (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o igrama na sreću",
    gazette := "Službene novine Federacije BiH 48/15, 60/15", article }

def zp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- The court's finding for a natural person. -/
def danger : OpenTerm Judgment :=
  { term := "ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u budućnosti"
    source := zp "čl. 32 st. 3"
    decidedBy := "the court"
    why := "a forecast about the accused, made in each case" }

/-- The standard for a legal person. -/
def appropriate : OpenTerm Judgment :=
  { term := "koja se ukažu odgovarajućim u sprečavanju budućeg činjenja prekršaja"
    source := zp "čl. 32 st. 4"
    decidedBy := "the court"
    why := "what is appropriate to prevent new offences is assessed in each case" }

/-- ZIS čl. 132 st. 2: a natural person, the offence of st. 1. A ban is ordered; the ZIS sets no duration. -/
def ban132 : Norm Judgment Measure :=
  { source := zis "čl. 132 st. 2"
    enacted := 20150702
    scope := fun s => s.offender = .naturalPerson ∧ s.offence = .zis132
    deontic := .duty fun _ m => ∃ k, m = .ban k }

/-- ZIS čl. 129 st. 3: the legal person or the natural (responsible) person, an offence of čl. 129. -/
def ban129 : Norm Judgment Measure :=
  { source := zis "čl. 129 st. 3"
    enacted := 20150702
    scope := fun s => (s.offender = .legalPerson ∨ s.offender = .responsiblePerson) ∧ s.offence = .zis129
    deontic := .duty fun _ m => ∃ k, m = .ban k }

/-- ZP čl. 113 st. 2: this law before 'drugi zakoni u Federaciji' contrary to it. -/
def clause113 (src : Source) : Prop :=
  src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"

/-- ZP čl. 32 st. 3: an adult natural person who committed the offence performing the activity. Allowed: no ban; on the court's finding, a ban
of three months to a year. -/
def court32st3 : Norm Judgment Measure :=
  { source := zp "čl. 32 st. 3"
    enacted := 20140814
    scope := fun s => s.offender = .naturalPerson ∧ s.adult = true ∧ s.whilePerforming = true
    overrides := clause113
    deontic := .permission fun s m => m = .none ∨ (danger.Holds s ∧ ∃ k, m = .ban k ∧ 3 ≤ k ∧ k ≤ 12) }

/-- ZP čl. 32 st. 4: a legal person. Allowed: no measure; if it proves appropriate, a ban or another restriction of up to six months. -/
def court32st4 : Norm Judgment Measure :=
  { source := zp "čl. 32 st. 4"
    enacted := 20140814
    scope := fun s => s.offender = .legalPerson
    overrides := clause113
    deontic := .permission fun s m =>
      m = .none ∨ (appropriate.Holds s ∧ ∃ k, (m = .ban k ∨ m = .otherRestriction k) ∧ k ≤ 6) }

/-- The later law on one side, the clause of čl. 113 st. 2 on the other. -/
theorem unsettled {a b : Norm Judgment Measure} (hp : PrevailsBy .posterior b a) (he : PrevailsBy .express a b) :
    ¬ Settled a b ∧ ¬ Settled b a :=
  ⟨fun h => h.2 .posterior hp, fun h => h.2 .express he⟩

/-- An adult who ran a tombola without any right to, as an activity. -/
def organiser : Judgment :=
  { offender := .naturalPerson, offence := .zis132, adult := true, whilePerforming := true }

/-- A betting company that did not keep the rules available to players (čl. 129 st. 1 tač. 14). -/
def company : Judgment :=
  { offender := .legalPerson, offence := .zis129, adult := true, whilePerforming := true }

/-- An adult natural person is fined for organising games of chance (ZIS čl. 132 st. 1), which they did as an activity. ZP čl. 32 st. 3 lets the
court impose no ban, whatever it finds about new offences; ZIS čl. 132 st. 2 orders the ban. -/
theorem conflict : GenuineConflict court32st3 ban132 :=
  ⟨organiser,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .none, Or.inl rfl, fun ⟨_, h⟩ => Measure.noConfusion h⟩,
    unsettled ⟨rfl, rfl, by decide, by decide, by decide⟩ (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩)⟩

/-- A betting company is fined for an offence of ZIS čl. 129 st. 1. ZP čl. 32 st. 4 lets the court impose no ban; ZIS čl. 129 st. 3 orders it. -/
theorem conflict_legal_person : GenuineConflict court32st4 ban129 :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
      .none, Or.inl rfl, fun ⟨_, h⟩ => Measure.noConfusion h⟩,
    unsettled ⟨rfl, rfl, by decide, by decide, by decide⟩ (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩)⟩

/-- Where the court does not find the danger, every ban that ZIS čl. 132 st. 2 asks for is outside what ZP čl. 32 st. 3 allows. -/
theorem no_ban_without_finding (s : Judgment) (h : ¬ danger.Holds s) (k : Nat) :
    ¬ (Measure.ban k = .none ∨ (danger.Holds s ∧ ∃ j, Measure.ban k = .ban j ∧ 3 ≤ j ∧ j ≤ 12)) := by
  rintro (h1 | h2)
  · exact Measure.noConfusion h1
  · exact h h2.1

/-- The reading not taken: čl. 113 st. 2 does not reach later laws. -/
def court32st3NoClause : Norm Judgment Measure := { court32st3 with overrides := fun _ => False }

/-- On that reading the later ZIS prevails and the collision is no defect. -/
theorem settled_without_clause : Settled ban132 court32st3NoClause := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact absurd (hp.2.2.1 { organiser with offence := .other } ⟨rfl, rfl, rfl⟩).2 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id (·.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih1779CrossCheck
