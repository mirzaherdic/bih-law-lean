import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1186, cross-check (MH-1240)

Second formalization, written without reading `BihLaw.Findings.Bih1186` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1240 and the two laws in `corpus/`.

**Readings.**

* Čl. 44 st. 4 of the cantonal law is a duty ('naplaćuje'): the kindergarten a municipality founded charges the parents the
  price that follows from the municipal council's criteria. The law excepts no programme and no year.
* State čl. 41 lets programmes be supported by parents 'izuzev obaveznog predškolskog odgoja'. Read with čl. 40 st. 1 (the
  founder provides the funds for the programme), the exception means that parents are not charged for the compulsory
  programme. Čl. 16 st. 1 makes the year before school compulsory for all children.
* Čl. 42 leaves the cost of food, and shorter and specialised programmes, to the users. Food is therefore kept out of the
  price here (`cijena` is the price of the programme itself), and the two kinds of programme are an exception.
* Čl. 16 st. 2 leaves the conditions and manner of financing to the law of the competent authorities. That law must respect
  the framework law (čl. 3, čl. 51), so the clause does not make čl. 41 yield.
* The council could set the price of the compulsory year at nothing; then both laws can be obeyed (`compatible_at_zero`).
  Nothing in the cantonal law asks for that, so the conflict is in the situations where the criteria give a price.
-/

namespace BihLaw.Findings.Bih1186CrossCheck

open BihLaw

/-- Kinds of programme state čl. 41 and 42 treat differently. -/
inductive Program where
  | cjeloviti
  | kraciIliSpecijalizirani
  deriving Repr, DecidableEq

/-- A child in a kindergarten in Zapadnohercegovački kanton. -/
structure Situation where
  /-- a municipality founded the kindergarten -/
  osnivacOpcina : Bool
  /-- the parents use its services for the child -/
  roditeljKorisnik : Bool
  /-- the child is in the year before starting primary school -/
  godinaPredSkolu : Bool
  program : Program
  /-- monthly price of the programme, without food, under the municipal council's criteria (fening) -/
  cijena : Nat
  deriving Repr, DecidableEq

def zakonZZH (clanak : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o predškolskom odgoju i naobrazbi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98", article := clanak }

def okvirniZakon (clan : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article := clan }

/-- Čl. 44 st. 4: 'Dječji vrtić, koji je osnovala općina, naplaćuje svoje usluge od roditelja - korisnika usluga, sukladno
mjerilima koje utvrđuje općinsko vijeće.' The conduct is the monthly amount charged to the parents for the programme. -/
def cantonal : Norm Situation Nat where
  source := zakonZZH "čl. 44 st. 4"
  enacted := 19980624
  scope s := s.osnivacOpcina = true ∧ s.roditeljKorisnik = true
  deontic := .duty fun s naplaceno => naplaceno = s.cijena

/-- Čl. 41: 'Programi predškolskog odgoja i obrazovanja, izuzev obaveznog predškolskog odgoja, finansijski se mogu
podržavati i na sljedeći način: a) od roditelja djece predškolske dobi zavisno od socijalnog statusa'. Čl. 16 st. 1: 'U
godini pred polazak u osnovnu školu, predškolski odgoj i obrazovanje obavezno je za svu djecu predškolskog uzrasta.'
Čl. 42: 'Sredstva za realizaciju kraćih i specijaliziranih programa rada i troškove ishrane djece osiguravaju korisnici
usluga.' -/
def state : Norm Situation Nat where
  source := okvirniZakon "čl. 41 tač. a, čl. 16 st. 1"
  enacted := 20071121
  scope s := s.godinaPredSkolu = true
  exceptions :=
    [{ source := okvirniZakon "čl. 42", holds := fun s => s.program = .kraciIliSpecijalizirani }]
  deontic := .duty fun _ naplaceno => naplaceno = 0

/-- A child in the year before school, in the full programme of a municipal kindergarten; the council's criteria give 100 KM
a month for the programme. -/
def witness : Situation :=
  { osnivacOpcina := true, roditeljKorisnik := true, godinaPredSkolu := true, program := .cjeloviti, cijena := 10000 }

/-- The cantonal law has the kindergarten of `witness` charge the parents 100 KM; the state law lets it charge them nothing
for the compulsory year. -/
theorem conflict : GenuineConflict cantonal state := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by simp [cantonal, state, zakonZZH, okvirniZakon]) id id⟩
  · simp [cantonal, witness]
  · simp [cantonal]
  · simp [state, witness]
  · simp [state, witness]
  · intro c ⟨h1, h2⟩
    have h1 : c = 10000 := h1
    have h2 : c = 0 := h2
    omega

/-- Limit: where the council's criteria give no price, charging nothing meets both laws. -/
theorem compatible_at_zero (s : Situation) (h : s.cijena = 0) : ¬ Collide cantonal state s :=
  fun hc => hc.2.2 0 ⟨h.symm, rfl⟩

end BihLaw.Findings.Bih1186CrossCheck
