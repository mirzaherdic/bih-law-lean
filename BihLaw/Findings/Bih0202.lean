import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0202 (rejected): who starts a disability assessment, the insured person or his legal representative (RS Zakon o PIO čl. 119 st. 1 and 2) vs also the employer (Uredba o medicinskom vještačenju 71/23 čl. 7 st. 2 and 3)

Zakon o penzijskom i invalidskom osiguranju (RS; Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka
Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS);
not an official consolidated text, the corpus's consolidation): čl. 54, 116, 119, 122 and 124 are the 134/11 text,
unchanged. Уредба о медицинском вјештачењу у пензијском и инвалидском осигурању (Službeni glasnik Republike Srpske
71/23, as published, no amendment). Zakon o radu (RS; Službeni glasnik Republike Srpske 1/16 …, the corpus's
consolidation): čl. 15, 117, 176. Formalized in MH-464.

The norms. Zakon čl. 119 st. 1: 'Postupak za ostvarivanje prava na osnovu invalidnosti pokreće se na zahtjev
osiguranika.' St. 2: 'Ukoliko osiguranik nije u mogućnosti da pokrene zahtjev za ostvarivanje prava na osnovu
invalidnosti, zahtjev u njegovo ime pokreće zakonski zastupnik.' Uredba čl. 7 st. 2: 'Подносилац захтјева је и
послодавац који може да поднесе захтјев за оцјењивање радне способности за запосленог радника.' St. 3: 'Послодавац може
да поднесе захтјев за вјештачење у смислу става 2. овог члана само ако је извјештајем овлашћене здравствене установе
медицине рада, након непосредног прегледа радника, утврђено да постоје патолошка стања или оштећења здравља која
представљају контраиндикацију за рад.'

Read as the candidate read them, the employer's request starts the procedure for the rights based on invalidity, which
the law opens only to the insured and, where he cannot file, his legal representative: the Uredba allows what the law
forbids, and a bylaw against its law is genuine (`literal_genuine`).

Why the candidate is rejected. The employer's request starts another procedure, one the law itself provides for and
leaves to the Government:

* Zakon čl. 124 st. 2: 'Vlada uređuje postupak ocjenjivanja radne sposobnosti, utvrđivanje invalidnosti osiguranika i
  nesposobnosti člana porodice, …': the assessment of work capacity is a procedure of its own, listed apart from the
  procedure for rights that čl. 116–121 govern.
* Zakon o radu RS čl. 15 st. 1 tač. 5: the worker is obliged to 'pristupi zdravstvenim pregledima i ocjeni radne
  sposobnosti na zahtjev poslodavca'. A law of the same legal order provides for an assessment of work capacity on
  the employer's request.
* The Uredba keeps the two apart: the employer files a 'захтјев за оцјењивање радне способности' (čl. 7 st. 2), not a
  'захтјев за остваривање права'; čl. 8 st. 1 tač. 4 lists 'захтјев за остваривање права по основу инвалидности' and
  'захтјеве поднесене у складу са чланом 7. став 2.' as two kinds; čl. 8 st. 2 and 3 have different persons supply the
  forms; and what follows an employer's request is a notice, not a decision on rights: the deciding organ
  'обавјештава послодавца и радника о резултатима оцјењивања радне способности радника и ако инвалидност постоји, о
  датуму настанка и узроку инвалидности, као и о правима по основу инвалидности у складу са Законом' (čl. 7 st. 4).
* The rights that follow reduced capacity without a decision of the Fund are rights the employer provides (Zakon čl. 54
  st. 2; čl. 122 leaves them out of the Fund's decisions), on a finding of the competent organ (Zakon o radu čl. 117
  st. 1); the invalidity pension still needs the insured's own request under čl. 119.

Read so (`Reading.assessment`), the employer's request is a request for an assessment, and čl. 119 governs requests
that start the procedure for rights: they never govern the same request (`compatible`, `no_genuine`). Whether the
Fund's expert organs may assess capacity outside a procedure for rights (Zakon čl. 124 st. 1 gives them invalidity
'kao uslova za ostvarivanje prava'), and whether a loss of capacity so found may end the employment (Zakon o radu
čl. 176 tač. 1), are other questions, of competence and of the Zakon o radu, not this pair.

Modelling choices.
* Situation: a request concerning a worker's invalidity filed with the Fund: who filed it (the insured, his legal
  representative, the employer), whether the insured can file himself, whether an occupational medicine report finds a
  contraindication for work (Uredba čl. 7 st. 3), and which procedure the request starts.
* Conduct: whether the Fund's deciding organ takes the request up (sends it to the expert organ, Uredba čl. 7 st. 1).
-/

namespace BihLaw.Findings.Bih0202

/-- Who filed the request. -/
inductive Filer where
  | insured
  | legalRepresentative
  | employer
  deriving Repr, DecidableEq

/-- The procedure a request starts. -/
inductive Procedure where
  /-- 'Postupak za ostvarivanje prava na osnovu invalidnosti' (Zakon čl. 119). -/
  | rights
  /-- 'Postupak ocjenjivanja radne sposobnosti' (Zakon čl. 124 st. 2; Zakon o radu čl. 15 st. 1 tač. 5). -/
  | assessment
  deriving Repr, DecidableEq

/-- A request concerning a worker's invalidity filed with the Fund. -/
structure Request where
  filer : Filer
  /-- The insured is not able to file the request himself (Zakon čl. 119 st. 2). -/
  insuredUnable : Bool
  /-- The worker is employed by the employer that files (Uredba čl. 7 st. 2: 'за запосленог радника'). -/
  employedByFiler : Bool
  /-- A report of an authorised occupational medicine institution, after examining the worker, finds pathological
  states or damage to health that are a contraindication for work (Uredba čl. 7 st. 3). -/
  contraindication : Bool
  /-- The procedure the request starts. -/
  procedure : Procedure
  deriving Repr

def zakon (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

def uredba (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Уредба о медицинском вјештачењу у пензијском и инвалидском осигурању",
    gazette := "Službeni glasnik Republike Srpske 71/23", article }

/-- Which procedure the employer's request of Uredba čl. 7 st. 2 starts: the procedure for rights (the candidate's
reading), or the assessment of work capacity (the reading of Zakon čl. 124 st. 2, Zakon o radu čl. 15 st. 1 tač. 5 and
the Uredba's own čl. 7 st. 4 and čl. 8). -/
inductive Reading where
  | rightsProcedure
  | assessment
  deriving Repr, DecidableEq

def Reading.procedure : Reading → Procedure
  | .rightsProcedure => .rights
  | .assessment => .assessment

/-- Zakon čl. 119 st. 1: "Postupak za ostvarivanje prava na osnovu invalidnosti pokreće se na zahtjev osiguranika."
St. 2: "Ukoliko osiguranik nije u mogućnosti da pokrene zahtjev za ostvarivanje prava na osnovu invalidnosti, zahtjev u
njegovo ime pokreće zakonski zastupnik." Read, as the candidate does, as naming the only persons whose request starts
it (čl. 116 makes the general administrative procedure apply 'ako ovim zakonom nije drugačije uređeno').

Conditions encoded: a request that starts the procedure for rights based on invalidity. Compliant: the request is taken
up only if the insured filed it, or his legal representative where he cannot file himself. -/
def lawFilers : Norm Request Bool :=
  { source := zakon "čl. 119 st. 1, 2"
    enacted := 20120101  -- published 31 December 2011 (134/11), in force the next day (čl. 185)
    scope := fun r => r.procedure = .rights
    deontic := .duty fun r takenUp =>
      takenUp = true → (r.filer = .insured ∨ (r.filer = .legalRepresentative ∧ r.insuredUnable = true)) }

/-- Uredba čl. 7 st. 2: "Подносилац захтјева је и послодавац који може да поднесе захтјев за оцјењивање радне
способности за запосленог радника." St. 3: "Послодавац може да поднесе захтјев за вјештачење у смислу става 2. овог
члана само ако је извјештајем овлашћене здравствене установе медицине рада, након непосредног прегледа радника,
утврђено да постоје патолошка стања или оштећења здравља која представљају контраиндикацију за рад."

Conditions encoded: the employer files, for its employed worker, with an occupational medicine report finding a
contraindication; the request starts the procedure the reading gives. Allowed: the request is taken up (st. 1: the
deciding organ sends it to the expert organ). -/
def employerRequest (r : Reading) : Norm Request Bool :=
  { source := uredba "čl. 7 st. 2, 3"
    enacted := 0  -- 'осмог дана од дана објављивања' (čl. 46); the day 71/23 appeared is not in corpus/
    scope := fun q => q.filer = .employer ∧ q.employedByFiler = true ∧ q.contraindication = true ∧
      q.procedure = r.procedure
    deontic := .permission fun _ takenUp => takenUp = true }

/-- The candidate's witness: at a periodic examination an occupational medicine institution finds a contraindication
for a worker aged 45, who is able to file and files nothing; his employer files under Uredba čl. 7 st. 2. On the
candidate's reading the request starts the procedure for rights. -/
def witness : Request :=
  { filer := .employer, insuredUnable := false, employedByFiler := true, contraindication := true,
    procedure := .rights }

/-- On the candidate's reading, the Uredba allows the Fund to take up a request the law does not let start the
procedure for rights, and no priority rule settles a bylaw against its law. -/
theorem literal_genuine : GenuineConflictAt (employerRequest .rightsProcedure) lawFilers witness :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      ⟨true, rfl, fun h => by
        rcases h rfl with h | ⟨h, _⟩ <;> exact Filer.noConfusion h⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the act's reading, the employer's request starts an assessment of work capacity, and čl. 119 governs requests
that start the procedure for rights: the two never govern the same request. -/
theorem compatible (q : Request) : ¬ Collide (employerRequest .assessment) lawFilers q := by
  intro ⟨⟨⟨_, _, _, hp⟩, _⟩, ⟨hr, _⟩, _⟩
  have hp' : q.procedure = .assessment := hp
  have hr' : q.procedure = .rights := hr
  rw [hp'] at hr'; exact Procedure.noConfusion hr'

/-- So, on the act's reading, there is no genuine conflict in any situation. -/
theorem no_genuine (q : Request) : ¬ GenuineConflictAt (employerRequest .assessment) lawFilers q :=
  fun h => compatible q h.1

end BihLaw.Findings.Bih0202
