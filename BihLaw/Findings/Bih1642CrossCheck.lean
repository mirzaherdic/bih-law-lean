import BihLaw.Defeasible

/-!
# BIH-1642, cross-check (MH-1498)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

The access ramp before the main entrance of a building with a centre for inclusive practice in Unsko-sanski kanton:
'Širina rampe treba biti najmanje 120 cm' (USK standards, čl. 33 st. 3) against 'svijetlu širinu od tačno 90 cm'
(FBiH decree, čl. 10 st. 2 tač. 2).

Two questions decide the pair, and the texts settle neither:

1. Is a ramp of 120 cm a condition 'većeg stepena pristupačnosti'? Then čl. 1 st. 2 of the decree lets it be applied
   and nothing collides (`no_conflict_if_higher_degree`). The conflict is proved only where it is not (`conflict`).
2. Is the canton's 'širina rampe' the clear width? If it is the width of the whole structure with its kerbs, a ramp
   of 120 cm can be clear for exactly 90 cm (`overall_width_compatible`), unless the kerbs of 5 to 10 cm drawn in
   Slika 6 of the decree's annex bind too (`conflict_overall_width_with_drawing`).
-/

namespace BihLaw.Findings.Bih1642CrossCheck

/-- A building and the ramp before its main entrance. -/
structure Building where
  /-- 'Objekat unutar kojeg se nalazi Centar za razvoj inkluzivne prakse' -/
  housesCentre : Bool
  /-- 'stubište ispred glavnog ulaza u objekt', which the ramp must bridge -/
  stairsAtMainEntrance : Bool
  /-- the building is a new one; in earlier ones the standards are reached gradually (USK čl. 2 st. 6) -/
  newlyBuilt : Bool
  /-- a building 'javne i poslovne namjene' (decree čl. 5 st. 2: tač. 7 'škola', tač. 6 'ustanova za odgoj i
  obrazovanje osoba s invaliditetom') or 'stambene i stambeno-poslovne namjene' (čl. 5 st. 1) -/
  coveredPurpose : Bool
  /-- the case of čl. 52: reconstruction of a heritage building, the conditions would harm its authentic character,
  and the heritage institution has agreed -/
  heritageDeparture : Bool
  /-- the case of čl. 53 st. 1: protected nature area whose aims the decree's conditions would endanger -/
  natureProtection : Bool

/-- The ramp as built, in millimetres; slope in per mille. -/
structure Ramp where
  /-- 'svijetla širina': between the kerbs -/
  clear : Nat
  leftKerb : Nat
  rightKerb : Nat
  slope : Nat

def Ramp.overall (r : Ramp) : Nat := r.leftKerb + r.clear + r.rightKerb

def uredba (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o prostornim standardima, urbanističko-tehničkim uvjetima i normativima za sprječavanje stvaranja arhitektonsko-urbanističkih prepreka za osobe sa umanjenim tjelesnim mogućnostima",
    gazette := "Službene novine Federacije BiH 48/09, 99/14", article }

def standardi : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article := "čl. 33 st. 3" }

/-! ## The canton's norm -/

/-- čl. 33 st. 3: 'Objekat unutar kojeg se nalazi Centar za razvoj inkluzivne prakse … mora imati pristupnu rampu
koja će premostiti stubište ispred glavnog ulaza u objekt. Širina rampe treba biti najmanje 120 cm, nagiba najviše
5% …'. čl. 2 st. 6: 'Standardi se obavezno i u potpunosti primjenjuju pri izgradnji novih školskih objekata …, a u
ranije izgrađenim objektima … dostizat će se postupno'. `width` is the quantity 'širina rampe' names. -/
def cantonRamp (width : Ramp → Nat) : Norm Building Ramp :=
  { source := standardi
    enacted := 20240619
    scope := fun s => s.housesCentre = true ∧ s.stairsAtMainEntrance = true ∧ s.newlyBuilt = true
    deontic := .duty fun _ r => 1200 ≤ width r ∧ r.slope ≤ 50 }

/-! ## The decree's norm -/

/-- čl. 1 st. 2, whether the canton's wider ramp is such a condition in the case at hand. -/
def higherDegree : OpenTerm Building :=
  { term := "uvjeta većeg stepena pristupačnosti", source := uredba "čl. 1 st. 2",
    decidedBy := "the body that issues the building permit, and the federal and cantonal inspection (čl. 59)",
    why := "the decree gives no measure of the degree of accessibility; a wider ramp gives more room to pass and turn, but 'tačno' in čl. 10 may mean that both handrails are to stay within reach" }

/-- čl. 1 st. 2: 'Odredbe ove Uredbe ne mogu predstavljati ograničenje za primjenu uvjeta većeg stepena
pristupačnosti kod planiranja i projektovanja građevina javne, poslovne, … namjene … kao i svih
građevinsko-zanatskih i instalaterskih radova'. -/
def higherDegreeAllowed : Exception Building :=
  { source := uredba "čl. 1 st. 2", holds := higherDegree.Holds }

/-- čl. 52: 'dopušteno je iznimno odstupiti od propisanih uvjeta pristupačnosti, uz prethodno pribavljenu
saglasnost'. -/
def heritage : Exception Building :=
  { source := uredba "čl. 52", holds := fun s => s.heritageDeparture = true }

/-- čl. 53 st. 1: 'neće se primijeniti odredbe ove Uredbe, ako bi se njihovom primjenom ugrozili ciljevi
propisane zaštite'. -/
def nature : Exception Building :=
  { source := uredba "čl. 53 st. 1", holds := fun s => s.natureProtection = true }

/-- čl. 10 st. 2: 'Kosina mora … imati: 1) dopušteni nagib do max. 6%, 2) svijetlu širinu od tačno 90 cm'. 'Kosina'
is the ramp (čl. 9), used 'za potrebe savladavanja visinske razlike u unutarnjem ili vanjskom prostoru' (čl. 10 st. 1);
the buildings are those of čl. 5. -/
def decreeRamp : Norm Building Ramp :=
  { source := uredba "čl. 10 st. 2 tač. 2"
    enacted := 20090804
    scope := fun s => s.coveredPurpose = true ∧ s.stairsAtMainEntrance = true
    exceptions := [higherDegreeAllowed, heritage, nature]
    deontic := .duty fun _ r => r.clear = 900 ∧ r.slope ≤ 60 }

/-- The same with the kerbs of Slika 6 of the annex ('5-10' cm on each side of '90'), an integral part of the decree
(čl. 3 st. 1), read as binding. -/
def decreeRampWithDrawing : Norm Building Ramp :=
  { decreeRamp with
    deontic := .duty fun _ r => (r.clear = 900 ∧ r.slope ≤ 60) ∧
      (50 ≤ r.leftKerb ∧ r.leftKerb ≤ 100) ∧ (50 ≤ r.rightKerb ∧ r.rightKerb ≤ 100) }

/-! ## The conflict -/

/-- A newly built school in Bihać with a centre for inclusive practice and stairs before its main entrance. -/
def school : Building :=
  { housesCentre := true, stairsAtMainEntrance := true, newlyBuilt := true, coveredPurpose := true,
    heritageDeparture := false, natureProtection := false }

theorem decree_applies (h : ¬ higherDegree.Holds school) : decreeRamp.applies school := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [decreeRamp, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact h
  · simp [heritage, school]
  · simp [nature, school]

theorem canton_applies (w : Ramp → Nat) : (cantonRamp w).applies school :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem unsettled (w : Ramp → Nat) :
    ¬ Settled (cantonRamp w) decreeRamp ∧ ¬ Settled decreeRamp (cantonRamp w) :=
  unsettled_of_order_ne (by simp [cantonRamp, decreeRamp, standardi, uredba]) (fun h => h) (fun h => h)

/-- The new school's ramp must be at least 120 cm wide and exactly 90 cm clear. Read as widths of the same
passage, no ramp is both. It rests on that reading of 'širina rampe' and on the determination that the wider ramp is
**not** a condition of a higher degree of accessibility. -/
theorem conflict (h : ¬ higherDegree.Holds school) : GenuineConflict (cantonRamp Ramp.clear) decreeRamp := by
  refine ⟨school, ⟨canton_applies _, decree_applies h, ?_⟩, unsettled _⟩
  intro r ⟨h1, h2⟩
  have a := h1.1
  have b := h2.1
  omega

/-- With 'širina rampe' as the overall width, the conflict remains only if the kerbs drawn in Slika 6 bind:
90 + 2 × 10 = 110 cm at most. -/
theorem conflict_overall_width_with_drawing (h : ¬ higherDegree.Holds school) :
    GenuineConflict (cantonRamp Ramp.overall) decreeRampWithDrawing := by
  refine ⟨school, ⟨canton_applies _, decree_applies h, ?_⟩,
    unsettled_of_order_ne (by simp [cantonRamp, decreeRampWithDrawing, decreeRamp, standardi, uredba])
      (fun h => h) (fun h => h)⟩
  intro r ⟨h1, h2⟩
  have a := h1.1
  have b := h2.1.1
  have c := h2.2.1.2
  have d := h2.2.2.2
  simp only [Ramp.overall] at a
  omega

/-! ## What removes it -/

/-- Where the wider ramp is a condition of a higher degree of accessibility, čl. 1 st. 2 takes the case out of the
decree's limit: no conflict, on either reading of the width. -/
theorem no_conflict_if_higher_degree (w : Ramp → Nat) (h : ∀ s, higherDegree.Holds s) :
    ¬ GenuineConflict (cantonRamp w) decreeRamp := by
  intro ⟨s, hs⟩
  exact not_genuine_of_defeated (.inr ⟨higherDegreeAllowed, by simp [decreeRamp], h s⟩) hs

/-- With 'širina rampe' as the overall width and no fixed width of the kerbs (the text of čl. 10 fixes only their
height), one ramp honours both everywhere: 90 cm clear between kerbs of 15 cm. -/
theorem overall_width_compatible : ¬ GenuineConflict (cantonRamp Ramp.overall) decreeRamp := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨900, 150, 150, 50⟩ ⟨⟨by decide, by decide⟩, ⟨rfl, by decide⟩⟩

end BihLaw.Findings.Bih1642CrossCheck
