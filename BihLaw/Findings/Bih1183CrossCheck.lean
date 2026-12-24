import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1183, cross-check (MH-1240)

Second formalization, written without reading `BihLaw.Findings.Bih1183` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1240 and the two laws in `corpus/`.

**Readings.**

* Čl. 25 st. 5 of the cantonal law is a permission ('može se izabrati'); st. 6 limits the contract it allows. The person
  chosen fails 'uvjeti iz članka 23.', which include the level of education; čl. 24 (convictions) still bars.
* Čl. 54 st. 1 of the state law has no case for a tender without a qualified applicant. St. 2 keeps educators with more than
  20 years of service; st. 3 leaves a transitional period for employees to a law. Čl. 25 of the 1998 law is
  no such law: it is permanent and concerns persons not yet employed.
* State čl. 30 lets persons with lower education take part only as assistants and volunteers; the person of čl. 25 is
  employed as the educator.
-/

namespace BihLaw.Findings.Bih1183CrossCheck

open BihLaw

/-- Levels of education the two laws name. -/
inductive Sprema where
  | srednja
  | visa
  | visoka
  deriving Repr, DecidableEq

/-- The post or capacity in which the person is to work. -/
inductive Uloga where
  | odgojitelj
  | strucniSuradnik
  | asistentIliVolonter
  deriving Repr, DecidableEq

/-- A person considered for a post in a kindergarten of Zapadnohercegovački kanton. -/
structure Situation where
  uloga : Uloga
  /-- the post is work with children in the educational process -/
  radSDjecom : Bool
  /-- a public tender was announced for the post -/
  natjecajRaspisan : Bool
  /-- a person who meets the conditions of čl. 23 applied -/
  prijavljenKvalificiran : Bool
  /-- this person meets the conditions of čl. 23 -/
  ispunjavaCl23 : Bool
  sprema : Sprema
  /-- the education is in preschool education -/
  predskolskiSmjer : Bool
  /-- convicted, or barred from the work, as cantonal čl. 24 says -/
  zapreka : Bool
  /-- full years of service -/
  staz : Nat
  /-- an employee covered by a transitional law under state čl. 54 st. 3 -/
  prijelazniZakon : Bool
  /-- days from the start of employment to the end of that preschool year -/
  danaDoKrajaGodine : Nat
  deriving Repr, DecidableEq

/-- What the kindergarten does about the person. -/
inductive Postupanje where
  | neZaposliti
  | neodredeno
  /-- a contract of at most `dana` days; `doPopune`: it ends when a qualified person fills the post -/
  | odredeno (dana : Nat) (doPopune : Bool)
  deriving Repr, DecidableEq

def zakonZZH (clanak : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o predškolskom odgoju i naobrazbi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98", article := clanak }

def okvirniZakon (clan : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article := clan }

/-- Čl. 25 st. 5: 'Ako se na raspisani natječaj ne javi osoba koja ispunjava uvjete iz članka 23. ovoga Zakona, može se
izabrati osoba koja ne ispunjava te uvjete.' St. 6: 'ugovor o radu na određeno vrijeme, do popune radnog mjesta osobom
koja ispunjava propisane uvjete, a najdulje do kraja predškolske godine u kojoj je zasnovan radni odnos.' St. 1: the
tender is for educators and professional associates. -/
def cantonal : Norm Situation Postupanje where
  source := zakonZZH "čl. 25 st. 5 i 6"
  enacted := 19980624
  scope s := (s.uloga = .odgojitelj ∨ s.uloga = .strucniSuradnik) ∧ s.natjecajRaspisan = true ∧
    s.prijavljenKvalificiran = false ∧ s.ispunjavaCl23 = false
  exceptions := [{ source := zakonZZH "čl. 24", holds := fun s => s.zapreka = true }]
  deontic := .permission fun s c => ∃ d, c = .odredeno d true ∧ d ≤ s.danaDoKrajaGodine

/-- Čl. 54 st. 1: 'odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu spremu u oblasti
predškolskog odgoja'. So a person without it is not employed as educator, for any time. St. 2 (over 20 years of service)
and st. 3 (a transitional law for employees) are the exceptions. -/
def state : Norm Situation Postupanje where
  source := okvirniZakon "čl. 54 st. 1"
  enacted := 20071121
  scope s := s.uloga = .odgojitelj ∧ s.radSDjecom = true
  exceptions :=
    [{ source := okvirniZakon "čl. 54 st. 2",
       holds := fun s => 20 < s.staz ∧ (s.sprema = .visa ∨ s.sprema = .srednja) },
     { source := okvirniZakon "čl. 54 st. 3", holds := fun s => s.prijelazniZakon = true }]
  deontic := .duty fun s c => c ≠ .neZaposliti → s.sprema = .visoka ∧ s.predskolskiSmjer = true

/-- Nobody qualified answered the tender for an educator; the person has secondary education and no service, and 200 days of
the preschool year remain. -/
def witness : Situation :=
  { uloga := .odgojitelj, radSDjecom := true, natjecajRaspisan := true, prijavljenKvalificiran := false,
    ispunjavaCl23 := false, sprema := .srednja, predskolskiSmjer := false, zapreka := false, staz := 0,
    prijelazniZakon := false, danaDoKrajaGodine := 200 }

/-- The cantonal law lets the kindergarten employ the person of `witness` as educator until the end of the preschool
year. The state law asks visoka education of every educator who works with children, and none of its exceptions covers a new
employee without service. -/
theorem conflict : GenuineConflict cantonal state := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .odredeno 200 true, ⟨200, rfl, Nat.le_refl _⟩, ?_⟩,
    unsettled_of_order_ne (by simp [cantonal, state, zakonZZH, okvirniZakon]) id id⟩
  · simp [cantonal, witness]
  · simp [cantonal, witness]
  · simp [state, witness]
  · simp [state, witness]
  · simp [state, witness]

/-- Control: a person who fails čl. 23 only for want of the exam, with visoka education in preschool education, may be
employed under both laws. -/
theorem no_conflict_visoka (s : Situation) (h : s.sprema = .visoka) (hs : s.predskolskiSmjer = true) :
    ¬ GenuineConflictAt cantonal state s := by
  intro ⟨⟨_, _, _, _, hn⟩, _⟩
  exact hn fun _ => ⟨h, hs⟩

end BihLaw.Findings.Bih1183CrossCheck
