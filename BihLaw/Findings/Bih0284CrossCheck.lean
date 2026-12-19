import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0284, cross-check (MH-645)

Second formalization, written without reading `BihLaw.Findings.Bih0284` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-645 and the texts in
`corpus/canton-unsko-sanski/zakon-o-srednjem-obrazovanju/` (Službeni glasnik Unsko-sanskog kantona 29/25) and
`corpus/canton-unsko-sanski/pedagoski-standardi-i-normativi-za-srednje-obrazovanje/` (2/23, 23/23, 28/24).

**The law** (Zakon o srednjem obrazovanju USK, 29/25; in force on 1. 1. 2026, čl. 198).

* čl. 22 st. 2: a secondary school is founded as a public institution whose founder is the Assembly of the Canton, or
  as an institution whose founder is not ("privatne ustanove").
* čl. 62 st. 1: "Broj učenika u odjeljenju određuje se standardima i normativima za srednje obrazovanje."
* čl. 62 st. 2: "U školama čiji osnivač nije Kanton broj učenika u odjeljenju utvrđuje školski odbor, s tim što broj
  učenika ne može biti veći od maksimalnog broja predviđenog standardima i normativima." A duty for those schools:
  no class above the standards' maximum. It names no exception.
* čl. 197 st. 2: "Do donošenja pedagoških standarda iz ovog propisa primjenjivat će se postojeći Pedagoški standardi
  za srednje obrazovanje (… 2/23, 23/23 i 28/24)." So the bylaw below is the one čl. 62 refers to.

**The bylaw** (Pedagoški standardi i normativi za srednje obrazovanje, Government of the Canton, 2/23, 23/23, 28/24).

* čl. 1 st. 1: the standards apply "u svim srednjim školama Unsko-sanskog kantona", private ones included.
* čl. 10 st. 2 tač. a (gimnazija, tehnička i srodna stručna i mješovita škola): regular teaching, "odjeljenje" with
  minimum 20, optimum 28, "Maksimalno" 35; and "Ministar može, u izuzetnim okolnostima, dati saglasnost za formiranje
  odjeljenja sa manjim ili većim brojem učenika od propisanog za školsku godinu." A permission: with the minister's
  consent, given in exceptional circumstances, a class larger than 35.

**Reading.** "maksimalnog broja predviđenog standardima i normativima" is the maximum the table prescribes (35): the
minister's consent is to a number "većim … od propisanog", so it does not raise the prescribed maximum but allows
exceeding it. In a public school čl. 62 st. 1 leaves the number to the standards, exception included; in a school the
Canton did not found, čl. 62 st. 2 adds a ceiling the law itself fixes.

**Open term.** "u izuzetnim okolnostima" is decided by the minister when giving consent (`exceptional`); the conflict
is proved on the hypothesis that the minister has determined it (`Determined`).

**The collision.** A private gymnasium in the canton, school year 2026/27, the minister having consented (in
circumstances determined exceptional) to a regular class of 36: the bylaw allows it, čl. 62 st. 2 forbids it.

**Priority.** A law and a bylaw of the canton: specialis and posterior do not reach across ranks and neither text
yields (`unsettled_of_rank_ne`); the law prevails by *superior* (`law_prevails`), which does not reconcile: the bylaw is
unlawful where it collides.

Not modelled: the art schools and the pupils' home (tač. b and c), whose tables the same sentence does not follow;
the reduction for pupils with developmental difficulties (it lowers the number).
-/

namespace BihLaw.Findings.Bih0284CrossCheck

open BihLaw

/-- The kinds of school in čl. 10 st. 2 of the standards. -/
inductive SchoolKind where
  /-- tač. a: gimnazija, tehnička i srodna stručna i mješovita škola -/
  | generalOrTechnical
  | art
  deriving Repr, DecidableEq

/-- A class of regular teaching formed in a secondary school of the Una-Sana Canton for a school year. -/
structure Situation where
  /-- the Canton (its Assembly) is the school's founder (čl. 22 st. 2) -/
  cantonFounder : Bool
  kind : SchoolKind
  /-- a class ('odjeljenje') for regular, general, vocational, elective and optional teaching -/
  regularClass : Bool
  /-- the day the class is formed, `YYYYMMDD` -/
  day : Nat
  deriving Repr, DecidableEq

/-- The class formed: its number of pupils and whether the minister consented to it. -/
structure Conduct where
  pupils : Nat
  ministerConsent : Bool
  deriving Repr, DecidableEq

def zso (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article }

def standards (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za srednje obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 2/23, 23/23, 28/24", article }

/-- "u izuzetnim okolnostima" (čl. 10 st. 2 tač. a of the standards). -/
def exceptional : OpenTerm Situation :=
  { term := "u izuzetnim okolnostima"
    source := standards "čl. 10 st. 2 tač. a"
    decidedBy := "the cantonal minister of education, when deciding on the consent"
    why := "whether circumstances are exceptional is a judgement on the facts the standards leave to the minister" }

/-- The standards' maximum for a regular class in tač. a. -/
def maxRegular : Nat := 35

/-- čl. 10 st. 2 tač. a of the standards. Conditions: a regular class ('odjeljenje') of a "gimnazija, tehnička i
srodna stručna i mješovita škola", in a secondary school of the canton (čl. 1 st. 1: "u svim srednjim školama"), the
standards in force (2. 2. 2023), "u izuzetnim okolnostima". Permission: with the minister's "saglasnost", a class
"sa … većim brojem učenika od propisanog", of any size. -/
def consentPermission : Norm Situation Conduct :=
  { source := standards "čl. 10 st. 2 tač. a"
    scope := fun s => s.kind = .generalOrTechnical ∧ s.regularClass = true ∧ 20230202 ≤ s.day ∧
      exceptional.Holds s
    deontic := .permission fun _ c => c.ministerConsent = true }

/-- čl. 62 st. 2 of the law. Conditions: a class in a school "čiji osnivač nije Kanton", the law in force
(1. 1. 2026); for tač. a regular classes the maximum is 35. Duty: "broj učenika ne može biti veći od maksimalnog broja
predviđenog standardima i normativima". -/
def ceiling : Norm Situation Conduct :=
  { source := zso "čl. 62 st. 2"
    scope := fun s => s.cantonFounder = false ∧ s.kind = .generalOrTechnical ∧ s.regularClass = true ∧
      20260101 ≤ s.day
    deontic := .duty fun _ c => c.pupils ≤ maxRegular }

/-- The witness: a regular class of a private gymnasium formed on 1. 9. 2026. -/
def witness : Situation :=
  { cantonFounder := false, kind := .generalOrTechnical, regularClass := true, day := 20260901 }

theorem collide (h : Determined [exceptional] witness) : Collide consentPermission ceiling witness := by
  have hx : exceptional.Holds witness := h exceptional (List.Mem.head _)
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, hx⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, ⟨36, true⟩, rfl, ?_⟩
  show ¬ (36 ≤ 35)
  decide

/-- In the case of the claim a school the Canton did not found (a private gymnasium) forms a regular class of 36
pupils in the school year 2026/27 with the minister's consent, given in circumstances the minister determined
exceptional. čl. 10 st. 2 tač. a of the standards allows a class larger than prescribed with that consent; čl. 62
st. 2 of the law forbids such a school any class above the standards' maximum of 35. A bylaw against its law, neither
yielding: the conflict is genuine. -/
theorem conflict (h : Determined [exceptional] witness) : GenuineConflict consentPermission ceiling :=
  ⟨witness, collide h, unsettled_of_rank_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply where they collide (*lex superior*), which decides but does not reconcile. -/
theorem law_prevails (h : Determined [exceptional] witness) : Prevails ceiling consentPermission witness := by
  have hc := collide h
  refine ⟨hc.2.1, hc.1, ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (fun h : Rank.bylaw = Rank.law => by cases h)
  | posterior => exact absurd hp.2.1 (fun h : Rank.bylaw = Rank.law => by cases h)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact absurd h.2.2 (fun h : Rank.bylaw = Rank.law => by cases h)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h

end BihLaw.Findings.Bih0284CrossCheck
