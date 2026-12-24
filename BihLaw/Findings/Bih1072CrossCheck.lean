import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1072, cross-check (MH-1221)

Second formalization, written without reading `BihLaw.Findings.Bih1072` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**The earlier law.** Zakon o srednjoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04):

* čl. 90 st. 3: "Postupak ocjenjivanja rada nastavnika, stručnih saradnika i saradnika u srednjoj školi, ocjene rada, stjecanje
  zvanja na osnovu ocjenjivanja i vođenja dokumentacije o njihovom radu, bliže se uređuju propisima koje donosi
  Ministarstvo." čl. 117 gave the Ministry a year for them.
* It covers **three** kinds of staff: 'nastavnici', 'stručni saradnici' and 'saradnici'. The law keeps them apart: chapter V is
  headed with all three, čl. 82 says what a 'stručni saradnik' is, čl. 83, 87 and 89 list all three, and čl. 85, 95 and
  107 only the first two.

**The later law.** Zakon o predškolskom odgoju i obrazovanju (Službene novine Srednjobosanskog kantona 10/17, 11/21):

* čl. 48 st. 1: "Rad zaposlenika ocjenjuje se na osnovu Pravilnika o ocjenjivanju i napredovanju odgajatelja i stručnih
  saradnika u predškolskim ustanovama te učitelja, nastavnika / profesora i stručnih saradnika u osnovnim i srednjim
  školama, koji donosi Vlada Kantona na prijedlog Ministarstva."
* The rulebook covers preschool, primary and secondary schools, and in the last two teachers and 'stručni saradnici', not
  'saradnici'. The law governs preschool education (čl. 1), but this sentence itself names the secondary schools.
* čl. 79 repeals only the former preschool law; no clause mentions the Zakon o srednjoj školi.

**The result depends on one choice.** Both provisions apply to a teacher in a secondary school and name different
bodies: they collide (`collision`). Both are laws of one canton, so lex posterior and lex specialis reach them.

* With each provision's whole range of persons, neither is narrower: the earlier one alone covers 'saradnici', the later
  one alone preschools and primary schools. Only lex posterior applies, and the later law prevails: `settled`,
  `not_genuine`.
* If the earlier provision is taken only for the persons both name, it is the narrower one (secondary schools against all
  three levels), lex specialis points to it and lex posterior to the later law: `genuine_if_narrowed`.
* If the later one is likewise taken only for the secondary schools, the two have the same range and lex posterior decides
  again: `settled_if_both_narrowed`.

Only narrowing the earlier norm alone gives a genuine conflict; `docs/method/formalizing.md` ("Priority data") warns
against a restriction put in one norm only.
-/

namespace BihLaw.Findings.Bih1072CrossCheck

open BihLaw

inductive Level where
  | preschool | primary | secondary
  deriving Repr, DecidableEq

/-- Kinds of staff: 'odgajatelj', 'učitelj / nastavnik / profesor', 'stručni saradnik', 'saradnik'. -/
inductive Staff where
  | educator | teacher | expertAssociate | associate
  deriving Repr, DecidableEq

/-- The rules for assessing the work of one kind of staff at one level of schools in the canton. -/
structure Situation where
  level : Level
  staff : Staff
  deriving Repr, DecidableEq

inductive Body where
  | ministry | government
  deriving Repr, DecidableEq

/-- Who adopts the rules, and whether the Ministry proposed them. -/
structure Conduct where
  adoptedBy : Body
  ministryProposed : Bool
  deriving Repr, DecidableEq

/-- Čl. 90 st. 3 of the Zakon o srednjoj školi: rules on assessing "nastavnika, stručnih saradnika i saradnika u srednjoj
školi" are those "koje donosi Ministarstvo". Published on 24 August 2001, in force on the eighth day (čl. 127). -/
def ministryAdopts : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 90 st. 3" }
    enacted := 20010901
    scope := fun s => s.level = .secondary ∧
      (s.staff = .teacher ∨ s.staff = .expertAssociate ∨ s.staff = .associate)
    deontic := .duty fun _ c => c.adoptedBy = .ministry }

/-- Čl. 48 st. 1 of the Zakon o predškolskom odgoju i obrazovanju: the rulebook on "odgajatelja i stručnih saradnika u
predškolskim ustanovama te učitelja, nastavnika / profesora i stručnih saradnika u osnovnim i srednjim školama, koji
donosi Vlada Kantona na prijedlog Ministarstva". Published on 8 August 2017, in force on 16 August 2017 (čl. 80). -/
def governmentAdopts : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o predškolskom odgoju i obrazovanju",
        gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21", article := "čl. 48 st. 1" }
    enacted := 20170816
    scope := fun s =>
      (s.level = .preschool ∧ (s.staff = .educator ∨ s.staff = .expertAssociate)) ∨
      ((s.level = .primary ∨ s.level = .secondary) ∧ (s.staff = .teacher ∨ s.staff = .expertAssociate))
    deontic := .duty fun _ c => c.adoptedBy = .government ∧ c.ministryProposed = true }

/-- The rules for assessing teachers of secondary schools. -/
def witness : Situation := { level := .secondary, staff := .teacher }

/-- The bodies differ, so no one adoption honours both. -/
theorem clash (s : Situation) : Deontic.Clash ministryAdopts.deontic governmentAdopts.deontic s := by
  intro c ⟨h, h'⟩
  have e : Body.ministry = Body.government := (show c.adoptedBy = .ministry from h).symm.trans h'.1
  cases e

/-- Both provisions govern the rules on teachers of secondary schools, and they collide. -/
theorem collision : Collide ministryAdopts governmentAdopts witness :=
  ⟨⟨⟨rfl, Or.inl rfl⟩, by intro e he; cases he⟩,
    ⟨Or.inr ⟨Or.inr rfl, Or.inl rfl⟩, by intro e he; cases he⟩, clash witness⟩

/-- No rule points to the earlier provision: it is not narrower, as it alone covers 'saradnici'. -/
theorem earlier_never_prevails : ∀ β, ¬ PrevailsBy β ministryAdopts governmentAdopts := by
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 { level := .secondary, staff := .associate } ⟨rfl, Or.inr (Or.inr rfl)⟩
    rcases h with ⟨h, _⟩ | ⟨_, h | h⟩ <;> cases h
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- With the whole range of persons of each provision, the later law prevails by lex posterior alone. -/
theorem settled : Settled governmentAdopts ministryAdopts :=
  ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, earlier_never_prevails⟩

/-- So the collision is no genuine conflict in any situation. -/
theorem not_genuine : ¬ GenuineConflict ministryAdopts governmentAdopts :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## What changes the result -/

/-- The earlier provision taken only for the persons the later one names too (teachers and 'stručni saradnici'). -/
def ministryAdoptsNarrowed : Norm Situation Conduct :=
  { ministryAdopts with
    scope := fun s => s.level = .secondary ∧ (s.staff = .teacher ∨ s.staff = .expertAssociate) }

/-- The later provision taken only for the secondary schools. -/
def governmentAdoptsNarrowed : Norm Situation Conduct :=
  { governmentAdopts with
    scope := fun s => s.level = .secondary ∧ (s.staff = .teacher ∨ s.staff = .expertAssociate) }

/-- Narrowing the earlier provision alone makes it the special one: specialis and posterior point opposite ways. -/
theorem genuine_if_narrowed : GenuineConflict ministryAdoptsNarrowed governmentAdopts :=
  ⟨witness,
    ⟨⟨⟨rfl, Or.inl rfl⟩, by intro e he; cases he⟩, collision.2.1, clash witness⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => Or.inr ⟨Or.inr h.1, h.2⟩,
        { level := .preschool, staff := .educator }, Or.inl ⟨rfl, Or.inl rfl⟩, by intro h; cases h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Narrowing both alike leaves two provisions of the same range, and the later law prevails again. -/
theorem settled_if_both_narrowed : Settled governmentAdoptsNarrowed ministryAdoptsNarrowed := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ ⟨h, h'⟩ => h' h
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih1072CrossCheck
