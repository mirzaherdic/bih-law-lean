import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1211: an adult's qualification through recognition of prior learning in Kanton Sarajevo: may be acquired in that procedure (Zakon o obrazovanju odraslih čl. 47 st. 2) vs qualifications are acquired through the system of formal education (čl. 45 st. 4)

Formalized in MH-962. Zakon o obrazovanju odraslih, Službene novine Kantona Sarajevo 40/15, 40/20 (40/20 applied in the corpus).

* Čl. 47 st. 2 (40/15): 'Odraslo lice može steći kvalifikaciju ili njen dio, ključne ili stručne kompetencije, u skladu s utvrđenim
  standardom i u postupku za priznavanje prethodnog učenja kod javno priznatog Organizatora obrazovanja odraslih koji ima rješenje o
  registraciji iz člana 23. stav (4) ovog zakona.'
* Čl. 45 st. 4 (the last words added by 40/20 čl. 16): 'Kvalifikacija, u smislu ovog zakona, jeste formalno priznanje stečenih ključnih i
  stručnih kompetencija utvrđenih standardima, u skladu sa ovim zakonom i stiču se kroz sistem formalnog obrazovanja.'

**Čl. 45 st. 4 is read as closing the other ways.** 40/20 čl. 16 added these words and in the same article deleted st. 5 on how
competences and qualifications are acquired; words that only mention one way among several would do nothing.

**Recognition is not the formal system.** Čl. 4: 'Formalno obrazovanje je učenje usmjereno od strane nastavnika ili instruktora koje se
stiče u obrazovnim ustanovama, a prema nastavnim planovima i programima odobrenim od nadležnih obrazovnih vlasti'. Prior learning is
'znanje, vještine i kompetencije stečene kroz prethodno obrazovanje ili iskustvo', mostly non-formal and informal (čl. 4), and čl. 41
st. 1 sets the three beside each other. Recognition of learning that was itself formal is counted here as acquired through the formal
system (`ThroughFormal`), the reading more favourable to the act.

**What 'stiču se' speaks of** is a parameter (`Item`). The verb is plural and the subject, 'kvalifikacija', singular, so it may speak of
the qualifications or of the competences. Čl. 47 st. 2 allows both to be acquired by recognition, so the conflict is there on either
reading (`conflict_of`). `conflict` takes the qualification, the thing the paragraph defines; on the competences čl. 46 st. 1, changed by
the same amending law ('a stiču se formalnim i neformalnim obrazovanjem te informalnim učenjem'), speaks against the other reading.

**Conditions and conduct.** Both paragraphs address the adult who acquires a qualification or competences under this law. The way, the
organiser and the standard are what the adult chooses or meets, so they are conduct: čl. 47 st. 2 opens a way, čl. 45 st. 4 closes it
for the same person. If the way is instead made a condition, čl. 47 st. 2 becomes the narrower norm of one act and the framework settles
the pair for it (`settled_if_way_is_condition`). That reading is not taken: čl. 45 st. 4 would then forbid nothing čl. 47 st. 2 opens, though
the legislature narrowed it later. The framework does not order one act's paragraphs by date, so this stands as a doubt for the
cross-check.

**Not relied on.** Čl. 56 st. 6 (validated non-formal and informal learning recognised 'izdavanjem javne isprave o stečenim kompetencijama,
odnosno stečenim kvalifikacijama') and čl. 41 st. 3 (access to validation) agree with čl. 47 st. 2. Čl. 2 st. 2 reserves other laws, not
paragraphs of this one.
-/

namespace BihLaw.Findings.Bih1211

/-- The kinds of learning of čl. 8 and čl. 41 st. 1. -/
inductive Learning where
  | formal
  | nonFormal
  | informal
  deriving DecidableEq, Repr

/-- A person who seeks a qualification or competences under the law. -/
structure Person where
  /-- 'Odraslo lice' (čl. 4). -/
  adult : Bool
  /-- How the person learned what is to be recognised. -/
  prior : Learning

/-- What is acquired. -/
inductive Item where
  | qualification
  | competences
  deriving DecidableEq, Repr

inductive Way where
  /-- Completing a programme of formal education (čl. 9). -/
  | formalProgramme
  /-- 'postupak za priznavanje prethodnog učenja'. -/
  | recognition
  deriving DecidableEq, Repr

/-- How the person acquires it. -/
structure Acquisition where
  item : Item
  way : Way
  /-- At a publicly recognised organiser with the registration decision of čl. 23 st. 4. -/
  registeredOrganiser : Bool
  /-- 'u skladu s utvrđenim standardom'. -/
  toStandard : Bool

def law (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službene novine Kantona Sarajevo 40/15, 40/20", article := article }

/-- Acquired through the system of formal education: by a formal programme, or by recognition of learning that was formal. -/
def ThroughFormal (p : Person) (c : Acquisition) : Prop :=
  c.way = .formalProgramme ∨ p.prior = .formal

/-- Čl. 47 st. 2 (quoted above). Condition: an adult. Allowed: a qualification or competences, by recognition of prior learning, to the
standard, at a registered organiser. -/
def byRecognition : Norm Person Acquisition :=
  { source := law "čl. 47 st. 2"
    scope := fun p => p.adult = true
    deontic := .permission fun _ c => c.way = .recognition ∧ c.registeredOrganiser = true ∧ c.toStandard = true }

/-- Čl. 45 st. 4 (quoted above), 'stiču se' read of `r`. Condition: an adult, whom the whole law concerns. Compliant: what `r` names is
acquired through the formal system. -/
def onlyFormal (r : Item) : Norm Person Acquisition :=
  { source := law "čl. 45 st. 4"
    scope := fun p => p.adult = true
    deontic := .duty fun p c => c.item = r → ThroughFormal p c }

theorem unsettled (r : Item) : ¬ Settled byRecognition (onlyFormal r) ∧ ¬ Settled (onlyFormal r) byRecognition :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A self-taught cook with ten years of work. -/
def cook : Person := { adult := true, prior := .informal }

/-- On either reading of 'stiču se' the paragraphs conflict. -/
theorem conflict_of (r : Item) : GenuineConflict byRecognition (onlyFormal r) :=
  ⟨cook, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨r, .recognition, true, true⟩, ⟨rfl, rfl, rfl⟩, fun h => (h rfl).elim (fun e => Way.noConfusion e) (fun e => Learning.noConfusion e)⟩,
    unsettled r⟩

/-- The witness is a self-taught cook who passes the recognition procedure to the set standard at a registered organiser. Čl. 47 st. 2 lets
the cook acquire the qualification so; under čl. 45 st. 4 a qualification is acquired through formal education, which the cook never had. -/
theorem conflict : GenuineConflict byRecognition (onlyFormal .qualification) := conflict_of .qualification

/-- Control: a person whose prior learning was formal is under both paragraphs without a collision. -/
theorem apart_for_formal_learning (r : Item) (p : Person) (h : p.prior = .formal) : ¬ Collide byRecognition (onlyFormal r) p :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inr h

/-! ### The reading not taken: the way as a condition -/

def byRecognitionCase : Norm (Person × Way) Item :=
  { source := law "čl. 47 st. 2"
    scope := fun s => s.1.adult = true ∧ s.2 = .recognition
    deontic := .permission fun _ _ => True }

def onlyFormalCase : Norm (Person × Way) Item :=
  { source := law "čl. 45 st. 4"
    scope := fun s => s.1.adult = true
    deontic := .duty fun s i => i = .qualification → s.2 = .formalProgramme ∨ s.1.prior = .formal }

/-- With the way as a condition čl. 47 st. 2 would be a special rule within one act. -/
theorem settled_if_way_is_condition : Settled byRecognitionCase onlyFormalCase :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, (cook, .formalProgramme), rfl, fun h => Way.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1211
