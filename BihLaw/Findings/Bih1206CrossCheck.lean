import BihLaw.Defeasible

/-!
# BIH-1206, cross-check (MH-1253)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene
novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22), čl. 1–39, 42–45, 47, 49, 51, 54–61, 63–65, 67–72; Okvirni zakon o
predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), read whole.

**Claim.** In a private kindergarten of Kanton Sarajevo the compulsory preschool year may be paid for by the parents'
participation under the cantonal law; the state framework law takes compulsory preschool education out of what parents may
support.

## Readings

* *State čl. 41 as a prohibition.* It lets parents support the programmes 'izuzev obaveznog predškolskog odgoja'. The
  founder provides the funds the programme needs (čl. 40 st. 1); čl. 41 lists what may be added, and takes the compulsory
  year out of it. Read otherwise the exception would have no effect. This is an argument *a contrario*, from an express
  exception and not from silence.
* *Costs that stay with the users* (state čl. 42, cantonal čl. 56): shorter and specialised programmes, and meals. The
  first are another kind of programme here (cantonal čl. 26 lists the compulsory one apart from them); meals are kept out
  of the conduct, which is money for carrying out the programme.
* *State čl. 16 st. 2* has the competent authorities regulate by law the conditions and ways of financing. It does not let
  them depart from čl. 41: their laws must accord with the framework law (čl. 51), and the exception of čl. 41 would
  otherwise bind nobody. The norm does not yield.
* *Cantonal čl. 17 st. 3* leaves the conditions and ways of financing the compulsory year to criteria of the Government.
  Criteria that shut out parents' participation would take the case out of čl. 55, so they are an exception. None are in
  the corpus.
* *Private institutions.* The cantonal Ministry finances the compulsory programme 'u javnim ustanovama' (čl. 57 st. 1
  tač. c). In a private one no provision puts it on the budget and čl. 55 stays open.
-/

namespace BihLaw.Findings.Bih1206CrossCheck

def zpoo (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

inductive Program where
  /-- Compulsory, in the year before primary school (cantonal čl. 17, 31; state čl. 16 st. 1). -/
  | obavezni
  /-- 'Kraći i specijalizirani programi' (cantonal čl. 56, state čl. 42). -/
  | kraciIliSpecijalizirani
  | drugi
  deriving DecidableEq, Repr

structure Finansiranje where
  predskolskaUstanovaKS : Bool
  /-- A public institution ('javna ustanova'); otherwise private. -/
  javna : Bool
  program : Program
  /-- Criteria of the Government (cantonal čl. 17 st. 3) shut out parents' participation in the compulsory programme. -/
  kriterijiIskljucujuRoditelje : Bool

/-- What a child's parents pay for the carrying out of the programme, in fening, meals left out. -/
abbrev Participacija := Nat

/-- Cantonal čl. 57 st. 1 tač. c: "[Ministarstvo ima obavezu da] finansira realizaciju programa obaveznog predškolskog
odgoja i obrazovanja u javnim ustanovama". -/
def javnaUstanova : Exception Finansiranje :=
  { source := zpoo "čl. 57 st. 1 tač. c", holds := fun s => s.javna = true ∧ s.program = .obavezni }

/-- Cantonal čl. 17 st. 3: "Uvjeti i načini finansiranja obaveznog predškolskog odgoja i obrazovanja se utvrđuju
kriterijima koje donosi Vlada." -/
def kriterijiVlade : Exception Finansiranje :=
  { source := zpoo "čl. 17 st. 3",
    holds := fun s => s.program = .obavezni ∧ s.kriterijiIskljucujuRoditelje = true }

/-- Cantonal čl. 55 tač. a: "Programi predškolskog odgoja i obrazovanja finansijski se mogu podržavati i na slijedeći
način: a) participacije roditelja djece;". The compulsory programme is one of the programmes of preschool upbringing and
education (čl. 26 st. 1, čl. 27 st. 2). -/
def participacijaRoditelja : Norm Finansiranje Participacija :=
  { source := zpoo "čl. 55 tač. a",
    scope := fun s => s.predskolskaUstanovaKS = true,
    exceptions := [javnaUstanova, kriterijiVlade],
    deontic := .permission fun _ _ => True }

/-- State čl. 41 tač. a: "Programi predškolskog odgoja i obrazovanja, izuzev obaveznog predškolskog odgoja, finansijski se
mogu podržavati i na sljedeći način: a) od roditelja djece predškolske dobi zavisno od socijalnog statusa i …"; čl. 16
st. 1: "U godini pred polazak u osnovnu školu, predškolski odgoj i obrazovanje obavezno je za svu djecu predškolskog
uzrasta." For the compulsory year the parents pay nothing. It holds for private institutions too (čl. 53 st. 2: "Odredbe
ovog zakona odnose se i na privatne predškolske ustanove.") and in the cantons (čl. 3). -/
def obavezniBezRoditelja : Norm Finansiranje Participacija :=
  { source := okvirni "čl. 41",
    scope := fun s => s.predskolskaUstanovaKS = true ∧ s.program = .obavezni,
    deontic := .duty fun _ p => p = 0 }

/-- A private kindergarten in Sarajevo carries out the compulsory programme; no criteria of the Government shut out
parents' participation. -/
def witness : Finansiranje :=
  { predskolskaUstanovaKS := true, javna := false, program := .obavezni, kriterijiIskljucujuRoditelje := false }

theorem unsettled :
    ¬ Settled participacijaRoditelja obavezniBezRoditelja ∧ ¬ Settled obavezniBezRoditelja participacijaRoditelja :=
  unsettled_of_order_ne (by simp [participacijaRoditelja, obavezniBezRoditelja, zpoo, okvirni]) (fun h => h)
    (fun h => h)

/-- In `witness` the cantonal law allows a participation of 100 KM for the compulsory programme; under the state law
parents do not support that programme. -/
theorem conflict : GenuineConflict participacijaRoditelja obavezniBezRoditelja := by
  refine ⟨witness, ⟨⟨by simp [participacijaRoditelja, witness],
    by simp [participacijaRoditelja, javnaUstanova, kriterijiVlade, witness]⟩,
    ⟨by simp [obavezniBezRoditelja, witness], by simp [obavezniBezRoditelja]⟩, 10000, trivial, ?_⟩, unsettled⟩
  simp

/-- In a public institution, where the Ministry finances the compulsory programme, the two norms do not collide. -/
theorem javna_bez_sukoba (s : Finansiranje) (h : s.javna = true) (hp : s.program = .obavezni) :
    ¬ GenuineConflictAt participacijaRoditelja obavezniBezRoditelja s :=
  not_genuine_of_defeated (.inl ⟨javnaUstanova, by simp [participacijaRoditelja], h, hp⟩)

end BihLaw.Findings.Bih1206CrossCheck
