import BihLaw.Defeasible

/-!
# BIH-1652: width of an access ramp in Kanton Sarajevo: at least 130 cm (KS Uredba 5/00 Prilog tač. 1.3.1) vs a clear width of exactly 90 cm (FBiH Uredba 48/09 čl. 10 st. 2 tač. 2)

Formalized in MH-1218. This module also holds the sources and the federal exceptions shared by BIH-1653, 1654, 1655 and 1657.

**The cantonal decree** (Službene novine Kantona Sarajevo 5/00, in force 11. 4. 2000; čl. 2 makes the annex part of it).
* Prilog tač. 1.3: 'Za potrebe savladavanja manjih visinskih razlika invalidskim kolicima, izgrađuju se rampe.'
* tač. 1.3.1: 'Rampom se smatra čvrsta, izravnana, hrapava površina koja povezuje dva nivoa …, čija je najmanja dopuštena širina
  130 cm i čije su nezaštićene strane ograđene u visini od 100 cm.'
* tač. 4.1: 'Sve javne zgrade, javne površine, zgrade kolektivnog stanovanja, te zgrade u kojima se mogu zapošljavati invalidna lica,
  moraju biti rampom ili u nivou povezani s javnom pješačkom površinom.'
* The KS Zakon o prostornom uređenju 24/17 čl. 180 has the decree 'primjenjuje se u smislu odredbi člana 67. stav (2) ovog zakona'.

**The federal decree** (Službene novine Federacije BiH 48/09, 99/14, in force 4. 8. 2009; not an official consolidated text).
* čl. 10 st. 1: 'Kosina se koristi kao uvjet pristupačnosti za potrebe savladavanja visinske razlike u unutarnjem ili vanjskom prostoru.'
* čl. 10 st. 2 tač. 2: 'svijetlu širinu od tačno 90 cm'.
* čl. 5 st. 1 to 3: public and business buildings of the list, residential and mixed buildings with ten or more flats.
* čl. 1 st. 2: 'Odredbe ove Uredbe ne mogu predstavljati ograničenje za primjenu uvjeta većeg stepena pristupačnosti …'
* čl. 52 (reconstruction of heritage, with consent) and čl. 53 (protected nature) take buildings out.

**Čl. 1 st. 2 is an open term.** Whether a ramp of 130 cm is a condition 'većeg stepena pristupačnosti' than one of exactly 90 cm is not
said. More room is easier to turn and pass in; but the decree writes 'tačno' here and 'najmanje' for its other widths, and asks for
handrails that can be gripped, which a user can hold on both sides at once only on a narrow ramp. If every wider ramp were a greater
degree, 'tačno' would mean 'najmanje'. The authority that decides on the permit determines it, so the clause is an exception with an
`OpenTerm`, and the theorem has the hypothesis that the authority has not found the wider ramp to be such a condition. If it has,
nothing collides (`no_collision_if_greater`).

**The same width.** The cantonal width is that of the levelled surface between the two levels, and its unprotected sides are fenced: the
fence stands at the sides of the surface, so the surface runs from fence to fence, which is the clear width of the federal decree. If
'širina' were the outer width of the whole structure, a structure of 130 cm around a lane of 90 cm would honour both
(`compatible_if_outer_width`).

**Priority.** Two legal orders and no clause in either act on the other: neither is settled (`unsettled_of_order_ne`). That the federal decree
is later does not decide across orders; the canton's law of 2017 keeps its decree in application.
-/

namespace BihLaw.Findings.Bih1652

open BihLaw

/-! ## Shared sources -/

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Uredba o urbanističko-tehničkim uvjetima, prostornim standardima i normativima za otklanjanje i sprječavanje stvaranja arhitektonsko-urbanističkih barijera za kretanje invalidnih lica koja koriste tehnička i ortopedska pomagala",
    gazette := "Službene novine Kantona Sarajevo 5/00", article }

def decreeSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o prostornim standardima, urbanističko-tehničkim uvjetima i normativima za sprječavanje stvaranja arhitektonsko-urbanističkih prepreka za osobe sa umanjenim tjelesnim mogućnostima",
    gazette := "Službene novine Federacije BiH 48/09, 99/14", article }

/-! ## Shared description of the building -/

/-- A building in Kanton Sarajevo designed after the cantonal law 24/17 entered into force (both decrees then apply; the federal
transitional rule for projects filed by 4. 8. 2009, čl. 64, is past). -/
structure Building where
  /-- 'javna zgrada' (KS tač. 4.1, 5). -/
  publicKS : Bool
  /-- 'zgrada kolektivnog stanovanja' (KS tač. 4.1). -/
  collectiveHousing : Bool
  /-- a building where persons with disabilities can be employed (KS tač. 4.1). -/
  canEmployDisabled : Bool
  /-- a public or business building of the federal list (čl. 5 st. 2). -/
  listedFed : Bool
  /-- number of flats (čl. 5 st. 3: ten or more). -/
  flats : Nat
  /-- reconstruction of a heritage building for which the competent institution consented to a departure (čl. 52). -/
  heritageDeparture : Bool
  /-- protected under nature protection rules, and the decree would endanger the aims of the protection (čl. 53 st. 1). -/
  natureProtected : Bool
  deriving DecidableEq, Repr

/-- KS tač. 4.1. -/
def Building.inKS (b : Building) : Prop :=
  b.publicKS = true ∨ b.collectiveHousing = true ∨ b.canEmployDisabled = true

/-- Čl. 5 st. 1 to 3 of the federal decree. -/
def Building.inFed (b : Building) : Prop :=
  b.listedFed = true ∨ 10 ≤ b.flats

/-- Čl. 52: 'dopušteno je iznimno odstupiti od propisanih uvjeta pristupačnosti, uz prethodno pribavljenu saglasnost'. -/
def heritage {S : Type} (f : S → Building) : Exception S :=
  { source := decreeSrc "čl. 52", holds := fun s => (f s).heritageDeparture = true }

/-- Čl. 53 st. 1: 'neće se primijeniti odredbe ove Uredbe, ako bi se njihovom primjenom ugrozili ciljevi propisane zaštite'. -/
def nature {S : Type} (f : S → Building) : Exception S :=
  { source := decreeSrc "čl. 53 st. 1", holds := fun s => (f s).natureProtected = true }

/-- Čl. 1 st. 2: the cantonal measure is a condition of a greater degree of accessibility than the federal one. -/
def greaterDegree (S : Type) : OpenTerm S :=
  { term := "uvjeta većeg stepena pristupačnosti"
    source := decreeSrc "čl. 1 st. 2"
    decidedBy := "the authority deciding on the building permit and the inspection (čl. 59), under court review"
    why := "the decree gives no scale for comparing two measures" }

/-- Čl. 1 st. 2 as an exception: the federal provision is no limit on such a condition. -/
def greater (S : Type) : Exception S :=
  { source := decreeSrc "čl. 1 st. 2", holds := (greaterDegree S).Holds }

/-- A new primary school. -/
def school : Building :=
  { publicKS := true, collectiveHousing := false, canEmployDisabled := true, listedFed := true, flats := 0,
    heritageDeparture := false, natureProtected := false }

/-! ## The ramp -/

/-- A ramp by which wheelchair users overcome a difference of level at a building. -/
structure Ramp where
  building : Building
  /-- the entrance is reached by a ramp and not in level (KS tač. 4.1; federal čl. 9, 10 st. 1, 16 st. 1). -/
  overcomesLevel : Bool
  deriving DecidableEq, Repr

/-- KS tač. 1.3.1 with 1.3 and 4.1 (quoted above). Conditions encoded: a building of tač. 4.1, joined to the public pedestrian area by a
ramp. Conduct: the width in centimetres between the fences. -/
def cantonal : Norm Ramp Nat :=
  { source := cantonSrc "Prilog tač. 1.3.1"
    enacted := 20000411
    scope := fun r => r.building.inKS ∧ r.overcomesLevel = true
    deontic := .duty fun _ w => 130 ≤ w }

/-- Čl. 10 st. 2 tač. 2 (quoted above). Conditions encoded: a building of čl. 5, a ramp used to overcome a difference of level (čl. 10
st. 1); exceptions of čl. 1 st. 2, 52 and 53. -/
def federal : Norm Ramp Nat :=
  { source := decreeSrc "čl. 10 st. 2 tač. 2"
    enacted := 20090804
    scope := fun r => r.building.inFed ∧ r.overcomesLevel = true
    exceptions := [greater Ramp, heritage Ramp.building, nature Ramp.building]
    deontic := .duty fun _ w => w = 90 }

def witness : Ramp := { building := school, overcomesLevel := true }

/-- The witness in words: a new primary school in Kanton Sarajevo has a ramp at its entrance. Under tač. 1.3.1 it may not be narrower than
130 cm; under čl. 10 st. 2 tač. 2 its clear width is exactly 90 cm. Unless the authority finds the wider ramp to be a condition of a
greater degree of accessibility, no width honours both. -/
theorem conflict (h : ¬ (greaterDegree Ramp).Holds witness) : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, ⟨⟨Or.inl rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · exact h
    · exact Bool.noConfusion
    · exact Bool.noConfusion
  · intro w ⟨h1, h2⟩
    have h1' : 130 ≤ w := h1
    have h2' : w = 90 := h2
    omega

/-- Control: where the authority finds the wider ramp to be such a condition, the federal width gives way. -/
theorem no_collision_if_greater (r : Ramp) (h : (greaterDegree Ramp).Holds r) : ¬ Collide cantonal federal r :=
  not_collide_of_defeated_right ⟨greater Ramp, List.mem_cons_self _ _, h⟩

/-- The reading not taken: outer width of the structure (first) and clear width inside it (second) are two measures, and both acts can
be honoured. -/
theorem compatible_if_outer_width : ∃ w : Nat × Nat, w.2 ≤ w.1 ∧ 130 ≤ w.1 ∧ w.2 = 90 :=
  ⟨(130, 90), by decide⟩

end BihLaw.Findings.Bih1652
