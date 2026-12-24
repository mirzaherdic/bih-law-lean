import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1194: the content and form of the document of the master craftsman's exam in Županija Zapadnohercegovačka: prescribed by the cantonal minister (Zakon o obrazovanju odraslih čl. 23 st. 3) vs by the federal minister (FBiH Zakon o obrtu i srodnim djelatnostima čl. 43 st. 6)

Formalized in MH-945.

The norms.
* Cantonal (17/15) čl. 23 st. 3: 'Naziv, sadržaj i oblik isprave koja se stječe polaganjem ispita iz stavka (1) ovoga članka
  propisuje ministar posebnim propisom.' St. 1 names the assistants' exams, the master's exams and the exams of professional
  competence for related crafts. The ministar is the cantonal minister of education (čl. 6 st. 2).
* Federal (75/21) čl. 43 st. 6: 'Ministar pravilnikom propisuje način polaganja majstorskog ispita, te sadržaj i oblik diplome
  iz stava (4) ovog člana.' St. 4: 'Nakon uspješno položenog majstorskog ispita majstoru se izdaje diploma o majstorskom
  zvanju.' The Ministar is the federal minister of development, entrepreneurship and crafts (čl. 4 st. 4).

**The reading the result rests on** (`Reading.oneDocument`): the two paragraphs speak of one document, the one a person gets
for passing the master's exam. The cantonal law calls it, in the singular, 'isprava koja se stječe polaganjem ispita'; the
federal law has one diploma issued after the exam passed; the exam is one (the same commission of an institution for adult
education, federal čl. 43 st. 1, cantonal čl. 23 st. 4). One document has one content and one form, and each law names the
one minister who prescribes them. That is why the case differs from BIH-0923, where each law had a rulebook detail its own
conditions and two rulebooks could stand side by side.

On the other reading (`Reading.twoDocuments`) the institution issues a cantonal document under education law and, beside it,
the federal diploma, each on the form of its own minister. Nothing then collides (`no_collision_twoDocuments`). No provision
of either law speaks of a second document, but none excludes it.

That one minister could copy the other's form does not help on the first reading: each law still names a different minister
as the one who prescribes. It would spare the institution (`no_clash_equal_forms`, on the form used).

Priority. Cantonal čl. 40 st. 2 ('U slučaju sukoba odredbi ovoga zakona i drugog zakona, primijenit će se odredbe ovog
zakona') is given as `overrides`, which works only within one legal order. The federal law is later but of another order.
Education is a cantonal competence (FBiH Constitution čl. III.4 tač. b); which level may regulate the document is a
constitutional question not decided here. Neither minister's regulation was read.
-/

namespace BihLaw.Findings.Bih1194

/-- The exams of cantonal čl. 23 st. 1. -/
inductive Exam where
  | assistant
  | master
  | relatedCraft
  deriving DecidableEq, Repr

inductive Minister where
  | cantonal
  | federal
  deriving DecidableEq, Repr

/-- Under which law a document is issued. -/
inductive Law where
  | cantonal
  | federal
  deriving DecidableEq, Repr

/-- What the two paragraphs speak of. -/
inductive Reading where
  /-- One document for the exam passed (taken). -/
  | oneDocument
  /-- A cantonal document and a federal diploma side by side. -/
  | twoDocuments
  deriving DecidableEq, Repr

/-- An exam passed before the commission of an institution of the Županija, and the forms (numbered) the two ministers have
prescribed. A master's exam here is one of federal čl. 42 and 43, for a craft for which it is provided, begun after the
federal law entered into force (procedures begun before end under the earlier rules, čl. 83; MH-1242). -/
structure Case where
  exam : Exam
  cantonalForm : Nat
  federalForm : Nat
  deriving DecidableEq, Repr

/-- Who prescribes the content and form of the document issued under each law. -/
structure Prescribing where
  prescriber : Law → Minister

/-- `m` prescribes the content and form of the document that the paragraph of law `l` speaks of. -/
def Prescribes (r : Reading) (l : Law) (m : Minister) (c : Prescribing) : Prop :=
  match r with
  | .oneDocument => ∀ k, c.prescriber k = m
  | .twoDocuments => c.prescriber l = m

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/15", article := "čl. 23 st. 3" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/21", article := "čl. 43 st. 6" }

/-- Cantonal čl. 23 st. 3 with st. 1 (quoted above). Condition: one of the three exams, which are all of `Exam`. Compliant: the
cantonal minister prescribes the content and form of the document. -/
def cantonalForm (r : Reading) : Norm Case Prescribing :=
  { source := cantonSource
    enacted := 20150724
    scope := fun _ => True
    overrides := fun _ => True
    deontic := .duty fun _ c => Prescribes r .cantonal .cantonal c }

/-- Federal čl. 43 st. 6 with st. 4 (quoted above). Condition: the master's exam. Compliant: the federal minister prescribes
the content and form of the diploma. -/
def federalForm (r : Reading) : Norm Case Prescribing :=
  { source := fbihSource
    enacted := 20210930
    scope := fun s => s.exam = .master
    deontic := .duty fun _ c => Prescribes r .federal .federal c }

/-- Every master's exam, on the reading of one document. -/
theorem collide_of (s : Case) (h : s.exam = .master) :
    Collide (cantonalForm .oneDocument) (federalForm .oneDocument) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨hc, hf⟩
  exact Minister.noConfusion ((hc .cantonal).symm.trans (hf .cantonal))

/-- Witness: a candidate passes the master's exam before the commission of an institution in Ljubuški; the two ministers have
prescribed different forms (assumed; `conflict` does not use them). -/
def witness : Case := { exam := .master, cantonalForm := 1, federalForm := 2 }

/-- The content and form of the document the witness gets are prescribed by the cantonal minister under the cantonal law and
by the federal minister under the federal one. Two legal orders, neither defers: genuine, on the reading that both speak of
one document. -/
theorem conflict : GenuineConflict (cantonalForm .oneDocument) (federalForm .oneDocument) :=
  ⟨witness, collide_of witness rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading: two documents, each on its own minister's form. -/
theorem no_collision_twoDocuments (s : Case) :
    ¬ Collide (cantonalForm .twoDocuments) (federalForm .twoDocuments) s :=
  fun ⟨_, _, h⟩ => h ⟨fun | .cantonal => .cantonal | .federal => .federal⟩ ⟨rfl, rfl⟩

/-- Control: the other exams of cantonal čl. 23 st. 1 are outside the federal norm. -/
theorem no_collision_other_exam (r : Reading) (s : Case) (h : s.exam ≠ .master) :
    ¬ Collide (cantonalForm r) (federalForm r) s :=
  fun hc => h hc.2.1.1

/-! ## The form the institution uses for the one document -/

def useCantonal : Norm Case Nat :=
  { source := cantonSource, enacted := 20150724, scope := fun _ => True, overrides := fun _ => True
    deontic := .duty fun s used => used = s.cantonalForm }

def useFederal : Norm Case Nat :=
  { source := fbihSource, enacted := 20210930, scope := fun s => s.exam = .master
    deontic := .duty fun s used => used = s.federalForm }

/-- For the institution: once the prescribed forms differ, one document cannot be on both. -/
theorem conflict_form_used : GenuineConflict useCantonal useFederal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro used ⟨h1, h2⟩
  have e1 : used = 1 := h1
  have e2 : used = 2 := h2
  omega

/-- Control: with equal forms the institution can honour both. -/
theorem no_clash_equal_forms (s : Case) (h : s.cantonalForm = s.federalForm) : ¬ Collide useCantonal useFederal s :=
  fun ⟨_, _, hc⟩ => hc s.cantonalForm ⟨rfl, h⟩

end BihLaw.Findings.Bih1194
