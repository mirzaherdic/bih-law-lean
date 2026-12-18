import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0335: mentoring as a minimum condition for associate and full professor (Okvirni zakon o visokom obrazovanju čl. 28 st. 1) vs three additional papers in place of mentoring for a candidate who for objective reasons could not mentor (Brčko Zakon o visokom obrazovanju čl. 135 st. 2, 3)

Formalized in MH-562.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 28 st. 1:
'Minimalni uslovi za izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj ustanovi su: … vanredni
profesor: proveden najmanje jedan izborni period u zvanju docenta, te najmanje pet naučnih radova objavljenih u
priznatim publikacijama, objavljena knjiga i originalni stručni uspjeh kao što je projekat, patent ili originalni
metod, sve nakon izbora u zvanje docenta, mentorstvo kandidata za stepen drugog ciklusa; … redovni profesor: … te
uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa.' Text: 59/07 with 59/09 applied by hand.

Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 21/24
(prečišćeni tekst), 4/26):
* čl. 121 st. 1 tač. e: 'vanrednog profesora, proveden najmanje jedan izborni period u zvanju docenta, najmanje pet
  naučnih radova objavljenih u priznatim publikacijama, objavljena knjiga i originalni stručni uspjeh kao što je
  projekt, patent ili originalni metod, sve nakon izbora u zvanje docenta i mentorstvo najmanje jednog kandidata za
  stepen drugog ciklusa studija;' st. 2: the minimum conditions are those of framework čl. 28.
* čl. 135 st. 2: 'U slučaju da kandidat pri izboru u zvanja iz objektivnih razloga nije mogao ispuniti uslov
  mentorstva za drugi, odnosno treći ciklus studija, uvodi se ekvivalencija, odnosno supstitucija mentorstva sa tri
  dodatna naučna rada objavljena u priznatim publikacijama, u odnosu na minimalne uslove utvrđene zakonom.' st. 3:
  'Objektivni razlozi definiraju se statutom visokoškolske ustanove.'
* čl. 163 st. 1: the law does not apply to theological faculties, schools and academies.
Text: the official consolidated text 21/24 with 4/26 applied by hand (4/26 changed only čl. 12–14, 35 and 35a).

Statut Brčko distrikta čl. 1 st. 4: District laws must comply with the laws of the institutions of BiH.

Modelling choices.
* Situation: a docent of a higher education institution in Brčko District applying for associate professor: the
  conditions of framework čl. 28 and Brčko čl. 121 st. 1 tač. e, and whether the institution is theological.
* Conduct: whether the senate elects him (`Bool`).
* Reading of the framework: 'minimalni uslovi' makes each listed condition necessary, so the framework forbids
  electing an associate professor who has mentored no second-cycle candidate (the same reading as BIH-0327). It names
  no equivalent.
* Reading of čl. 135 st. 2: it lets the senate elect a candidate who meets the other minimum conditions and has three
  papers beyond the five of čl. 121 st. 1 tač. e in place of the mentoring he could not do for objective reasons; it
  is a permission. 'iz objektivnih razloga' is an `OpenTerm`: the institution's statute defines the reasons (st. 3)
  and the senate applies them, so the theorem takes its determination in the witness as a hypothesis.
* 'originalni stručni uspjeh kao što je projekt, patent ili originalni metod' is met by a patent, which the words name;
  it is a field, not an open term, because the witness holds one of the named examples.
* Binding force: framework čl. 63 st. 1 names only RS and cantonal laws; for Brčko the duty to comply rests on Statut
  čl. 1 st. 4, which makes District laws comply with state laws but gives no rule a priority clause in `Defeasible`'s
  sense, so *lex superior* does not settle. Brčko čl. 158 applies the framework only to what the Brčko law does not
  regulate. Whether the State was competent to enact čl. 28 is a constitutional question this module does not decide;
  no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0335

/-- A docent of a higher education institution in Brčko District who applies for associate professor. -/
structure Candidate where
  /-- The institution is a theological faculty, school or academy (čl. 163 st. 1). -/
  theological : Bool
  /-- He has spent at least one term as docent. -/
  termAsDocent : Bool
  /-- Scientific papers in recognised publications since his election as docent. -/
  papers : Nat
  /-- He has published a book since then. -/
  book : Bool
  /-- He holds one of the named original professional achievements (a project, patent or original method). -/
  achievement : Bool
  /-- He has mentored a candidate for the second-cycle degree. -/
  mentoredSecond : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26",
    article := article }

/-- 'iz objektivnih razloga nije mogao ispuniti uslov mentorstva' (čl. 135 st. 2): the statute of the institution
defines the objective reasons (st. 3), and the senate finds whether the candidate's case is one of them. -/
def objectiveReasons : OpenTerm Candidate :=
  { term := "iz objektivnih razloga nije mogao ispuniti uslov mentorstva",
    source := brckoSource "čl. 135 st. 2, 3",
    decidedBy := "the senate of the higher education institution, applying the reasons its statute defines (čl. 135 st. 3)",
    why := "the law names no reason; it leaves them to each institution's statute" }

/-- Framework čl. 28 st. 1, indent 5: 'vanredni profesor: … mentorstvo kandidata za stepen drugog ciklusa'.

Conditions encoded: an election to associate professor of a candidate who has mentored no second-cycle candidate.
Compliant: he is not elected. -/
def frameworkAssociate : Norm Candidate Bool :=
  (fixes (frameworkSource "čl. 28 st. 1") (fun s => s.mentoredSecond = false) false).toNorm

/-- Brčko čl. 135 st. 2 read with čl. 121 st. 1 tač. e: a candidate who for objective reasons could not mentor a
second-cycle candidate may be elected with three papers beyond the five of the minimum conditions.

Conditions encoded: not a theological institution (čl. 163 st. 1); one term as docent; at least eight papers; a
published book; an original professional achievement; no second-cycle mentoring; the objective reason (open term).
Allowed: election. -/
def brckoSubstitution : Norm Candidate Bool :=
  ({ source := brckoSource "čl. 135 st. 2"
     applies := fun s => s.theological = false ∧ s.termAsDocent = true ∧ 8 ≤ s.papers ∧ s.book = true ∧
       s.achievement = true ∧ s.mentoredSecond = false ∧ objectiveReasons.Holds s
     allows := fun _ c => c = true } : Permission Candidate Bool).toNorm

/-- Witness: a docent at a faculty in Brčko District that runs no second-cycle programme in his field, elected docent
five years ago; since then eight papers in recognised publications, a published book and a patent; no master's
candidate to mentor. The faculty's statute lists the absence of a second-cycle programme as an objective reason. -/
def witness : Candidate :=
  { theological := false, termAsDocent := true, papers := 8, book := true, achievement := true,
    mentoredSecond := false }

theorem collide (h : Determined [objectiveReasons] witness) :
    Collide frameworkAssociate brckoSubstitution witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl
      ⟨rfl, rfl, by decide, rfl, rfl, rfl, h objectiveReasons (List.mem_singleton.mpr rfl)⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩

/-- The witness in words: if the statute and the senate count the missing second-cycle programme as an objective
reason, Brčko čl. 135 st. 2 lets the senate elect the docent associate professor with eight papers and no mentoring;
framework čl. 28 st. 1 makes mentoring of a second-cycle candidate a minimum condition and forbids that election.
Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : Determined [objectiveReasons] witness) :
    GenuineConflict frameworkAssociate brckoSubstitution :=
  ⟨witness, collide h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a docent who has mentored a master's candidate is outside the framework's prohibition and outside
čl. 135 st. 2: no collision. -/
theorem no_collision_with_mentoring :
    ¬ Collide frameworkAssociate brckoSubstitution { witness with mentoredSecond := true } := by
  intro ⟨⟨h, _⟩, _⟩
  cases h

/-- Control: with only the five papers of the minimum conditions čl. 135 st. 2 does not govern. -/
theorem no_collision_without_extra_papers :
    ¬ Collide frameworkAssociate brckoSubstitution { witness with papers := 5 } := by
  intro ⟨_, ⟨⟨_, _, h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0335
