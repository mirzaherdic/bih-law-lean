import BihLaw.Definitions

/-!
# BIH-2831: 'ekološka mreža' as the European network of areas of interest to the EU (čl. 8) and as the system of connected ecologically significant areas (čl. 67 st. 3), FBiH Zakon o zaštiti prirode

`definition_defect`, failure `unsatisfiable`. Formalized in MH-2006 from Službene novine Federacije BiH 66/13, 10/25 (amendments applied in corpus/).

Until 10/25 the item of čl. 8 said the same as čl. 67 st. 3. 10/25 čl. 3 replaced it and left čl. 67 as it was. The two now differ in both directions:
* a site with a habitat type of interest to the EU that lies apart from every other significant area is in the network of čl. 8, and not in the 'sistem međusobno povezanih ili prostorno bliskih' areas of čl. 67 (`isolated`);
* a preserved forest complex linked to others by a corridor, with no habitat of interest to the EU, is in the network of čl. 67 and not in that of čl. 8 (`defect_forest`).

**Degrees.** Čl. 67 st. 3 asks that the areas 'značajno doprinose' to the natural balance, a matter of degree the law does not measure. It is not decided here: `Degrees` leaves it open and `defect` holds however it is judged, because it rests
on the isolated site. `defect_forest` takes the judgment as a hypothesis.

**The reading** (`Reading`). The theorem rests on both as full definitions for the whole act. If čl. 8 alone decides (`glossary_satisfiable`) or čl. 67 alone (`article_satisfiable`), one meaning remains. Signs in the act point both ways:
for čl. 8, the assessment of čl. 25 to 28, built on the 'ciljevi očuvanja i cjelovitost područja ekološke mreže', and čl. 1 and 58 on Natura 2000; for čl. 67, its st. 4 (the Government lays down the network), čl. 246
('ekološki značajnih područja kao dijelova ekološke mreže') and čl. 58 st. 6, added by the same 10/25, which counts wetlands of international importance. Nothing says which holds.
-/

namespace BihLaw.Findings.Bih2831

open BihLaw BihLaw.Definitions

def zzp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti prirode"
    gazette := "Službene novine Federacije BiH 66/13, 10/25", article }

inductive Term where
  /-- 'ekološka mreža' -/
  | mreza
  /-- 'ekološki značajno područje' -/
  | znacajno
  deriving DecidableEq, Repr

/-- An area in the Federation; the question is whether it belongs to the network. -/
structure Podrucje where
  /-- čl. 8: 'u kojima se nalaze prirodni stanišni tipovi i staništa divljih vrsta od interesa za Evropsku uniju' -/
  euInteres : Bool
  /-- čl. 67 st. 3: 'međusobno povezanih ili prostorno bliskih' -/
  povezano : Bool
  /-- čl. 67 st. 1: 'očuvane šumske cjeline' -/
  sumskaCjelina : Bool
  /-- another indent of čl. 67 st. 1, the second left out -/
  drugaAlineja : Bool
  /-- čl. 67 st. 1, second indent: 'područja stanišnog tipa' -/
  stanisniTip : Bool
  deriving DecidableEq, Repr

/-- How the words of degree are judged. Nothing below assumes anything of it. -/
structure Degrees where
  /-- čl. 67 st. 1, second indent, and st. 3: 'značajno doprinose očuvanju prirodne ravnoteže' -/
  znacajnoDoprinosi : Podrucje → Bool

/-- How čl. 8 and čl. 67 st. 3 stand to each other. -/
inductive Reading where
  /-- each a full definition (the finding's reading) -/
  | bothFull
  /-- čl. 8 says what the network is; čl. 67 st. 3 only describes it -/
  | glossaryDecides
  /-- čl. 67 st. 3 says what the network is; čl. 8 speaks of Natura 2000, a part of it -/
  | articleDecides
  deriving DecidableEq, Repr

def pojmovi : String := "U ovom Zakonu u upotrebi su pojmovi sa sljedećim značenjem:"

def def8 (r : Reading) : Definition Term Podrucje :=
  { term := .mreza, source := zzp "čl. 8 st. 1", scope := pojmovi,
    quote := "„ekološka mreža“ je koherentna evropska ekološka mreža sastavljena od područja u kojima se nalaze prirodni stanišni tipovi i staništa divljih vrsta od interesa za Evropsku uniju",
    meaning := fun m x => match r with
      | .articleDecides => m .mreza x
      | _ => x.euInteres }

def def67 (r : Reading) (g : Degrees) : Definition Term Podrucje :=
  { term := .mreza, source := zzp "čl. 67 st. 3", scope := "",
    quote := "Sistem međusobno povezanih ili prostorno bliskih ekološki značajnih područja, koja uravnoteženom biogeografskom raspoređenošću značajno doprinose očuvanju prirodne ravnoteže i biološke raznolikosti, čini ekološku mrežu.",
    meaning := fun m x => match r with
      | .glossaryDecides => m .mreza x
      | _ => m .znacajno x && x.povezano && g.znacajnoDoprinosi x }

/-- Čl. 67 st. 1, the list. Its second indent goes back to the network. -/
def defList (g : Degrees) : Definition Term Podrucje :=
  { term := .znacajno, source := zzp "čl. 67 st. 1", scope := "",
    quote := "Ekološki značajna područja su: … područja stanišnog tipa, koja značajno doprinose očuvanju prirodne ravnoteže jer čine dijelove ekološke mreže; … očuvane šumske cjeline;",
    meaning := fun m x => x.sumskaCjelina || x.drugaAlineja || (x.stanisniTip && g.znacajnoDoprinosi x && m .mreza x) }

/-- Čl. 8, the general idea which the list of čl. 67 st. 1 carries out. -/
def defArea : Definition Term Podrucje :=
  { term := .znacajno, source := zzp "čl. 8 st. 1", scope := pojmovi,
    quote := "\"ekološki značajno područje\" je područje koje u velikoj mjeri doprinosi očuvanju biološke raznolikosti u Federaciji BiH",
    meaning := fun m x => m .znacajno x }

def mreza (r : Reading) (g : Degrees) : DefinitionSet Term Podrucje :=
  { defs := [def8 r, def67 r g, defList g, defArea],
    defined := by
      intro t
      cases t
      · exact ⟨def8 r, by simp, rfl⟩
      · exact ⟨defArea, by simp, rfl⟩
    readings := [
      { words := "koherentna evropska ekološka mreža; Sistem … ekološki značajnih područja … čini ekološku mrežu",
        source := zzp "čl. 8 st. 1; čl. 67 st. 3",
        taken := match r with
          | .bothFull => "two full definitions of one term for the whole act"
          | .glossaryDecides => "čl. 8 the definition, čl. 67 st. 3 a description"
          | .articleDecides => "čl. 67 st. 3 the definition, čl. 8 the European part of the network",
        why := "neither refers to the other, čl. 67 has no words that confine it to its own article, and 10/25 replaced only the text of čl. 8" },
      { words := "sastavljena od područja u kojima se nalaze …",
        source := zzp "čl. 8 st. 1",
        taken := "an area that holds such a habitat belongs to the network, also when it lies apart from the others",
        why := "the item names no other condition for an area; 'koherentna' is said of the network as a whole. The forest (`defect_forest`) does not depend on this" },
      { words := "ekološki značajno područje",
        source := zzp "čl. 8 st. 1; čl. 67 st. 1",
        taken := "čl. 67 st. 1 lists what čl. 8 describes",
        why := "'Ekološki značajna područja su:' and a list; the isolated site does not depend on it" }] }

/-- A site with a habitat type of interest to the EU, far from every other significant area and joined to none. -/
def isolated : Podrucje := { euInteres := true, povezano := false, sumskaCjelina := false, drugaAlineja := true, stanisniTip := true }

/-- **The defect.** On the reading `bothFull`, and however the words of degree are judged, no meaning of the term satisfies both: the isolated site is in the network by čl. 8 and not by čl. 67 st. 3. -/
theorem defect (g : Degrees) : DefinitionUnsatisfiable (mreza .bothFull g) := by
  apply unsatisfiable_of
  intro m hm
  have h8 := congrFun (hm (def8 .bothFull) (by simp [mreza])) isolated
  have h67 := congrFun (hm (def67 .bothFull g) (by simp [mreza])) isolated
  simp only [def8, def67, isolated] at h8 h67
  rw [h8] at h67
  simp at h67

/-- A preserved forest complex linked to others by a corridor, with no habitat of interest to the EU. -/
def forest : Podrucje := { euInteres := false, povezano := true, sumskaCjelina := true, drugaAlineja := false, stanisniTip := false }

/-- The other direction: where the forest is judged to contribute significantly, it is in the network by čl. 67 st. 3 and not by čl. 8. -/
theorem defect_forest (g : Degrees) (h : g.znacajnoDoprinosi forest = true) (m : Term → Podrucje → Bool)
    (hm : (mreza .bothFull g).Satisfied m) : False := by
  have h8 := congrFun (hm (def8 .bothFull) (by simp [mreza])) forest
  have h67 := congrFun (hm (def67 .bothFull g) (by simp [mreza])) forest
  have hl := congrFun (hm (defList g) (by simp [mreza])) forest
  simp only [def8, def67, defList] at h8 h67 hl
  rw [h8, hl, h] at h67
  simp [forest] at h67

/-! ## The other readings -/

def listed (x : Podrucje) : Bool := x.sumskaCjelina || x.drugaAlineja

def european (g : Degrees) : Term → Podrucje → Bool
  | .mreza => fun x => x.euInteres
  | .znacajno => fun x => x.sumskaCjelina || x.drugaAlineja || (x.stanisniTip && g.znacajnoDoprinosi x && x.euInteres)

def domestic (g : Degrees) : Term → Podrucje → Bool
  | .mreza => fun x => listed x && x.povezano && g.znacajnoDoprinosi x
  | .znacajno => listed

/-- If čl. 8 alone decides, the definitions have a meaning … -/
theorem glossary_satisfiable (g : Degrees) : ¬ DefinitionUnsatisfiable (mreza .glossaryDecides g) :=
  not_unsatisfiable_of_satisfied (m := european g) (by
    intro d hd
    simp only [mreza, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl | rfl <;> rfl)

/-- … and so they have if čl. 67 st. 3 alone decides. -/
theorem article_satisfiable (g : Degrees) : ¬ DefinitionUnsatisfiable (mreza .articleDecides g) :=
  not_unsatisfiable_of_satisfied (m := domestic g) (by
    intro d hd
    simp only [mreza, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl | rfl
    · rfl
    · rfl
    · funext x
      simp only [defList, domestic, listed]
      cases x.sumskaCjelina <;> cases x.drugaAlineja <;> simp
    · rfl)

/-- The two readings part on the isolated site. -/
theorem readings_differ (g : Degrees) : european g .mreza isolated = true ∧ domestic g .mreza isolated = false := by
  constructor
  · rfl
  · simp [domestic, isolated]

end BihLaw.Findings.Bih2831
