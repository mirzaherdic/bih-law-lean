import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1182, cross-check (MH-1240)

Second formalization, written without reading `BihLaw.Findings.Bih1182` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1240 and the two laws in `corpus/`.

**Readings.**

* Čl. 23 of the cantonal law is a permission ('mogu raditi'): a person with the listed level, the exam and the health
  finding may work as an educator. The kindergarten need not take that person.
* Čl. 54 st. 1 of the state law binds whoever lets an educator work with children, in public and private institutions
  (čl. 18 st. 1, čl. 53 st. 2), and binds the canton (čl. 3, čl. 51).
* Čl. 54 st. 3 leaves to a law of the competent authorities a transitional period for employees with inadequate education.
  It is an exception for persons such a law covers. The cantonal law of 1998 is none: it sets the level permanently,
  for new employees too.
* Medical workers (state čl. 29 st. 3) and assistants and volunteers (čl. 30) are not educators: both norms ask for the role.
-/

namespace BihLaw.Findings.Bih1182CrossCheck

open BihLaw

/-- Levels of education the two laws name. -/
inductive Sprema where
  | srednja
  | visa
  | visoka
  deriving Repr, DecidableEq

/-- In what capacity the person works in the institution. -/
inductive Uloga where
  | odgojitelj
  | medicinskaSestra
  | asistentIliVolonter
  deriving Repr, DecidableEq

/-- The programme the person carries out. -/
inductive Program where
  | redoviti
  | kraci
  deriving Repr, DecidableEq

/-- A person considered for work in a preschool institution in Zapadnohercegovački kanton. -/
structure Situation where
  /-- the institution is a kindergarten ('dječji vrtić') -/
  djecjiVrtic : Bool
  uloga : Uloga
  program : Program
  /-- the work is done with children in the educational process -/
  radSDjecom : Bool
  /-- age of the children in years -/
  dobDjece : Nat
  sprema : Sprema
  /-- the education is in preschool education, the kind also the minister asks for (cantonal čl. 23 st. 3) -/
  predskolskiSmjer : Bool
  strucniIspit : Bool
  zdravstvenaSposobnost : Bool
  /-- convicted, or barred from the work, as cantonal čl. 24 says -/
  zapreka : Bool
  /-- full years of service -/
  staz : Nat
  /-- an employee covered by a transitional law under state čl. 54 st. 3 -/
  prijelazniZakon : Bool
  deriving Repr, DecidableEq

/-- Whether the person works as educator. -/
inductive Postupanje where
  | radi
  | neRadi
  deriving Repr, DecidableEq

def zakonZZH (clanak : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o predškolskom odgoju i naobrazbi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98", article := clanak }

def okvirniZakon (clan : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article := clan }

/-- The level čl. 23 st. 2 names: 'odgojitelji djece od prve godine do polaska u osnovnu školu s višom stručnom spremom';
'učitelji i odgojitelji za kraće programe s višom ili visokom stručnom spremom'. -/
def spremaPoCl23 : Program → Nat → Sprema → Prop
  | .redoviti, dob, sp => 1 ≤ dob ∧ sp = .visa
  | .kraci, _, sp => sp = .visa ∨ sp = .visoka

/-- Čl. 23 st. 1: 'U dječjem vrtiću na poslovima njege, odgoja i naobrazbe … mogu raditi stručni djelatnici koji imaju
stručnu spremu propisanu ovim Zakonom i propisom donesenim na temelju ovoga Zakona, položen stručni ispit te koji imaju
utvrđenu zdravstvenu sposobnost'. Čl. 24 takes out convicted persons. -/
def cantonal : Norm Situation Postupanje where
  source := zakonZZH "čl. 23 st. 1 i 2"
  enacted := 19980624
  scope s := s.djecjiVrtic = true ∧ s.uloga = .odgojitelj ∧ s.radSDjecom = true ∧
    spremaPoCl23 s.program s.dobDjece s.sprema ∧ s.predskolskiSmjer = true ∧
    s.strucniIspit = true ∧ s.zdravstvenaSposobnost = true
  exceptions := [{ source := zakonZZH "čl. 24", holds := fun s => s.zapreka = true }]
  deontic := .permission fun _ c => c = .radi

/-- Čl. 54 st. 1: 'odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu spremu u oblasti
predškolskog odgoja' (also čl. 29 st. 2: programmes are carried out by educators 's visokom stručnom spremom').
St. 2: those with 'više od 20 godina staža sa višom i srednjom školskom spremom' may stay. St. 3: the transitional period
for employees 'regulira se zakonom'. -/
def state : Norm Situation Postupanje where
  source := okvirniZakon "čl. 54 st. 1"
  enacted := 20071121
  scope s := s.uloga = .odgojitelj ∧ s.radSDjecom = true
  exceptions :=
    [{ source := okvirniZakon "čl. 54 st. 2",
       holds := fun s => 20 < s.staz ∧ (s.sprema = .visa ∨ s.sprema = .srednja) },
     { source := okvirniZakon "čl. 54 st. 3", holds := fun s => s.prijelazniZakon = true }]
  deontic := .duty fun s c => c = .radi → s.sprema = .visoka ∧ s.predskolskiSmjer = true

/-- A newly employed educator with viša education in preschool education, for the given programme, with three years of
service, the exam and the health finding, working with four-year-olds. -/
def witness (p : Program) : Situation :=
  { djecjiVrtic := true, uloga := .odgojitelj, program := p, radSDjecom := true, dobDjece := 4, sprema := .visa,
    predskolskiSmjer := true, strucniIspit := true, zdravstvenaSposobnost := true, zapreka := false, staz := 3,
    prijelazniZakon := false }

theorem unsettled : ¬ Settled cantonal state ∧ ¬ Settled state cantonal :=
  unsettled_of_order_ne (by simp [cantonal, state, zakonZZH, okvirniZakon]) id id

theorem collide (p : Program) : Collide cantonal state (witness p) := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .radi, rfl, ?_⟩
  · cases p <;> simp [cantonal, witness, spremaPoCl23]
  · simp [cantonal, witness]
  · simp [state, witness]
  · simp [state, witness]
  · simp [state, witness]

/-- The educator of `witness` has all čl. 23 of the cantonal law asks for and may work in the kindergarten. The state law
lets nobody without visoka education work as educator, and neither the 20 years of service nor a transitional law covers this
person. -/
theorem conflict : GenuineConflict cantonal state :=
  ⟨witness .redoviti, collide .redoviti, unsettled⟩

/-- The same for an educator of a shorter programme. -/
theorem conflict_kraci : GenuineConflictAt cantonal state (witness .kraci) :=
  ⟨collide .kraci, unsettled⟩

/-- Control: with more than 20 years of service the state law lets the same person stay. -/
theorem no_conflict_over_20 (s : Situation) (h : 20 < s.staz) (hv : s.sprema = .visa) :
    ¬ GenuineConflictAt cantonal state s :=
  not_genuine_of_defeated (.inr ⟨_, List.mem_cons_self .., h, .inl hv⟩)

end BihLaw.Findings.Bih1182CrossCheck
