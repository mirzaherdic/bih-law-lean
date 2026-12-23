import BihLaw.Definitions

/-!
# BIH-1132: 'mentor' in the Zapadnohercegovački kanton Zakon o srednjem strukovnom obrazovanju i obuci (čl. 3 st. 1 tač. m against čl. 27 st. 1)

`definition_defect`, failure `unsatisfiable`. Formalized in MH-928. Text: Narodne novine Županije Zapadnohercegovačke 2/25,
applied from the school year 2025/2026 (čl. 58); no amendment known.

The act says twice who a mentor is:

* čl. 3 st. 1 tač. m ('Pojmovi koji se koriste u ovom Zakonu imaju sljedeće značenje'): 'Mentor je osoba zaposlena kod
  poslovnog subjekta ili osoba koja samostalno obavlja djelatnost, odgovorna za organizaciju, vođenje i praćenje provođenja
  praktične nastave kod poslovnog subjekta u skladu s planom realizacije.'
* čl. 27 st. 1 (headed 'Mentor kod poslovnog subjekta'): 'Mentor je osoba koja je zaposlena kod poslovnog subjekta i koja je
  zadužena za provedbu praktične nastave s učenicima u skladu s nastavnim planom i strukovnim kurikulom.'

A craftsman who himself leads and carries out the training of pupils in his workshop is a mentor by the first and, not being
employed there, not by the second. No meaning of the term satisfies both (`defect`). It matters: the appointment of a mentor
'u skladu s Člankom 27.' is a condition of practical training at a business entity (čl. 30 st. 1 tač. b).

**The reading** (`Reading`): the theorem rests on čl. 27 st. 1 as a full definition. Read as a description of the usual
mentor and of his task, without excluding others, čl. 3 alone fixes the meaning (`description_satisfiable`,
`description_determined`). In BIH-0419 and BIH-0420 that reading was taken because other provisions of those acts gave rules
to persons the second definition would exclude. Here no provision beside čl. 3 speaks of a self-employed mentor, and čl. 27
st. 1 read in full empties no other provision: an entity without an employee to appoint is one that 'ne može osigurati
mentora' (čl. 27 st. 4). The act does not say which of the two holds, as in BIH-0586 and BIH-0621.
-/

namespace BihLaw.Findings.Bih1132

open BihLaw BihLaw.Definitions

def vet (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 2/25", article }

/-- The one term the set defines. -/
inductive Term where
  | mentor
  deriving DecidableEq, Repr

/-- A person, with the facts the definitions ask about, all of one business entity where practical training is held. -/
structure Osoba where
  /-- 'zaposlena kod poslovnog subjekta' -/
  zaposlena : Bool
  /-- 'osoba koja samostalno obavlja djelatnost' -/
  samostalnoObavljaDjelatnost : Bool
  /-- čl. 3: 'odgovorna za organizaciju, vođenje i praćenje provođenja praktične nastave kod poslovnog subjekta u skladu s
  planom realizacije' -/
  odgovornaZaNastavu : Bool
  /-- čl. 27: 'zadužena za provedbu praktične nastave s učenicima u skladu s nastavnim planom i strukovnim kurikulom' -/
  zaduzenaZaProvedbu : Bool
  deriving DecidableEq, Repr

/-- How čl. 27 st. 1 is read. -/
inductive Reading where
  /-- a full definition of the term, as its 'Mentor je osoba koja' says (the finding's reading) -/
  | full
  /-- a description of the usual mentor, with no force of its own on who is one -/
  | description
  deriving DecidableEq, Repr

/-- čl. 3 st. 1 tač. m (quoted above). -/
def def3 : Definition Term Osoba :=
  { term := .mentor, source := vet "čl. 3 st. 1 tač. m",
    scope := "Pojmovi koji se koriste u ovom Zakonu imaju sljedeće značenje:",
    quote := "Mentor je osoba zaposlena kod poslovnog subjekta ili osoba koja samostalno obavlja djelatnost, odgovorna za organizaciju, vođenje i praćenje provođenja praktične nastave kod poslovnog subjekta u skladu s planom realizacije.",
    meaning := fun _ x => (x.zaposlena || x.samostalnoObavljaDjelatnost) && x.odgovornaZaNastavu }

/-- čl. 27 st. 1 (quoted above), on reading `r`. -/
def def27 (r : Reading) : Definition Term Osoba :=
  { term := .mentor, source := vet "čl. 27 st. 1", scope := "",
    quote := "Mentor je osoba koja je zaposlena kod poslovnog subjekta i koja je zadužena za provedbu praktične nastave s učenicima u skladu s nastavnim planom i strukovnim kurikulom.",
    meaning := fun m x => match r with
      | .full => x.zaposlena && x.zaduzenaZaProvedbu
      | .description => m .mentor x }

def mentor (r : Reading) : DefinitionSet Term Osoba :=
  { defs := [def3, def27 r],
    defined := by intro t; cases t; exact ⟨def3, by simp, rfl⟩,
    readings := [
      { words := "Mentor je osoba koja je zaposlena kod poslovnog subjekta",
        source := vet "čl. 27 st. 1",
        taken := match r with
          | .full => "a full definition of the term for the whole act"
          | .description => "a description of the usual mentor and his task; čl. 3 says who is one",
        why := "čl. 27 st. 1 has the same form as čl. 3 st. 1 tač. m ('Mentor je osoba') and names no narrower scope; neither provision refers to the other. That čl. 3 is the act's glossary may support reading čl. 27 as a description; the act does not say so." },
      { words := "osoba zaposlena kod poslovnog subjekta ili osoba koja samostalno obavlja djelatnost",
        source := vet "čl. 3 st. 1 tač. m",
        taken := "two alternatives: a self-employed person is not employed at the business entity by being its owner",
        why := "'ili' sets the two apart, and the second would be idle if the first covered it. The FBiH Zakon o obrtu i srodnim djelatnostima čl. 7 st. 1 has a craft as main occupation carried on by a person who 'nema zasnovan radni odnos', and the FBiH Zakon o radu čl. 6 calls a worker one 'zaposleno na osnovu ugovora o radu'." },
      { words := "odgovorna za organizaciju, vođenje i praćenje provođenja praktične nastave; zadužena za provedbu praktične nastave s učenicima",
        source := vet "čl. 3 st. 1 tač. m; čl. 27 st. 1",
        taken := "two facts, kept apart; the witness meets both",
        why := "the words differ, and the result does not depend on whether they mean the same" },
      { words := "poslovni subjekt; praktična nastava; plan realizacije",
        source := vet "čl. 3 st. 1 tač. j, l, o",
        taken := "facts of the person's place, not terms of the set",
        why := "their definitions lead back to the mentor (tač. j 'pod nadzorom mentora'; tač. l 'ispunjava propisane uvjete', with čl. 30 st. 1 tač. b). The witness's workshop also employs a trained mentor who is one by both definitions, so it is a business entity with practical training under a mentor whatever the craftsman himself is, and the circle plays no part." },
      { words := "Osoba može obavljati poslove mentora nakon stručnog usavršavanja, odnosno završene obuke",
        source := vet "čl. 27 st. 2",
        taken := "a condition for doing the work, not part of who a mentor is",
        why := "it speaks of 'poslove mentora', the same for every mentor; the witness has completed the training" }] }

/-- The witness: a car mechanic in Široki Brijeg with his own registered craft and no employment relation. He employs one
worker, a trained mentor of other pupils, and himself, also trained, is responsible for and carries out the practical training
of two pupils in the workshop. -/
def obrtnik : Osoba :=
  { zaposlena := false, samostalnoObavljaDjelatnost := true, odgovornaZaNastavu := true, zaduzenaZaProvedbu := true }

/-- **The defect.** On the reading `full`: the craftsman is a mentor by čl. 3 st. 1 tač. m and not by čl. 27 st. 1, so no
meaning of 'mentor' satisfies both. -/
theorem defect : DefinitionUnsatisfiable (mentor .full) := by
  apply unsatisfiable_of
  intro m hm
  have h₃ := congrFun (hm def3 (by simp [mentor])) obrtnik
  have h₂₇ := congrFun (hm (def27 .full) (by simp [mentor])) obrtnik
  simp only [def3, def27, obrtnik] at h₃ h₂₇
  rw [h₃] at h₂₇
  exact absurd h₂₇ (by decide)

/-- The meaning čl. 3 st. 1 tač. m gives. -/
def meaning3 : Term → Osoba → Bool
  | .mentor => def3.meaning (fun _ _ => false)

/-- The other reading: with čl. 27 st. 1 a description, the meaning of čl. 3 satisfies the definitions. -/
theorem description_satisfiable : ¬ DefinitionUnsatisfiable (mentor .description) :=
  not_unsatisfiable_of_satisfied (m := meaning3) (by
    intro d hd
    simp only [mentor, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> funext x <;> simp [def3, def27, meaning3])

/-- … and fixes it. -/
theorem description_determined : (mentor .description).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂
  have o₁ := h₁ def3 (by simp [mentor])
  have o₂ := h₂ def3 (by simp [mentor])
  intro t
  cases t
  rw [o₁, o₂]
  rfl

end BihLaw.Findings.Bih1132
