import BihLaw.Definitions

/-!
# BIH-2764: 'trofej divljači' in the FBiH Zakon o lovstvu: processed so that it can be scored (čl. 2 st. 11), or a list of parts, processed or not (čl. 64 st. 1)

`definition_defect`, failure `unsatisfiable`. Formalized in MH-1989. Text: Službene novine Federacije BiH 4/06, 8/10, 81/14; čl. 2 was replaced whole by 81/14 čl. 2, čl. 64 is of 2006.
* čl. 2 st. 11: 'Trofej divljači predstavlja divljač ili određeni dio divljači, obrađen na odgovarajući način, tako da se može ocjenjivati prema međunarodnim formulama za ocjenu trofeja;'
* čl. 64 st. 1: 'Trofejima od divljači, u smislu ovog Zakona, smatraju se rogovi srndaća, jelena, jelena lopatara, divojarca, divokoze, muflona i alpskog kozoroga, kljove divljeg vepra, lubanja i krzno medvjeda, vuka i divlje mačke,
  lubanja jazavca i lisice, kao i cijeli primjerak velikog i malog tetrijeba.'

The horns of a roebuck just shot are a trophy by čl. 64 st. 1 and, unprocessed, not by čl. 2 st. 11 (`defect`). It matters for the paper they need to leave the ground: a trophy sheet (čl. 64 st. 2) or the user's certificate (čl. 63 st. 1).

**The reading** (`Reading`). The theorem rests on both as full definitions. If the two are read together (a listed part, once processed), or one of them decides, one meaning remains. For reading them together speaks that the trophy sheet has the
trophy's value (čl. 67 st. 3 takes the medals from it), which supposes scoring; against it, that čl. 64 st. 1 says 'u smislu ovog Zakona' and asks for no processing. No words decide.
-/

namespace BihLaw.Findings.Bih2764

open BihLaw BihLaw.Definitions

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu",
    gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article }

inductive Term where
  /-- 'trofej divljači', 'trofej od divljači' -/
  | trofej
  deriving DecidableEq, Repr

inductive Vrsta where
  | srndac | jelen | jelenLopatar | divojarac | divokoza | muflon | alpskiKozorog | divljiVepar | medvjed | vuk | divljaMacka
  | jazavac | lisica | velikiTetrijeb | maliTetrijeb
  /-- any other game -/
  | druga
  deriving DecidableEq, Repr

inductive Dio where
  | rogovi | kljove | lubanja | krzno | cijeliPrimjerak
  /-- any other part -/
  | drugi
  deriving DecidableEq, Repr

/-- Game that was shot, or a part of it. -/
structure Predmet where
  vrsta : Vrsta
  dio : Dio
  /-- 'obrađen na odgovarajući način' -/
  obradjen : Bool
  /-- processed so, it can be scored by the international formulas -/
  ocjenjiv : Bool
  deriving DecidableEq, Repr

/-- The list of čl. 64 st. 1. -/
def naPopisu (x : Predmet) : Bool :=
  match x.vrsta, x.dio with
  | .srndac, .rogovi | .jelen, .rogovi | .jelenLopatar, .rogovi | .divojarac, .rogovi | .divokoza, .rogovi | .muflon, .rogovi
  | .alpskiKozorog, .rogovi | .divljiVepar, .kljove | .medvjed, .lubanja | .medvjed, .krzno | .vuk, .lubanja | .vuk, .krzno
  | .divljaMacka, .lubanja | .divljaMacka, .krzno | .jazavac, .lubanja | .lisica, .lubanja | .velikiTetrijeb, .cijeliPrimjerak
  | .maliTetrijeb, .cijeliPrimjerak => true
  | _, _ => false

def obradjenZaOcjenu (x : Predmet) : Bool := x.obradjen && x.ocjenjiv

inductive Reading where
  /-- each a full definition for the whole law (the finding's reading) -/
  | bothFull
  /-- one definition in two places: a listed part, once processed -/
  | together
  /-- čl. 2 st. 11 decides -/
  | glossaryDecides
  /-- čl. 64 st. 1 decides -/
  | listDecides
  deriving DecidableEq, Repr

/-- čl. 2 st. 11 (quoted above), on reading `r`. -/
def def2 (r : Reading) : Definition Term Predmet :=
  { term := .trofej, source := src "čl. 2 st. 11", scope := "U ovom zakonu u upotrebi su pojmovi sa slijedećim značenjem",
    quote := "Trofej divljači predstavlja divljač ili određeni dio divljači, obrađen na odgovarajući način, tako da se može ocjenjivati prema međunarodnim formulama za ocjenu trofeja",
    meaning := fun m x => match r with
      | .listDecides => m .trofej x
      | .together => obradjenZaOcjenu x && naPopisu x
      | _ => obradjenZaOcjenu x }

/-- čl. 64 st. 1 (quoted above), on reading `r`. -/
def def64 (r : Reading) : Definition Term Predmet :=
  { term := .trofej, source := src "čl. 64 st. 1", scope := "u smislu ovog Zakona",
    quote := "Trofejima od divljači, u smislu ovog Zakona, smatraju se rogovi srndaća, jelena, jelena lopatara, divojarca, divokoze, muflona i alpskog kozoroga, kljove divljeg vepra, lubanja i krzno medvjeda, vuka i divlje mačke, lubanja jazavca i lisice, kao i cijeli primjerak velikog i malog tetrijeba.",
    meaning := fun m x => match r with
      | .glossaryDecides => m .trofej x
      | .together => obradjenZaOcjenu x && naPopisu x
      | _ => naPopisu x }

def trofej (r : Reading) : DefinitionSet Term Predmet :=
  { defs := [def2 r, def64 r],
    defined := by
      intro t
      cases t
      exact ⟨def2 r, by simp, rfl⟩
    readings := [
      { words := "Trofej divljači predstavlja; Trofejima od divljači, u smislu ovog Zakona, smatraju se",
        source := src "čl. 2 st. 11; čl. 64 st. 1",
        taken := match r with
          | .bothFull => "two full definitions of one term for the whole law"
          | .together => "one definition in two places: a listed part, processed so that it can be scored"
          | .glossaryDecides => "čl. 2 st. 11 the definition, čl. 64 st. 1 examples"
          | .listDecides => "čl. 64 st. 1 the definition",
        why := "both speak for the whole law and neither refers to the other" },
      { words := "obrađen na odgovarajući način",
        source := src "čl. 2 st. 11",
        taken := "a condition of being a trophy",
        why := "it goes with 'divljač ili određeni dio divljači' and is what makes scoring possible" }] }

/-- The horns of a roebuck just shot, not yet processed. -/
def sirovi : Predmet := { vrsta := .srndac, dio := .rogovi, obradjen := false, ocjenjiv := true }

/-- **The defect.** On the reading `bothFull` the unprocessed horns are a trophy by čl. 64 st. 1 and not by čl. 2 st. 11, so no meaning of the term satisfies both. -/
theorem defect : DefinitionUnsatisfiable (trofej .bothFull) := by
  apply unsatisfiable_of
  intro m hm
  have h2 : m .trofej sirovi = false := congrFun (hm (def2 .bothFull) (by simp [trofej])) sirovi
  have h64 : m .trofej sirovi = true := congrFun (hm (def64 .bothFull) (by simp [trofej])) sirovi
  rw [h2] at h64
  cases h64

/-- Once the horns are processed the two agree. -/
theorem processed_agrees : obradjenZaOcjenu { sirovi with obradjen := true } = true ∧ naPopisu { sirovi with obradjen := true } = true := by decide

/-! ## The other readings -/

theorem together_satisfiable : ¬ DefinitionUnsatisfiable (trofej .together) :=
  not_unsatisfiable_of_satisfied (m := fun _ x => obradjenZaOcjenu x && naPopisu x) (by
    intro d hd
    simp only [trofej, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

theorem glossary_satisfiable : ¬ DefinitionUnsatisfiable (trofej .glossaryDecides) :=
  not_unsatisfiable_of_satisfied (m := fun _ => obradjenZaOcjenu) (by
    intro d hd
    simp only [trofej, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

theorem list_satisfiable : ¬ DefinitionUnsatisfiable (trofej .listDecides) :=
  not_unsatisfiable_of_satisfied (m := fun _ => naPopisu) (by
    intro d hd
    simp only [trofej, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

end BihLaw.Findings.Bih2764
