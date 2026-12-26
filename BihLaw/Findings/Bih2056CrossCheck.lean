import BihLaw.Defeasible

/-!
# BIH-2056, cross-check (MH-1821)

Second formalization, written without reading `BihLaw.Findings.Bih2056` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1821 and the text in `corpus/`.

**The rulebook**, čl. 3 st. 4: "Izuzetno od stava (1) ovog člana, dio programa specijalizantskog, odnosno
subspecijalizantskog staža za magistre farmacije može se obavljati i u farmaceutskoj industriji, prehrambenoj industriji,
laboratorijama za ispitivanje lijekova pri agencijama za lijekove i medicinska sredstva, laboratorijama za ispitivanje
kvaliteta hrane pri agencijama za sigurnost hrane, laboratorijama za ispitivanje vode i dr." St. 5 and 6 set the conditions
the place must meet, čl. 7 st. 4 and čl. 9 st. 4 require the minister's approval of it.

**The law**, čl. 155 st. 1: "Specijalizacije i subspecijalizacije mogu se obavljati na fakultetima zdravstvenog usmjerenja
i ovlašćenim zdravstvenim ustanovama." The list is read as closed: st. 2 lets the minister lay down only "uslove za
zdravstvene ustanove i fakultete zdravstvenog usmjerenja u kojima se obavlja specijalizantski, odnosno subspecijalizantski
staž", and names one other place, training abroad ("uslove za obavljanje … staža u inostranstvu"; čl. 158 st. 1), an
exception below. The sentence speaks of specialisations without distinguishing the whole programme from a part of it.
Čl. 153 st. 2 leaves the branches, duration and programme to the rulebook, not the places.
-/

namespace BihLaw.Findings.Bih2056CrossCheck

open BihLaw

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika"
    gazette := "Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26"
    article }

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13"
    article }

/-- Where the training is done. -/
inductive Place where
  /-- 'fakultet zdravstvenog usmjerenja' -/
  | fakultet
  /-- 'zdravstvena ustanova' -/
  | zdravstvenaUstanova
  | farmaceutskaIndustrija
  | prehrambenaIndustrija
  /-- laboratory testing medicines, at an agency for medicines and medical devices -/
  | laboratorijaLijekova
  /-- laboratory testing the quality of food, at an agency for food safety -/
  | laboratorijaHrane
  | laboratorijaVode
  deriving DecidableEq, Repr

/-- A part or the whole of a specialist (or subspecialist) training to be done at a place. -/
structure Situation where
  place : Place
  /-- the trainee is a 'magistar farmacije' -/
  pharmacist : Bool
  /-- only 'dio programa' is done there -/
  partOnly : Bool
  /-- the place is outside the country ('u inostranstvu') -/
  abroad : Bool
  /-- čl. 3 st. 5 with st. 1 a), b), e), f): the work of the programme, space and equipment, library, quality monitoring -/
  premisesMet : Bool
  /-- čl. 3 st. 6: years of the specialist permanently employed there, in the branch -/
  specialistYears : Nat
  /-- čl. 3 st. 6: graduates in technology, chemistry, informatics and related occupations -/
  otherStaff : Bool
  /-- the minister has approved the place (čl. 9 st. 1 and 4; law: 'ovlašćenim') -/
  approved : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | trainThere
  | trainElsewhere
  deriving DecidableEq, Repr

/-- The places čl. 3 st. 4 names ('i dr.' is left out: every place under it is one more case of the same permission). -/
def Industrial (p : Place) : Prop := p ≠ .fakultet ∧ p ≠ .zdravstvenaUstanova

/-- Čl. 3 st. 4, with the conditions of st. 5 and 6 and the approval of čl. 7 st. 4 and 9 st. 4: part of a pharmacist's
training may be done in the named industries and laboratories. -/
def industryAllowed : Norm Situation Conduct where
  source := pravilnik "čl. 3 st. 4"
  enacted := 20201027
  scope s := Industrial s.place ∧ s.pharmacist = true ∧ s.partOnly = true ∧ s.premisesMet = true ∧
    5 ≤ s.specialistYears ∧ s.otherStaff = true ∧ s.approved = true
  deontic := .permission fun _ c => c = .trainThere

/-- Čl. 155 st. 2 al. 4 and čl. 158 st. 1: training abroad has its own rules. -/
def trainingAbroad : Exception Situation where
  source := zakon "čl. 155 st. 2; čl. 158 st. 1"
  holds s := s.abroad = true

/-- Čl. 155 st. 1: every specialisation and subspecialisation. It is done at a faculty or an authorised health institution. -/
def lawfulPlaces : Norm Situation Conduct where
  source := zakon "čl. 155 st. 1"
  enacted := 20100810
  scope _ := True
  exceptions := [trainingAbroad]
  deontic := .duty fun s c =>
    c = .trainThere → s.place = .fakultet ∨ (s.place = .zdravstvenaUstanova ∧ s.approved = true)

/-- A pharmacist is to do part of the training in a medicines factory in the Federation that meets every condition of the
rulebook and has the minister's approval. -/
def witness : Situation := ⟨.farmaceutskaIndustrija, true, true, false, true, 5, true, true⟩

/-- The rulebook allows the training in the factory of `witness`; the factory is neither a faculty nor a health institution,
the only places the law allows. A bylaw against its law is not settled. -/
theorem conflict : GenuineConflict industryAllowed lawfulPlaces :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, by decide⟩, rfl, rfl, rfl, by decide, rfl, rfl⟩,
      ⟨trivial, by
        intro e he hs
        cases he with
        | head => cases hs
        | tail _ h => cases h⟩,
      .trainThere, rfl, fun hc => by
        rcases hc rfl with h | ⟨h, _⟩ <;> cases h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The place alone causes it: every training in the Federation the rulebook's paragraph allows collides. -/
theorem collides_everywhere {s : Situation} (h : industryAllowed.scope s) (hd : s.abroad = false) :
    Collide industryAllowed lawfulPlaces s :=
  ⟨Norm.applies_of_no_exceptions rfl h,
    ⟨trivial, by
      intro e he hs
      cases he with
      | head => have h2 : s.abroad = true := hs; rw [hd] at h2; cases h2
      | tail _ h => cases h⟩,
    .trainThere, rfl, fun hc => by
      rcases hc rfl with h' | ⟨h', _⟩
      · exact h.1.1 h'
      · exact h.1.2 h'⟩

end BihLaw.Findings.Bih2056CrossCheck
