import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1661: a teacher who worked less than six months in one teaching year of the two-year period: assessed once in two years (Zakon o osnovnoj školi čl. 64 st. 1, Zakon o srednjoj školi čl. 90 st. 1) vs not assessed (Pravilnik o ocjenjivanju 7/21 čl. 4 st. 2)

Formalized in MH-1227. Srednjobosanski kanton.

Zakon o osnovnoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; čl. 6–12 and 92–99 are missing in the source):
* čl. 64 st. 1: 'Za samostalno i uspješno izvršavanje poslova i zadataka i ostvarivanje odgojno-obrazovnog rada, nastavnici i stručni
  saradnici ocjenjuju se jedanput u dvije godine.'
* čl. 64 st. 3: 'Ocjenjivanje, napredovanje i stručno usavršavanje … utvrđuje se bližim propisom koji donosi Ministarstvo.'

Zakon o srednjoj školi (11/01, 17/04; the amending law 15/12 is not in corpus):
* čl. 90 st. 1: 'Za samostalno obavljanje poslova i zadataka …, nastavnici, stručni saradnici i saradnici ocjenjuju se jedanput u dvije
  godine.' St. 3: 'Postupak ocjenjivanja rada …, ocjene rada, stjecanje zvanja … i vođenja dokumentacije …, bliže se uređuju propisima
  koje donosi Ministarstvo.'

Pravilnik o ocjenjivanju … (Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25):
* čl. 4 st. 2: 'Rad nastavnika i stručnog saradnika koji je radio u odgojno-obrazovnim ustanovama manje od šest mjeseci u toku nastavne
  godine ne ocjenjuje se u smislu stava (1) člana 3. ovoga pravilnika.' Čl. 3 st. 1: the work is assessed 'u periodu od dvije godine'.

**Does the rulebook only detail the law?** Not on the reading taken. The laws leave it to the Ministry to say how the assessment is done
('postupak', 'ocjene', 'dokumentacija', 'bliže'); who is assessed, and how often, they say themselves, with no exception. Taking
persons out of the assessment is not a closer rule on it. Where the legislator wants such an exception, it writes it into the law: the FBiH Zakon
o namještenicima u organima državne službe and several cantonal laws on police officials say themselves that those who worked less than
six months are not assessed.

**The reading that decides it** (`Reading`).
* `.calendar` (taken): 'jedanput u dvije godine' is two years as they pass; the laws have no rule that a year does not count.
* `.yearsWorked`: the two years are made up of teaching years with enough work in them, so that the assessment is only put off. Then
  nothing collides (`no_collision_yearsWorked`).

Modelling choices.
* Situation: a two-year period of a teacher or professional associate (whom all three acts name; the 'saradnici' of čl. 90 are left out) who
  has a permanent contract, the qualification and the professional examination, so that čl. 4 st. 1 of the rulebook and the words 'za
  samostalno … izvršavanje poslova' of the laws raise no question. Work is counted in whole months of each teaching year.
* A person who worked in neither year has no work to assess; the laws' purpose clause is read to leave him or her out (`WorkToAssess`).
* Conduct: whether the grade for the period is given. Priority: a bylaw against its law; neither yields.
-/

namespace BihLaw.Findings.Bih1661

inductive School where
  | primary
  | secondary
  deriving Repr, DecidableEq

/-- A two-year period of a teacher or professional associate (see the module doc). -/
structure Period where
  school : School
  /-- Whole months worked in the first teaching year. -/
  monthsFirst : Nat
  /-- Whole months worked in the second teaching year. -/
  monthsSecond : Nat
  deriving Repr, DecidableEq

/-- Whether the grade for the two-year period is given. -/
inductive Outcome where
  | assessed
  | notAssessed
  deriving Repr, DecidableEq

/-- Two readings of 'jedanput u dvije godine'. -/
inductive Reading where
  | calendar
  | yearsWorked
  deriving Repr, DecidableEq

def WorkToAssess (p : Period) : Prop := 0 < p.monthsFirst + p.monthsSecond

/-- The scope of the two laws' rule: some work in the period; on `.yearsWorked`, at least six months in each year. -/
def Due (r : Reading) (p : Period) : Prop :=
  WorkToAssess p ∧ (r = .yearsWorked → 6 ≤ p.monthsFirst ∧ 6 ≤ p.monthsSecond)

/-- Zakon o osnovnoj školi čl. 64 st. 1 (quoted above). Conditions encoded: a primary school, `Due`. Compliant: assessed. In force
1 September 2001. -/
def onceInTwoYears (r : Reading) : Norm Period Outcome :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o osnovnoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 64 st. 1" }
    enacted := 20010901
    scope := fun p => p.school = .primary ∧ Due r p
    deontic := .duty fun _ c => c = .assessed }

/-- Zakon o srednjoj školi čl. 90 st. 1 (quoted above): the same rule for a secondary school. In force 1 September 2001. -/
def onceInTwoYearsSecondary (r : Reading) : Norm Period Outcome :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 90 st. 1" }
    enacted := 20010901
    scope := fun p => p.school = .secondary ∧ Due r p
    deontic := .duty fun _ c => c = .assessed }

/-- Rulebook čl. 4 st. 2 with čl. 3 st. 1 (quoted above). Condition encoded: less than six months' work in a teaching year of the period.
Compliant: not assessed. In force 10 June 2021 (čl. 41). -/
def shortWork : Norm Period Outcome :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
        act := "Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu",
        gazette := "Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25", article := "čl. 4 st. 2" }
    enacted := 20210610
    scope := fun p => p.monthsFirst < 6 ∨ p.monthsSecond < 6
    deontic := .duty fun _ c => c = .notAssessed }

def witness (k : School) : Period := { school := k, monthsFirst := 2, monthsSecond := 10 }

theorem due_witness (k : School) : Due .calendar (witness k) :=
  ⟨show 0 < 2 + 10 by decide, fun h => Reading.noConfusion h⟩

theorem short_witness (k : School) : shortWork.applies (witness k) :=
  Norm.applies_of_no_exceptions rfl (Or.inl (show 2 < 6 by decide))

theorem collide : Collide (onceInTwoYears .calendar) shortWork (witness .primary) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, due_witness _⟩, short_witness _,
    fun _ ⟨h1, h2⟩ => Outcome.noConfusion (h1.symm.trans h2)⟩

/-- The witness in words: a permanently employed primary-school teacher with the professional examination is on maternity leave for most of
one teaching year (two months' work) and teaches the whole of the next (ten months). Given the grade for the two years, the school breaks
čl. 4 st. 2 of the rulebook; without it, two years pass without the assessment the law orders. -/
theorem conflict : GenuineConflict (onceInTwoYears .calendar) shortWork :=
  ⟨witness .primary, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same teacher in a secondary school. -/
theorem conflict_secondary : GenuineConflict (onceInTwoYearsSecondary .calendar) shortWork :=
  ⟨witness .secondary,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, due_witness _⟩, short_witness _,
      fun _ ⟨h1, h2⟩ => Outcome.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On the reading not taken nothing collides: the period only starts to count with enough work. -/
theorem no_collision_yearsWorked (p : Period) :
    ¬ Collide (onceInTwoYears .yearsWorked) shortWork p ∧ ¬ Collide (onceInTwoYearsSecondary .yearsWorked) shortWork p := by
  have key : Due .yearsWorked p → ¬ (p.monthsFirst < 6 ∨ p.monthsSecond < 6) := by
    intro h hs
    have := h.2 rfl
    omega
  exact ⟨fun ⟨⟨h, _⟩, ⟨hs, _⟩, _⟩ => key h.2 hs, fun ⟨⟨h, _⟩, ⟨hs, _⟩, _⟩ => key h.2 hs⟩

/-- Control: a teacher who worked at least six months in both years is assessed under all three acts. -/
theorem no_collision_full_work (r : Reading) (p : Period) (h1 : 6 ≤ p.monthsFirst) (h2 : 6 ≤ p.monthsSecond) :
    ¬ Collide (onceInTwoYears r) shortWork p := by
  intro ⟨_, ⟨hs, _⟩, _⟩
  have hs' : p.monthsFirst < 6 ∨ p.monthsSecond < 6 := hs
  omega

end BihLaw.Findings.Bih1661
