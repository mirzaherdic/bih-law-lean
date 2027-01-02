import BihLaw.Definitions

/-!
# BIH-4165 (rejected): 'javna priredba' in the law on public events of Zeničko-dobojski kanton (čl. 2 tač. a against čl. 4 st. 1)

`definition_defect`, failure `unsatisfiable` as recorded (MH-2845), rejected in MH-3666. Text: Zakon o javnim priredbama, Službene novine Zeničko-dobojskog kantona 18/23.

The law defines the term twice for the whole act:

* čl. 2 tač. a: '„javna priredba“ je priredba organizovana u skladu s ovim zakonom'
* čl. 4 st. 1: 'Javna priredba je okupljanje lica radi ostvarivanja prihoda u okviru registrovane djelatnosti koje, s obzirom na očekivani broj učesnika ili karakter održavanja, zahtijeva preduzimanje dodatnih mjera osiguranja.'

**The candidate's reading** (`Role.condition`): 'u skladu s ovim zakonom' is a condition of the term, so an event that breaks a duty of the law is no 'javna priredba'.
Then a concert for profit held without a report is one by čl. 4 st. 1 and none by čl. 2: no meaning satisfies both (`condition_unsatisfiable`).

**Why the candidate is rejected** (`Role.governed`): the law itself does not use the words as a condition.
* It calls an event held against its rules a 'javna priredba' wherever it deals with one: an event not reported in time is banned (čl. 8 st. 1 tač. a), one not reported or banned is prevented or broken up (čl. 14 st. 1 tač. e), and whoever 'održi javnu priredbu bez prijave', 'suprotno prijavi' or 'suprotno rješenju policijske stanice o zabrani održavanja' is fined (čl. 17 st. 1 tač. a, b, c).
  On the candidate's reading these rules would reach nobody (`breach_empty`).
* Where it means only events that keep to it, it says so beside the term: čl. 13 st. 2, 'ometanje ili onemogućavanje održavanja javne priredbe koja se održava u skladu sa odredbama ovog zakona'.
  With the condition already in the term, those words would add nothing (`clause_idle`).
* A further sign, not modelled: čl. 10 st. 1 defines the 'organizator' with the same words ('koje u skladu s ovim zakonom organizuje priredbu'), and čl. 17 fines the organiser who breaks the law.
So čl. 2 says which events the term stands for, those this law governs, and čl. 4 st. 1 says which they are. The definitions then have a meaning
(`governed_satisfiable`, the rejection) and fix it (`governed_determined`). This is an inference from the law's own use of the term: no clause says it.
The same answer as for the same words in three other cantons (BIH-3346, 3347, 3348; MH-2852).
-/

namespace BihLaw.Findings.Bih4165

open BihLaw BihLaw.Definitions

def zjp (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o javnim priredbama",
    gazette := "Službene novine Zeničko-dobojskog kantona 18/23", article }

/-- The one term the set defines. -/
inductive Term where
  | javnaPriredba
  deriving DecidableEq, Repr

/-- An event, with the facts the definitions ask about. -/
structure Priredba where
  /-- a gathering held for income within a registered activity (čl. 4 st. 1) -/
  radiPrihoda : Bool
  /-- the expected number of participants or its character calls for additional security measures (čl. 4 st. 1) -/
  traziOsiguranje : Bool
  /-- a report was filed (čl. 6 st. 1) -/
  prijavljena : Bool
  /-- banned by the police (čl. 8 st. 1) -/
  zabranjena : Bool
  /-- the organiser kept the other duties of the law -/
  ostaleDuznosti : Bool
  deriving DecidableEq, Repr

/-- Organised with every duty of the law kept. -/
def drziSeZakona (x : Priredba) : Bool := x.prijavljena && !x.zabranjena && x.ostaleDuznosti

/-- How 'u skladu s ovim zakonom' in čl. 2 tač. a is read. -/
inductive Role where
  /-- a condition: the organiser kept the duties of the law (the candidate's reading) -/
  | condition
  /-- the events this law governs, which čl. 4 st. 1 describes -/
  | governed
  deriving DecidableEq, Repr

/-- čl. 2 tač. a (quoted above), on reading `r`. -/
def def2 (r : Role) : Definition Term Priredba :=
  { term := .javnaPriredba, source := zjp "čl. 2 tač. a", scope := "upotrijebljeni u ovom zakonu",
    quote := "„javna priredba“ je priredba organizovana u skladu s ovim zakonom",
    meaning := fun m x => match r with
      | .condition => drziSeZakona x
      | .governed => m .javnaPriredba x }

/-- čl. 4 st. 1 (quoted above). -/
def def4 : Definition Term Priredba :=
  { term := .javnaPriredba, source := zjp "čl. 4 st. 1", scope := "",
    quote := "Javna priredba je okupljanje lica radi ostvarivanja prihoda u okviru registrovane djelatnosti koje, s obzirom na očekivani broj učesnika ili karakter održavanja, zahtijeva preduzimanje dodatnih mjera osiguranja.",
    meaning := fun _ x => x.radiPrihoda && x.traziOsiguranje }

def priredba (r : Role) : DefinitionSet Term Priredba :=
  { defs := [def2 r, def4],
    defined := by intro t; cases t; exact ⟨def4, by simp, rfl⟩,
    readings := [
      { words := "u skladu s ovim zakonom",
        source := zjp "čl. 2 tač. a",
        taken := match r with
          | .condition => "a condition: the organiser kept the duties of the law"
          | .governed => "the events this law governs, which čl. 4 st. 1 describes",
        why := "the law bans, breaks up and fines events that break its rules and calls each of them 'javna priredba', and čl. 13 st. 2 adds the compliance where it is meant; on the other reading the definitions have no meaning" },
      { words := "priredba",
        source := zjp "čl. 2 tač. a",
        taken := "no condition of its own beside 'okupljanje'",
        why := "the law does not define the word; the witness, a concert, is a 'priredba' on any reading" }] }

/-- The candidate's witness: a concert for profit that needs security measures, held without a report. -/
def koncert : Priredba :=
  { radiPrihoda := true, traziOsiguranje := true, prijavljena := false, zabranjena := false, ostaleDuznosti := true }

/-- On the candidate's reading the definitions have no meaning. -/
theorem condition_unsatisfiable : DefinitionUnsatisfiable (priredba .condition) := by
  apply unsatisfiable_of
  intro m hm
  have h₁ := congrFun (hm (def2 .condition) (by simp [priredba])) koncert
  have h₂ := congrFun (hm def4 (by simp [priredba])) koncert
  simp only [def2, def4, drziSeZakona, koncert] at h₁ h₂
  rw [h₁] at h₂
  exact absurd h₂ (by decide)

/-- If čl. 2 set a condition, no 'javna priredba' could be held without a report or against a ban: the rules on such events would reach nobody. -/
theorem breach_empty (m : Term → Priredba → Bool) (x : Priredba) (h : (def2 .condition).meaning m x = true) :
    x.prijavljena = true ∧ x.zabranjena = false := by
  cases x with
  | mk a b c d e => cases c <;> cases d <;> cases e <;> simp_all [def2, drziSeZakona]

/-- … and the words of čl. 13 st. 2 on an event held under the law would add nothing to the term. -/
theorem clause_idle (m : Term → Priredba → Bool) (x : Priredba) :
    ((def2 .condition).meaning m x && drziSeZakona x) = (def2 .condition).meaning m x := by
  simp [def2]

/-- The meaning čl. 4 st. 1 gives. -/
def meaning4 : Term → Priredba → Bool
  | .javnaPriredba => fun x => x.radiPrihoda && x.traziOsiguranje

/-- **The rejection.** With čl. 2 read as the law uses the term, the meaning of čl. 4 st. 1 satisfies both definitions. -/
theorem governed_satisfiable : ¬ DefinitionUnsatisfiable (priredba .governed) :=
  not_unsatisfiable_of_satisfied (m := meaning4) (by
    intro d hd
    simp only [priredba, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

/-- … and fixes it: any two meanings that satisfy the definitions on that reading agree. -/
theorem governed_determined : (priredba .governed).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  rw [h₁ def4 (by simp [priredba]), h₂ def4 (by simp [priredba])]
  rfl

/-- The concert held against the rules is a 'javna priredba' in that meaning: the fines reach its organiser. -/
theorem koncert_priredba : meaning4 .javnaPriredba koncert = true := rfl

end BihLaw.Findings.Bih4165
