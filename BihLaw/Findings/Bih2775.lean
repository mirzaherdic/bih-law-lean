import BihLaw.Definitions

/-!
# BIH-2775: 'ugroženo područje' in the FBiH Zakon o veterinarstvu, čl. 10 st. 4 and čl. 41 st. 1 (rejected)

`definition_defect`, failure claimed `unsatisfiable`. Decided in MH-1991. Službene novine Federacije BiH 46/00, not amended (`meta.json`).

* čl. 10 st. 2: 'Zaraženo područje, u smislu ovog zakona, jeste područje na kojem postoji jedan ili više izvora zaraze.'
* čl. 10 st. 4: 'Ugroženo područje, u smislu ovog zakona, jeste područje na koje se može prenijeti zarazna bolest iz zaraženog područja i na kojem postoje uvjeti za širenje zarazne bolesti.'
* čl. 41 st. 1: 'Zaraženu ili od zarazne bolesti ugroženu teritoriju kantona (u daljem tekstu: ugroženo područje) određuje kantonalni ministar.'

Read as two definitions for the whole act, no meaning fits an infected territory the minister has determined (`unsatisfiable_if_both_whole_act`). The act does not read them so:

* 'U daljem tekstu' says where the short name holds: in the text after čl. 41 st. 1.
* Before it the act keeps the two apart ('na zaraženom, ugroženom ili na zarazu sumnjivom području', čl. 40 st. 1 tač. 23). After it no rule names the 'zaraženo područje' beside the 'ugroženo' one (only čl. 48 speaks of blocking 'zaraženih mjesta i područja', within the 'ugroženo područje'), and the rules on the 'ugroženo područje' need the infected one: the federal
  minister determines it where the cantonal one does not (čl. 41 st. 2, 3), veterinarians are sent there to suppress the disease (čl. 44), the police help there to block 'zaraženih mjesta i područja' (čl. 48), consignments from it are
  stopped (čl. 55, 56, 61, 138), its blocking is paid from the budget (čl. 123 tač. 3). With the narrow meaning a consignment would be stopped if it came from the neighbourhood of an infected area and not for coming from that area
  itself (`narrow_empties_later_rules`).

So each text holds in its own part of the act, and the term has one meaning at every place (`short_name_satisfiable`, `short_name_determined`). An inference from 'u daljem tekstu' and the later rules, no clause.
-/

namespace BihLaw.Findings.Bih2775

open BihLaw BihLaw.Definitions

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu", gazette := "Službene novine Federacije BiH 46/00", article }

inductive Term where
  /-- 'zaraženo područje' -/
  | zarazeno
  /-- 'ugroženo područje' -/
  | ugrozeno
  deriving DecidableEq, Repr

/-- A territory, as a provision of the act speaks of it. -/
structure Podrucje where
  /-- the provision stands after the brackets of čl. 41 st. 1 -/
  after41 : Bool
  /-- 'postoji jedan ili više izvora zaraze' -/
  izvorZaraze : Bool
  /-- 'na koje se može prenijeti zarazna bolest iz zaraženog područja' -/
  mozeSePrenijeti : Bool
  /-- 'na kojem postoje uvjeti za širenje zarazne bolesti' -/
  uvjetiZaSirenje : Bool
  /-- the minister has determined it (čl. 41) -/
  odredeno : Bool
  deriving DecidableEq, Repr

/-- How far čl. 10 st. 4 and čl. 41 st. 1 reach. -/
inductive Reach where
  /-- each for the whole act (the candidate's reading) -/
  | bothWholeAct
  /-- čl. 41 st. 1 for the text after it, čl. 10 st. 4 for the text before -/
  | shortNameAfter41
  deriving DecidableEq, Repr

/-- čl. 10 st. 2 (quoted above). -/
def def10_2 : Definition Term Podrucje :=
  { term := .zarazeno, source := src "čl. 10 st. 2", scope := "u smislu ovog zakona",
    quote := "Zaraženo područje, u smislu ovog zakona, jeste područje na kojem postoji jedan ili više izvora zaraze.",
    meaning := fun _ x => x.izvorZaraze }

/-- The words of čl. 10 st. 4: threatened, and not itself the infected area the disease comes from. -/
def narrow (m : Term → Podrucje → Bool) (x : Podrucje) : Bool :=
  x.mozeSePrenijeti && x.uvjetiZaSirenje && !m .zarazeno x

/-- The words of čl. 41 st. 1: infected or threatened territory the minister has determined. -/
def wide (m : Term → Podrucje → Bool) (x : Podrucje) : Bool :=
  (m .zarazeno x || narrow m x) && x.odredeno

/-- čl. 10 st. 4 (quoted above); where the short name holds it says nothing. -/
def def10_4 (r : Reach) : Definition Term Podrucje :=
  { term := .ugrozeno, source := src "čl. 10 st. 4", scope := "u smislu ovog zakona",
    quote := "Ugroženo područje, u smislu ovog zakona, jeste područje na koje se može prenijeti zarazna bolest iz zaraženog područja i na kojem postoje uvjeti za širenje zarazne bolesti.",
    meaning := fun m x => match r with
      | .bothWholeAct => narrow m x
      | .shortNameAfter41 => if x.after41 then m .ugrozeno x else narrow m x }

/-- čl. 41 st. 1 (quoted above); before it the short name says nothing. -/
def def41 (r : Reach) : Definition Term Podrucje :=
  { term := .ugrozeno, source := src "čl. 41 st. 1", scope := "u daljem tekstu",
    quote := "Zaraženu ili od zarazne bolesti ugroženu teritoriju kantona (u daljem tekstu: ugroženo područje) određuje kantonalni ministar.",
    meaning := fun m x => match r with
      | .bothWholeAct => wide m x
      | .shortNameAfter41 => if x.after41 then wide m x else m .ugrozeno x }

def podrucja (r : Reach) : DefinitionSet Term Podrucje :=
  { defs := [def10_2, def10_4 r, def41 r],
    defined := by
      intro t
      cases t
      · exact ⟨def10_2, by simp, rfl⟩
      · exact ⟨def10_4 r, by simp, rfl⟩
    readings := [
      { words := "u daljem tekstu: ugroženo područje", source := src "čl. 41 st. 1",
        taken := match r with
          | .bothWholeAct => "a second definition for the whole act"
          | .shortNameAfter41 => "a short name for the text after it, where it takes the place of čl. 10 st. 4",
        why := "'u daljem tekstu' names the text that follows; after čl. 41 no rule names the 'zaraženo područje' beside the 'ugroženo' one, and the rules on the 'ugroženo područje' need the infected one" },
      { words := "područje na koje se može prenijeti zarazna bolest iz zaraženog područja", source := src "čl. 10 st. 4",
        taken := "an area other than the infected one",
        why := "the disease comes 'iz zaraženog područja'; if an infected area could count as threatened too, the two texts would be closer still" }] }

/-- The meaning the act gives the term: čl. 10 st. 4 up to čl. 41 st. 1, the short name after it. -/
def meaningOfAct : Term → Podrucje → Bool
  | .zarazeno => fun x => x.izvorZaraze
  | .ugrozeno => fun x =>
      if x.after41 then (x.izvorZaraze || (x.mozeSePrenijeti && x.uvjetiZaSirenje && !x.izvorZaraze)) && x.odredeno
      else x.mozeSePrenijeti && x.uvjetiZaSirenje && !x.izvorZaraze

theorem meaningOfAct_satisfies : (podrucja .shortNameAfter41).Satisfied meaningOfAct := by
  intro d hd
  simp only [podrucja, List.mem_cons, List.not_mem_nil, or_false] at hd
  rcases hd with rfl | rfl | rfl
  · rfl
  · funext x
    rcases x with ⟨a, b, c, d, e⟩
    cases a <;> rfl
  · funext x
    rcases x with ⟨a, b, c, d, e⟩
    cases a <;> rfl

/-- **No defect.** With the short name for the text after čl. 41 st. 1, the definitions have a meaning … -/
theorem short_name_satisfiable : ¬ DefinitionUnsatisfiable (podrucja .shortNameAfter41) :=
  not_unsatisfiable_of_satisfied meaningOfAct_satisfies

/-- … and only one. -/
theorem short_name_determined : (podrucja .shortNameAfter41).Determined := by
  apply determined_of
  have key : ∀ m, (podrucja .shortNameAfter41).Satisfied m → ∀ t, m t = meaningOfAct t := by
    intro m hm t
    have hz : m .zarazeno = fun x => x.izvorZaraze := hm def10_2 (by simp [podrucja])
    cases t with
    | zarazeno => exact hz
    | ugrozeno =>
      funext x
      have h1 := congrFun (hm (def10_4 .shortNameAfter41) (by simp [podrucja])) x
      have h2 := congrFun (hm (def41 .shortNameAfter41) (by simp [podrucja])) x
      rcases x with ⟨a, b, c, d, e⟩
      cases a
      · simpa [def10_4, narrow, hz, meaningOfAct] using h1
      · simpa [def41, wide, narrow, hz, meaningOfAct] using h2
  intro m₁ m₂ h₁ h₂ t
  rw [key m₁ h₁ t, key m₂ h₂ t]

/-! ## Controls -/

/-- An infected territory the minister has determined, as a provision after čl. 41 speaks of it. -/
def zarazenaTeritorija : Podrucje :=
  { after41 := true, izvorZaraze := true, mozeSePrenijeti := false, uvjetiZaSirenje := true, odredeno := true }

/-- The reading not taken: with both texts for the whole act, the infected territory is a threatened area by čl. 41 st. 1 and none by čl. 10 st. 4, so the term would have no meaning. -/
theorem unsatisfiable_if_both_whole_act : DefinitionUnsatisfiable (podrucja .bothWholeAct) := by
  apply unsatisfiable_of
  intro m hm
  have hz := congrFun (hm def10_2 (by simp [podrucja])) zarazenaTeritorija
  have h1 := congrFun (hm (def10_4 .bothWholeAct) (by simp [podrucja])) zarazenaTeritorija
  have h2 := congrFun (hm (def41 .bothWholeAct) (by simp [podrucja])) zarazenaTeritorija
  simp only [def10_2, def10_4, def41, wide, narrow, zarazenaTeritorija] at hz h1 h2
  rw [hz] at h1 h2
  rw [h1] at h2
  exact absurd h2 (by decide)

/-- With čl. 10 st. 4 alone the infected territory would be no 'ugroženo područje', and the later rules (čl. 44, 48, 55, 56, 61, 123) would not reach it; with the short name they do. -/
theorem narrow_empties_later_rules :
    narrow meaningOfAct zarazenaTeritorija = false ∧ meaningOfAct .ugrozeno zarazenaTeritorija = true := by decide

end BihLaw.Findings.Bih2775
