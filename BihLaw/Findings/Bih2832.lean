import BihLaw.Definitions

/-!
# BIH-2832: endangered habitat types by the Red list (čl. 64 st. 2) and by their state (čl. 65 st. 2), FBiH Zakon o zaštiti prirode

`definition_defect`, failure `unsatisfiable`. Formalized in MH-2006 from Službene novine Federacije BiH 66/13, 10/25 (amendments applied in corpus/).

A habitat type with a stable range, a lasting structure and its species in a good state can be on the Red list as a 'specifični primjer jedne ili više tipičnih prirodnih vrijednosti'. It is an endangered type by čl. 64 st. 2. By the three
tests of čl. 64 st. 3 it is in a favourable state, so by čl. 65 st. 2 it is not one (`defect`). It matters: čl. 65 st. 3 makes the areas of endangered types ecologically significant areas, where čl. 68 st. 2 forbids harmful works.

**The reading** (`Reading`). The theorem takes 'Tipovi ugroženih staništa' (čl. 64) and 'Ugroženi tipovi staništa' (čl. 65) as one term, each sentence a full definition. If čl. 65 alone says what is endangered (čl. 64 st. 2 then describes what
the list holds, or defines an expression of its own: `state_satisfiable`) or the list alone decides (`list_satisfiable`), one meaning remains. Signs point both ways. Čl. 65 st. 3 and 4, čl. 38 st. 2 and čl. 67 st. 1 name the 'rijetki'
types beside the endangered ones, while čl. 64 st. 2 counts types with a small range among them: that fits the narrow sense of čl. 65. But čl. 64 st. 2 is worded as a definition ('su tipovi staništa koji su utvrđeni Crvenom listom'), and nothing
else in the act says what the Red list of habitats is for.

What the minister finds (that a type belongs to a group of čl. 64 st. 2, that it is threatened) enters as a fact of the type, as the list records it.
-/

namespace BihLaw.Findings.Bih2832

open BihLaw BihLaw.Definitions

def zzp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti prirode"
    gazette := "Službene novine Federacije BiH 66/13, 10/25", article }

inductive Term where
  /-- 'ugroženi tipovi staništa' -/
  | ugrozeni
  /-- a habitat type 'u povoljnom stanju' -/
  | povoljno
  deriving DecidableEq, Repr

/-- A habitat type. -/
structure Tip where
  /-- čl. 64 st. 2: 'utvrđeni Crvenom listom staništa Federacije BiH' -/
  naCrvenojListi : Bool
  /-- 'u opasnosti od nestajanja unutar njihovog prirodnog područja' -/
  uOpasnosti : Bool
  /-- 'sa malim prirodnim područjem' -/
  maloPodrucje : Bool
  /-- 'specifični primjeri jedne ili više tipičnih prirodnih vrijednosti' -/
  primjer : Bool
  /-- čl. 64 st. 3: the range and area are stable or growing -/
  stabilno : Bool
  /-- čl. 64 st. 3: the structure and functions exist and will probably last -/
  struktura : Bool
  /-- čl. 64 st. 3: its species are in a favourable state -/
  vrstePovoljno : Bool
  /-- čl. 65 st. 2: 'prijeti nestanak' -/
  prijetiNestanak : Bool
  deriving DecidableEq, Repr

/-- How čl. 64 st. 2 and čl. 65 st. 2 stand to each other. -/
inductive Reading where
  /-- each a full definition of one term (the finding's reading) -/
  | bothFull
  /-- čl. 65 st. 2 says which types are endangered -/
  | stateDecides
  /-- the Red list says it, čl. 65 st. 2 only gives the usual case -/
  | listDecides
  deriving DecidableEq, Repr

def def64 (r : Reading) : Definition Term Tip :=
  { term := .ugrozeni, source := zzp "čl. 64 st. 2", scope := "",
    quote := "Tipovi ugroženih staništa su tipovi staništa koji su utvrđeni Crvenom listom staništa Federacije BiH, a odnose se na: … Staništa koja su specifični primjeri jedne ili više tipičnih prirodnih vrijednosti.",
    meaning := fun m x => match r with
      | .stateDecides => m .ugrozeni x
      | _ => x.naCrvenojListi && (x.uOpasnosti || x.maloPodrucje || x.primjer) }

def def65 (r : Reading) : Definition Term Tip :=
  { term := .ugrozeni, source := zzp "čl. 65 st. 2", scope := "",
    quote := "Ugroženi tipovi staništa su oni koji nisu u povoljnom stanju te im prijeti nestanak.",
    meaning := fun m x => match r with
      | .listDecides => m .ugrozeni x
      | _ => !(m .povoljno x) && x.prijetiNestanak }

def tests (x : Tip) : Bool := x.stabilno && x.struktura && x.vrstePovoljno

def state64 : Definition Term Tip :=
  { term := .povoljno, source := zzp "čl. 64 st. 3", scope := "",
    quote := "Određeni tip staništa je u povoljnom stanju, ako: - je njegovo prirodno područje rasprostranjenosti i površina koju pokriva stabilna ili se povećava;",
    meaning := fun _ x => tests x }

/-- Čl. 8 st. 3: the same three tests, joined by 'i'. -/
def state8 : Definition Term Tip :=
  { term := .povoljno, source := zzp "čl. 8 st. 3", scope := "U ovom Zakonu u upotrebi su pojmovi sa sljedećim značenjem:",
    quote := "Stanje očuvanosti staništa bit će doveden u \"povoljno stanje\" kada: - Njegovo prirodno područje rasprostranjenosti i površine koje na tom području zauzima su stabilna ili se povećavaju, i",
    meaning := fun _ x => tests x }

def staniste (r : Reading) : DefinitionSet Term Tip :=
  { defs := [def64 r, def65 r, state64, state8],
    defined := by
      intro t
      cases t
      · exact ⟨def64 r, by simp, rfl⟩
      · exact ⟨state64, by simp, rfl⟩
    readings := [
      { words := "Tipovi ugroženih staništa su …; Ugroženi tipovi staništa su oni …",
        source := zzp "čl. 64 st. 2; čl. 65 st. 2",
        taken := match r with
          | .bothFull => "one term, two full definitions for the whole act"
          | .stateDecides => "čl. 65 st. 2 the definition; čl. 64 st. 2 what the Red list holds, or another expression"
          | .listDecides => "čl. 64 st. 2 the definition; čl. 65 st. 2 the usual case",
        why := "two neighbouring articles of one chapter, neither confined to itself and neither referring to the other" },
      { words := "a odnose se na: … (three groups)",
        source := zzp "čl. 64 st. 2",
        taken := "one group is enough",
        why := "a habitat cannot be asked to be in danger, small in range and a typical example at once: the second group itself includes ranges small by nature" },
      { words := "\"povoljno stanje\" vrste ili tipa staništa je stanje koje u predvidljivoj budućnosti osigurava opstanak",
        source := zzp "čl. 8 st. 2",
        taken := "the general idea; čl. 8 st. 3 and čl. 64 st. 3 give its tests for habitats",
        why := "both lists end in a lasting survival of the type" }] }

/-- A habitat type listed as a typical example of a natural value, with a stable range, a lasting structure and its species in a good state. -/
def primjer : Tip :=
  { naCrvenojListi := true, uOpasnosti := false, maloPodrucje := false, primjer := true,
    stabilno := true, struktura := true, vrstePovoljno := true, prijetiNestanak := false }

/-- **The defect.** On the reading `bothFull` the type is endangered by čl. 64 st. 2 and not by čl. 65 st. 2, so no meaning satisfies both. -/
theorem defect : DefinitionUnsatisfiable (staniste .bothFull) := by
  apply unsatisfiable_of
  intro m hm
  have h64 := congrFun (hm (def64 .bothFull) (by simp [staniste])) primjer
  have h65 := congrFun (hm (def65 .bothFull) (by simp [staniste])) primjer
  have hp := congrFun (hm state64 (by simp [staniste])) primjer
  simp only [def64, def65, state64] at h64 h65 hp
  rw [h64, hp] at h65
  exact absurd h65 (by decide)

/-- The same gap the other way: a type that is failing and threatened but not yet on the list is endangered by čl. 65 st. 2 only. -/
theorem unlisted_differs (m : Term → Tip → Bool) (x : Tip) (hl : x.naCrvenojListi = false) (hs : x.stabilno = false) (ht : x.prijetiNestanak = true) :
    ¬ (staniste .bothFull).Satisfied m := by
  intro hm
  have h64 := congrFun (hm (def64 .bothFull) (by simp [staniste])) x
  have h65 := congrFun (hm (def65 .bothFull) (by simp [staniste])) x
  have hp := congrFun (hm state64 (by simp [staniste])) x
  simp only [def64, def65, state64, tests, hl, hs, ht] at h64 h65 hp
  rw [h64, hp] at h65
  simp at h65

/-! ## The other readings -/

def byState : Term → Tip → Bool
  | .ugrozeni => fun x => !(tests x) && x.prijetiNestanak
  | .povoljno => tests

def byList : Term → Tip → Bool
  | .ugrozeni => fun x => x.naCrvenojListi && (x.uOpasnosti || x.maloPodrucje || x.primjer)
  | .povoljno => tests

theorem state_satisfiable : ¬ DefinitionUnsatisfiable (staniste .stateDecides) :=
  not_unsatisfiable_of_satisfied (m := byState) (by
    intro d hd
    simp only [staniste, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl | rfl <;> rfl)

theorem list_satisfiable : ¬ DefinitionUnsatisfiable (staniste .listDecides) :=
  not_unsatisfiable_of_satisfied (m := byList) (by
    intro d hd
    simp only [staniste, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl | rfl <;> rfl)

theorem readings_differ : byState .ugrozeni primjer = false ∧ byList .ugrozeni primjer = true := by decide

end BihLaw.Findings.Bih2832
