import BihLaw.Definitions

/-!
# BIH-2934 (rejected): are empty cases and bullets ammunition in Kanton Sarajevo? (čl. 5 st. 1 tač. b item 1 against čl. 5 st. 2 tač. i)

`definition_defect`, failure `unsatisfiable` as recorded (MH-1673), rejected in MH-2046. Zakon o nabavljanju, držanju i nošenju oružja i municije, Službene novine Kantona Sarajevo 18/26.

**The text.**
* čl. 5 st. 1 tač. b item 1: '"municija" su meci kao cjelina ili njegovi sastavni dijelovi, uključujući čahure, inicijalne kapisle, potisno punjenje, zrna ili projektili koji se koriste u vatrenom oružju'
* čl. 5 st. 2: 'U smislu ovog zakona ne smatra se oružjem i municijom: … i) neeksplozivne komponente municije; j) lažna municija.'
* čl. 5 st. 1 tač. a item 2, on firearms: '… osim izuzetaka u stavu (2) ovog člana'.

**The candidate's reading** (`Role.beside`): st. 2 is a second definition beside st. 1. Then a brass case is ammunition by item 1 and is not by st. 2, and no meaning satisfies both (`beside_unsatisfiable`).

**Why the candidate is rejected** (`Role.exception`): the law itself says what st. 2 is. Item 2 of tač. a calls its items 'izuzeci', and st. 2 is one sentence with one list for weapons and ammunition; it cannot be a list of
exceptions for the first and a second definition for the second. Its form says the same: 'ne smatra se' takes out things the words of st. 1 would take in, in the same article ('dekorativno oružje', defined as 'oružje';
'lažna municija', defined as 'municija'). So the definitions have a meaning (`exception_satisfiable`, the rejection) and fix it (`exception_determined`): a whole round, a primer and powder are ammunition, an empty case and a bullet
without explosive are not. An inference: tač. b does not repeat the reference to st. 2. The law of Bosansko-podrinjski kanton says it in a heading (čl. 4, 'Izuzeci od pojma oružja i municije').

**What remains**: with st. 2 as an exception the words 'čahure' and 'zrna ili projektili' in item 1 keep little effect (`case_word_idle`). That is a drafting slip and no lack of a meaning.
-/

namespace BihLaw.Findings.Bih2934

open BihLaw BihLaw.Definitions

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Kantona Sarajevo 18/26", article }

inductive Term where
  | municija
  deriving DecidableEq, Repr

inductive Kind where
  | wholeRound | case | primer | charge | projectile | other
  deriving DecidableEq, Repr

structure Thing where
  kind : Kind
  /-- made for a firearm (item 1) -/
  forFirearm : Bool
  /-- holds explosive or propellant -/
  explosive : Bool
  /-- 'lažna municija' (item 2): no primer, powder or explosive charge -/
  dummy : Bool
  deriving DecidableEq, Repr

def isComponent (x : Thing) : Bool :=
  match x.kind with
  | .case | .primer | .charge | .projectile => true
  | _ => false

/-- Item 1: a whole round or one of its parts, for a firearm. -/
def named (x : Thing) : Bool := (decide (x.kind = .wholeRound) || isComponent x) && x.forFirearm

/-- St. 2 tač. i and j. Tač. g and h (ammunition for air weapons and bows) never meet item 1, which speaks of firearms; tač. a to f are about weapons and objects. -/
def excluded (x : Thing) : Bool := (isComponent x && !x.explosive) || x.dummy

/-- What st. 2 is beside st. 1. -/
inductive Role where
  | beside
  | exception
  deriving DecidableEq, Repr

/-- čl. 5 st. 1 tač. b item 1 (quoted above), on reading `r`. -/
def item1 (r : Role) : Definition Term Thing :=
  { term := .municija, source := zakon "čl. 5 st. 1 tač. b item 1", scope := "Pojmovi korišteni u ovom zakonu",
    quote := "\"municija\" su meci kao cjelina ili njegovi sastavni dijelovi, uključujući čahure, inicijalne kapisle, potisno punjenje, zrna ili projektili koji se koriste u vatrenom oružju",
    meaning := fun _ x => match r with
      | .beside => named x
      | .exception => named x && !excluded x }

/-- čl. 5 st. 2 (quoted above): what it lists is not ammunition; of other things it says nothing. -/
def paragraph2 : Definition Term Thing :=
  { term := .municija, source := zakon "čl. 5 st. 2 tač. i, j", scope := "U smislu ovog zakona",
    quote := "U smislu ovog zakona ne smatra se oružjem i municijom: … i) neeksplozivne komponente municije; j) lažna municija.",
    meaning := fun m x => m .municija x && !excluded x }

def municija (r : Role) : DefinitionSet Term Thing :=
  { defs := [item1 r, paragraph2],
    defined := by intro t; cases t; exact ⟨item1 r, by simp, rfl⟩,
    readings := [
      { words := "U smislu ovog zakona ne smatra se oružjem i municijom",
        source := zakon "čl. 5 st. 2",
        taken := match r with
          | .beside => "a second definition beside st. 1"
          | .exception => "the exceptions to st. 1",
        why := "st. 1 tač. a item 2 calls the items of st. 2 'izuzeci', and st. 2 is one list for weapons and ammunition; tač. b does not repeat the reference, and on the other reading the definitions have no meaning" },
      { words := "neeksplozivne komponente municije",
        source := zakon "čl. 5 st. 2 tač. i",
        taken := "the parts of a round that hold no explosive or propellant, an empty case among them",
        why := "the law does not define the words; item 11 describes the case as the part that holds the powder, which is a part of its own" }] }

/-- An empty brass case for a rifle round. -/
def brassCase : Thing := { kind := .case, forFirearm := true, explosive := false, dummy := false }

/-- Control: side by side the two paragraphs leave no meaning. -/
theorem beside_unsatisfiable : DefinitionUnsatisfiable (municija .beside) := by
  apply unsatisfiable_of
  intro m hm
  have h₁ := congrFun (hm (item1 .beside) (by simp [municija])) brassCase
  have h₂ := congrFun (hm paragraph2 (by simp [municija])) brassCase
  have e₁ : m .municija brassCase = true := h₁
  have e₂ : m .municija brassCase = (m .municija brassCase && !excluded brassCase) := h₂
  rw [e₁] at e₂
  exact absurd e₂ (by decide)

/-- Item 1 without what st. 2 takes out. -/
def meaning : Term → Thing → Bool
  | .municija => fun x => named x && !excluded x

/-- **The rejection.** With st. 2 as the exceptions to st. 1 the definitions have a meaning. -/
theorem exception_satisfiable : ¬ DefinitionUnsatisfiable (municija .exception) :=
  not_unsatisfiable_of_satisfied (m := meaning) (by
    intro d hd
    simp only [municija, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl
    · rfl
    · funext x
      show (named x && !excluded x) = ((named x && !excluded x) && !excluded x)
      cases named x <;> cases excluded x <;> rfl)

/-- … and fix it. -/
theorem exception_determined : (municija .exception).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  have e₁ := h₁ (item1 .exception) (by simp [municija])
  have e₂ := h₂ (item1 .exception) (by simp [municija])
  exact e₁.trans e₂.symm

/-- The empty case is not ammunition in that meaning. -/
theorem brass_case_out : meaning .municija brassCase = false := rfl

/-- A primer is: item 1 keeps its effect for the parts with explosive. -/
theorem primer_in : meaning .municija { brassCase with kind := .primer, explosive := true } = true := rfl

/-- So is a whole live round. -/
theorem round_in : meaning .municija { brassCase with kind := .wholeRound, explosive := true } = true := rfl

/-- What remains: an empty case is never ammunition, so item 1 names 'čahure' without effect for them. -/
theorem case_word_idle (x : Thing) (hk : x.kind = .case) (he : x.explosive = false) : meaning .municija x = false := by
  cases x
  simp_all [meaning, excluded, isComponent]

end BihLaw.Findings.Bih2934
