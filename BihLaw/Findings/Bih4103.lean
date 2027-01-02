import BihLaw.Defeasible

/-!
# BIH-4103: a budget-financed student may move to distance study without additional conditions (Kanton Sarajevo, Normativi i standardi čl. 8 st. 5) vs distance study is a system for self-financing students (Zakon o visokom obrazovanju čl. 3 tač. lll)

Normativi i standardi za obavljanje djelatnosti visokog obrazovanja na području Kantona Sarajevo, Službene novine Kantona Sarajevo 41/26,
in force since 1 October 2026 ("Norms"); Zakon o visokom obrazovanju, Službene novine Kantona Sarajevo 36/22, 28/25 ("the law"; 28/25 leaves
čl. 3 as it was). Formalized in MH-3643.

**Does the definition limit who may study so?** No words decide.
* For a limit: 'formalizovan sistem edukacije samofinansirajućih studenata' makes the payer part of what distance study is; a system that
  takes in students paid from the budget is not the one defined. Without a limit the word would say nothing.
* Against it: čl. 3 only gives meanings. It leaves the details to the statute, and no article of the law says who may enrol in distance
  study or who pays for it. Čl. 3 tač. iii lists learning at a distance as one of three ways any student studies. Čl. 31 and 32, on
  tuition and places paid from the budget, do not mention distance study.
`conflict` takes the definition as a limit; `no_collision_if_only_meaning` is the other reading.

**What do the Norms allow?** St. 5 treats distance study as the traditional form and lets students change 'bez dodatnih uslovljavanja'. Čl. 9
st. 1 wants enrolment 'pod istim uslovima'. Read here: the student keeps the payer they had, since having to become self-financing would be an
additional condition. If the words mean only conditions of study (examinations, points), or the 'uslovi' that must exist include the law's
own, nothing collides (`no_collision_if_study_conditions_only`, `no_collision_if_conditions_include_payer`).

**The open term.** 'Ako za to postoje uslovi': the Norms do not say which conditions or who finds that they exist.

**Priority.** The Government adopts the Norms under čl. 172a of the law, so they stand below it: the law is applied (`law_prevails`), which does
not cure the bylaw. *Lex specialis* and *lex posterior* do not reach across ranks, and no clause of either gives way.
-/

namespace BihLaw.Findings.Bih4103

/-- Who pays the tuition (the law, čl. 31, 32 st. 2, 3). -/
inductive Payer where
  | budget
  | self
  | otherBody
  deriving DecidableEq, Repr

inductive Form where
  | traditional
  | distance
  deriving DecidableEq, Repr

/-- A student of a higher education institution in the canton. -/
structure Student where
  form : Form
  payer : Payer
  deriving Repr

/-- How the student goes on studying. -/
structure Study where
  form : Form
  payer : Payer
  deriving Repr

def normsSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Normativi i standardi za obavljanje djelatnosti visokog obrazovanja na području Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 41/26", article }

/-- The proviso of čl. 8 st. 5. -/
def conditionsExist : OpenTerm Student :=
  { term := "ako za to postoje uslovi"
    source := normsSrc "čl. 8 st. 5"
    decidedBy := "the higher education institution that lets the student change the form of study"
    why := "the Norms do not say which conditions must exist" }

/-- Čl. 8 st. 5: "Studij na daljinu tretira se kao studij koje se realizuje na tradicionalan način studiranja i studenti bez dodatnih
uslovljavanja mogu da prelaze sa jednog na drugi oblik studiranja ako za to postoje uslovi."

Conditions encoded: a student in the traditional form; the conditions exist (open term); `more` is a further condition (for a control).
`allows` is what the student may do. -/
def moveWith (more : Student → Prop) (allows : Student → Study → Prop) : Norm Student Study :=
  { source := normsSrc "čl. 8 st. 5"
    enacted := 20261001
    scope := fun s => s.form = .traditional ∧ conditionsExist.Holds s ∧ more s
    deontic := .permission allows }

/-- As read here: move to distance study and keep the same payer. -/
def move : Norm Student Study := moveWith (fun _ => True) fun s c => c.form = .distance ∧ c.payer = s.payer

/-- The law čl. 3 tač. lll: "'studij na daljinu' znači formalizovan sistem edukacije samofinansirajućih studenata kojim se korištenjem
kompjuterskih tehnologija i interaktivnih nastavnih materijala osigurava pristup nastavnom procesu, što se preciznije uređuje statutom
visokoškolske ustanove".

No condition on the student: the definition holds for the whole law. `content` is what it asks. -/
def definitionWith (content : Study → Prop) : Norm Student Study :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju"
        gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article := "čl. 3 tač. lll" }
    scope := fun _ => True
    deontic := .duty fun _ c => content c }

/-- The definition as a limit: whoever studies at a distance finances their own study. -/
def selfFinancing : Norm Student Study := definitionWith fun c => c.form = .distance → c.payer = .self

/-- A student in the traditional form whose tuition is paid from the cantonal budget. -/
def witness : Student := ⟨.traditional, .budget⟩

theorem collide_witness (h : Determined [conditionsExist] witness) : Collide move selfFinancing witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _), trivial⟩,
    Norm.applies_of_no_exceptions rfl trivial,
    ⟨.distance, .budget⟩, ⟨rfl, rfl⟩, fun hc => absurd (hc rfl) (by decide)⟩

theorem unsettled : ¬ Settled move selfFinancing ∧ ¬ Settled selfFinancing move :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness in words: in the academic year 2026/27 a student at a public university, on a place paid from the budget of the canton (the law,
čl. 32 st. 2), wants to move to the distance form of the programme, and the conditions for it exist. Čl. 8 st. 5 of the Norms lets them move
without an additional condition, so still paid from the budget. Čl. 3 tač. lll of the law, read as a limit, keeps distance study for students
who finance their own study. -/
theorem conflict (h : Determined [conditionsExist] witness) : GenuineConflict move selfFinancing :=
  ⟨witness, collide_witness h, unsettled⟩

/-- There the law is the norm to apply. -/
theorem law_prevails (h : Determined [conditionsExist] witness) : Prevails selfFinancing move witness := by
  obtain ⟨hm, hl, _⟩ := collide_witness h
  exact (superior_beats_posterior (a := selfFinancing) (b := move) rfl (by decide) (fun h => h) (fun h => h) hl hm).2

/-! ## Controls -/

/-- If čl. 3 tač. lll only gives the meaning of a term, it forbids nothing and nothing collides. -/
theorem no_collision_if_only_meaning (s : Student) : ¬ Collide move (definitionWith fun _ => True) s :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

/-- If the 'uslovi' that must exist include the law's, that the student finances their own study, nothing collides. -/
theorem no_collision_if_conditions_include_payer (s : Student) :
    ¬ Collide (moveWith (fun s => s.payer = .self) fun s c => c.form = .distance ∧ c.payer = s.payer) selfFinancing s :=
  fun ⟨ha, _, _, hc, hn⟩ => hn fun _ => hc.2.trans ha.1.2.2

/-- If 'bez dodatnih uslovljavanja' excludes only further conditions of study and leaves the payer to the law, nothing collides. -/
theorem no_collision_if_study_conditions_only (s : Student) :
    ¬ Collide (moveWith (fun _ => True) fun _ c => c.form = .distance ∧ (c.form = .distance → c.payer = .self)) selfFinancing s :=
  fun ⟨_, _, _, hc, hn⟩ => hn hc.2

/-- A student who already finances their own study moves without a collision. -/
theorem no_collision_self_financing (s : Student) (hs : s.payer = .self) : ¬ Collide move selfFinancing s :=
  fun ⟨_, _, _, hc, hn⟩ => hn fun _ => hc.2.trans hs

end BihLaw.Findings.Bih4103
