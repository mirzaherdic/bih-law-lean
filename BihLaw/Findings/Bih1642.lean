import BihLaw.Findings.Bih1633

/-!
# BIH-1642: the access ramp at the main entrance of a school with a centre for inclusive practice in Unsko-sanski kanton: at least 120 cm wide (USK Pedagoški standardi i normativi za osnovno obrazovanje čl. 33 st. 3) and a clear width of exactly 90 cm (FBiH Uredba 48/09 čl. 10 st. 2 tač. 2)

Formalized in MH-1210.

**The cantonal standards** (Službeni glasnik Unsko-sanskog kantona 20/24, adopted by the cantonal Government, in force 19. 6. 2024, čl. 83).
* čl. 33 st. 3: 'Objekat unutar kojeg se nalazi Centar za razvoj inkluzivne prakse mora imati otklonjene arhitektonske barijere …, odnosno mora
  imati pristupnu rampu koja će premostiti stubište ispred glavnog ulaza u objekt. Širina rampe treba biti najmanje 120 cm, nagiba najviše 5% s
  rukohvatom na visini 60 i 90 cm.'
* čl. 2 st. 6: the standards 'obavezno i u potpunosti primjenjuju pri izgradnji novih školskih objekata'; older buildings reach them gradually.
* čl. 26 st. 8: a centre is part of a school ('škole koja u svom sastavu ima Centar').

**The federal decree** (Službene novine Federacije BiH 48/09, 99/14, in force 4. 8. 2009; not an official consolidated text).
* čl. 10 st. 1: 'Kosina se koristi kao uvjet pristupačnosti za potrebe savladavanja visinske razlike u unutarnjem ili vanjskom prostoru.'
* čl. 10 st. 2 tač. 2: 'svijetlu širinu od tačno 90 cm'.
* čl. 5 st. 1 and st. 2 tač. 7: the duties cover public buildings, a 'škola' among them.
* čl. 1 st. 2: 'Odredbe ove Uredbe ne mogu predstavljati ograničenje za primjenu uvjeta većeg stepena pristupačnosti kod planiranja i projektovanja
  građevina javne … namjene …'
* čl. 52 (reconstruction of heritage, with consent) and čl. 53 st. 1 (protected nature) take buildings out.

**The effect of čl. 1 st. 2.** It is a clause by which the decree gives way, so it is written as an exception of the federal norm. Whether
120 cm instead of 90 is a condition 'većeg stepena pristupačnosti' the decree does not say.
* For it: the decree's other widths are minimums, so more room usually counts as better; čl. 4 tač. 7 defines accessibility by unhindered
  movement; the canton asks for the wider ramp where persons with disabilities come most.
* Against it: this one width is 'tačno', beside items that say 'max.' and 'najmanje'. If every wider ramp were let through by čl. 1 st. 2, 'tačno'
  would mean 'najmanje'. The exact width keeps the handrails of both sides (tač. 7, 8) within reach.
So it is an `OpenTerm`, and the theorem has the hypothesis that the wider ramp has not been determined to be such a condition. Determined the
other way, nothing collides (`no_collision_if_greater`).

**The same width.** The standards say 'širina', the decree 'svijetla širina'. The cantonal width is read as the one the user has: the sentence
sets it for access without barriers, and kerbs or fences that widen only the structure serve no user. Read as the outer width of the structure, a
ramp of 120 cm around a lane of 90 cm would honour both (`compatible_if_outer_width`).

'treba biti' is read as a duty: the sentence gives the measures of the ramp that the building 'mora imati'. Slope (at most 5 % and at most 6 %)
and handrails (60 and 90 cm in both) agree.

**Priority.** Two legal orders and no clause of the one act on the other but čl. 1 st. 2: neither is settled (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1642

open BihLaw
open Bih1633 (decreeSource)

/-- A ramp at a building in Unsko-sanski kanton. -/
structure Ramp where
  /-- 'građevine odgojne i obrazovne namjene … škola' (decree čl. 5 st. 2 tač. 7). -/
  school : Bool
  /-- the building houses a 'Centar za razvoj inkluzivne prakse' (standards čl. 33 st. 3). -/
  centre : Bool
  /-- a new school building (standards čl. 2 st. 6). -/
  newBuilding : Bool
  /-- the ramp bridges the stairs in front of the main entrance (standards čl. 33 st. 3), a difference of level (decree čl. 10 st. 1). -/
  overMainStairs : Bool
  /-- departure at the reconstruction of heritage, with consent (decree čl. 52). -/
  heritageDeparture : Bool
  /-- protected nature whose aims the decree would endanger (decree čl. 53 st. 1). -/
  natureProtected : Bool
  deriving DecidableEq, Repr

/-- Clear width in cm. -/
abbrev Width := Nat

/-- Decree čl. 1 st. 2: whether the cantonal width is, at this ramp, a condition of a greater degree of accessibility. -/
def greaterDegree : OpenTerm Ramp :=
  { term := "uvjeta većeg stepena pristupačnosti"
    source := decreeSource "čl. 1 st. 2"
    decidedBy := "the authority that issues the building permit and the inspection (čl. 59), under court review"
    why := "the decree gives no measure of the degree: a wider ramp gives more room, one of the exact width keeps both handrails within reach" }

/-- Standards čl. 33 st. 3 (quoted above). Conditions encoded: a new school building with a centre; the ramp over the stairs of its main
entrance. Compliant: at least 120 cm. -/
def atLeast120 : Norm Ramp Width :=
  { source :=
      { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
        act := "Pedagoški standardi i normativi za osnovno obrazovanje",
        gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article := "čl. 33 st. 3" }
    enacted := 20240619
    scope := fun r => r.school = true ∧ r.centre = true ∧ r.newBuilding = true ∧ r.overMainStairs = true
    deontic := .duty fun _ w => 120 ≤ w }

/-- Decree čl. 1 st. 2 (quoted above) as an exception: the federal width is no limit on such a condition. -/
def greater : Exception Ramp :=
  { source := decreeSource "čl. 1 st. 2", holds := greaterDegree.Holds }

/-- Decree čl. 52: 'dopušteno je iznimno odstupiti od propisanih uvjeta pristupačnosti'. -/
def heritage : Exception Ramp :=
  { source := decreeSource "čl. 52", holds := fun r => r.heritageDeparture = true }

/-- Decree čl. 53 st. 1: 'neće se primijeniti odredbe ove Uredbe, ako bi se njihovom primjenom ugrozili ciljevi propisane zaštite'. -/
def nature : Exception Ramp :=
  { source := decreeSource "čl. 53 st. 1", holds := fun r => r.natureProtected = true }

/-- Decree čl. 10 st. 2 tač. 2 (quoted above). Conditions encoded: a building of čl. 5, here a school; a ramp over a difference of level.
Exceptions: čl. 1 st. 2 (open term), 52, 53. Compliant: exactly 90 cm. -/
def exactly90 : Norm Ramp Width :=
  { source := decreeSource "čl. 10 st. 2 tač. 2"
    enacted := 20090804
    scope := fun r => r.school = true ∧ r.overMainStairs = true
    exceptions := [greater, heritage, nature]
    deontic := .duty fun _ w => w = 90 }

/-- A new primary school with a centre and a ramp over the stairs of its main entrance. -/
def witness : Ramp :=
  { school := true, centre := true, newBuilding := true, overMainStairs := true, heritageDeparture := false, natureProtected := false }

/-- The witness in words: a new primary school in Unsko-sanski kanton houses a centre for inclusive practice and has a ramp over the stairs of
its main entrance. The standards ask for a width of at least 120 cm, the decree, which binds schools, for a clear width of exactly 90 cm, and the
wider ramp has not been determined to be a condition of a greater degree of accessibility. No width meets both. -/
theorem conflict (h : ¬ greaterDegree.Holds witness) : GenuineConflict atLeast120 exactly90 := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [exactly90, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · exact h
    · exact Bool.noConfusion
    · exact Bool.noConfusion
  · intro w ⟨h₁, h₂⟩
    have h₁' : 120 ≤ w := h₁
    rw [show w = 90 from h₂] at h₁'
    exact absurd h₁' (by decide)

/-- Determined the other way, the federal width gives way and nothing collides. -/
theorem no_collision_if_greater (r : Ramp) (h : greaterDegree.Holds r) : ¬ Collide atLeast120 exactly90 r :=
  fun hc => hc.2.1.2 _ (List.Mem.head _) h

/-- The reading not taken: the outer width of the structure (first) and the clear width inside it (second) are two measures, and one ramp
honours both acts. -/
theorem compatible_if_outer_width : ∃ w : Nat × Nat, w.2 ≤ w.1 ∧ 120 ≤ w.1 ∧ w.2 = 90 :=
  ⟨(120, 90), by decide⟩

end BihLaw.Findings.Bih1642
