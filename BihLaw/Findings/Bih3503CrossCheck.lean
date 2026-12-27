import BihLaw.Defeasible

/-!
# BIH-3503, second formalization (MH-2507)

Written from the claim and the articles alone. The Constitution of Zeničko-dobojski kanton (čl. 38a st. 1) counts as a vital
national interest, besides the subjects it names, "druga pitanja, ukoliko tako smatra dvotrećinska većina jednog od klubova". The
FBiH Constitution (čl. V.7a tač. 1) makes the list protected in the cantons identical to its own ("identična je listi sadržanoj u
članu IV.5.17.a", in the consolidated text čl. IV.A.17a), and Amendment CXVI (79/22) deleted that clause there.

The question reaches a decision twice: the chair and deputy chairs decide whether a law is on the list (čl. 38a st. 3; čl. V.7a
tač. 3), and the Constitutional Court of the Federation decides whether it concerns the vital interest (čl. 38b st. 2 to 5; čl.
V.7b st. 2, 4, 5). The conflict is proved at both.
-/

namespace BihLaw.Findings.Bih3503CrossCheck

/-- A law, regulation or act before the Assembly, by what it is about. -/
structure Act where
  about : String
  deriving Repr, DecidableEq

inductive Stage where
  /-- The chair or a deputy claims the law is on the list; they must decide within 7 days. -/
  | chairs
  /-- The club has decided under čl. 38b st. 1 / V.7b st. 1, no majority in each club was reached, and the question was forwarded
  to the Constitutional Court. -/
  | court
  deriving Repr, DecidableEq

/-- A law before the Assembly of the canton. -/
structure Situation where
  act : Act
  /-- Members of the club of a constituent people. -/
  clubSize : Nat
  /-- … and those of them who consider the question one of vital national interest. -/
  clubFor : Nat
  stage : Stage
  /-- The day of the decision, YYYYMMDD. -/
  day : Nat
  deriving Repr, DecidableEq

/-- "dvotrećinska većina jednog od klubova poslanika konstitutivnih naroda". -/
def twoThirds (s : Situation) : Prop := 0 < s.clubSize ∧ 2 * s.clubSize ≤ 3 * s.clubFor

/-- The decision: whether the law is one of vital national interest, and whether it then counts as adopted. -/
structure Decision where
  vitalInterest : Bool
  adopted : Bool
  deriving Repr, DecidableEq

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .constitution, act := "Ustav Zeničko-dobojskog kantona"
    gazette := "Službene novine Federacije BiH 7/96; Službene novine Zeničko-dobojskog kantona 1/96, 10/00, 8/04, 10/04"
    article := article }

def federation (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, \
71/05, 72/05, 88/08, 79/22, 80/22"
    article := article }

/-- The act concerns one of the subjects both lists name (representation, identity of a people, constitutional amendments, education,
language …). The Court decides that in each case. (The canton writes 'proporcionalno', the Federation 'adekvatno' represented;
nothing here turns on it.) In the blind version this was a plain field; made an open term after the comparison (MH-2507). -/
def named : OpenTerm Act :=
  { term := "da li se dati zakon, propis ili akt odnosi na vitalni nacionalni interes konstitutivnog naroda"
    source := canton "čl. 38b st. 2"
    decidedBy := "the Constitutional Court of the Federation of BiH"
    why := "whether an act touches a subject as wide as 'identitet jednog konstitutivnog naroda' is weighed in each case" }

/-- The canton's list (čl. 38a st. 1): the named subjects "i druga pitanja, ukoliko tako smatra dvotrećinska većina jednog od
klubova poslanika konstitutivnih naroda u Skupštini Kantona". -/
def onCantonList (s : Situation) : Prop := named.Holds s.act ∨ twoThirds s

/-- The FBiH list (čl. IV.A.17a) on the day of the decision. Until 5. 10. 2022 it ended with "i druga pitanja koja bi se tretirala
kao pitanja od vitalnog nacionalnog interesa, ukoliko tako smatra 2/3 jednog od klubova". Amandman CXVI: this text "briše se". The
list says what vital interests are ("su definirani na slijedeći način"), so what it does not name is none. For the cantons the
club is the one in their assembly (čl. V.7a tač. 1, second sentence). -/
def onFederalList (s : Situation) : Prop := named.Holds s.act ∨ (s.day < 20221005 ∧ twoThirds s)

/-- The order of the High Representative's decision 79/22: "Ovi amandmani će imati prvenstvo u odnosu na bilo koje nekonzistentne
odredbe zakona, propisa i akata", and the authorities "ostaju u obavezi da usklade takve zakone, propise i akte s Ustavom
Federacije"; Ustav kantona čl. 4: "Ovaj Ustav mora biti u skladu sa Ustavom Federacije". Priority of a higher constitution across
legal orders: it names the norm to apply and leaves the canton's text a defect. Čl. 4 is a duty to conform, not a clause by which a
single provision gives way, so no `yields` is set. -/
def overCanton (src : Source) : Prop := src.jurisdiction = .canton "Zeničko-dobojski"

/-! ## Before the Constitutional Court -/

/-- Ustav kantona čl. 38a st. 1 with čl. 38b st. 3: another question which two thirds of the club consider such "smatra[…] se" a vital
national interest; then "zakon, propis ili akt se smatra neusvojenim". The duty is stated only for these other questions: a law on
a named subject may still be found not to touch the interest. -/
def clubDecides : Norm Situation Decision :=
  { source := canton "čl. 38a st. 1, čl. 38b st. 3"
    scope := fun s => s.stage = .court ∧ ¬ named.Holds s.act ∧ twoThirds s
    deontic := .duty fun _ c => c.vitalInterest = true ∧ c.adopted = false }

/-- Ustav FBiH čl. V.7a tač. 1 with čl. V.7b st. 5: what is not on the list is no vital national interest in a canton; then "zakon,
propis ili akt se smatra usvojenim/usvaja se prostom većinom glasova". -/
def closedList : Norm Situation Decision :=
  { source := federation "čl. V.7a tač. 1, čl. V.7b st. 5, Amandman CXVI"
    scope := fun s => s.stage = .court ∧ ¬ onFederalList s
    outranks := overCanton
    deontic := .duty fun _ c => c.vitalInterest = false ∧ c.adopted = true }

def parkingFees : Act := { about := "parking fees at the canton's sports halls" }

/-- In 2026 the Assembly passes a law on parking fees at the canton's sports halls. Six of the eight members of one club
consider it a question of vital national interest; the clubs do not agree, and the case is before the Constitutional Court. -/
def witness : Situation :=
  { act := parkingFees, clubSize := 8, clubFor := 6, stage := .court, day := 20261201 }

theorem collide (h : ¬ named.Holds parkingFees) : Collide clubDecides closedList witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h, by simp [twoThirds, witness]⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [onFederalList, witness, h]⟩,
    fun _ h => Bool.noConfusion (h.1.1.symm.trans h.2.1)⟩

/-- **BIH-3503.** If the law touches none of the named subjects, the Court must find a vital interest, and the law not adopted (canton); it must find none, and the law is
adopted (Federation). -/
theorem conflict (h : ¬ named.Holds parkingFees) : GenuineConflict clubDecides closedList :=
  ⟨witness, collide h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The FBiH Constitution is the one to apply. -/
theorem federation_prevails (h : ¬ named.Holds parkingFees) : Prevails closedList clubDecides witness := by
  refine ⟨(collide h).2.1, (collide h).1, ⟨.superior, Or.inr (Or.inr rfl), fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, clubDecides, closedList, canton, federation])
  | posterior => exact absurd h.1 (by simp [SameOrder, clubDecides, closedList, canton, federation])
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, clubDecides, closedList, canton, federation])
    · exact absurd h.1 (by simp [clubDecides, canton])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-! ## Before the chair and the deputy chairs -/

/-- Ustav kantona čl. 38a st. 3: they "dužni su da u roku od 7 dana odluče da li neki od zakona, propisa ili akata spada u listu iz
stava 1." The conduct is their answer. -/
def cantonAnswer : Norm Situation Bool :=
  { source := canton "čl. 38a st. 1 i 3"
    scope := fun s => s.stage = .chairs
    deontic := .duty fun s c => c = true ↔ onCantonList s }

/-- Ustav FBiH čl. V.7a tač. 3: the same duty, "da li neki od zakona, propisa ili akata potpada pod listu". -/
def federalAnswer : Norm Situation Bool :=
  { source := federation "čl. V.7a tač. 1 i 3, Amandman CXVI"
    scope := fun s => s.stage = .chairs
    outranks := overCanton
    deontic := .duty fun s c => c = true ↔ onFederalList s }

/-- The lists alone conflict, whatever the Court may examine: the same law is on the one and not on the other. -/
theorem conflict_on_the_list (hn : ¬ named.Holds parkingFees) : GenuineConflict cantonAnswer federalAnswer := by
  refine ⟨{ witness with stage := .chairs },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h, g⟩
  have h1 : c = true := h.2 (Or.inr (by simp [twoThirds, witness]))
  exact absurd (g.1 h1) (by simp [onFederalList, witness, hn])

/-! ## Controls -/

/-- Until the amendment, and for the named subjects still, the two lists are the same. -/
theorem same_list (s : Situation) (h : s.day < 20221005 ∨ named.Holds s.act) : onCantonList s ↔ onFederalList s := by
  unfold onCantonList onFederalList
  constructor
  · rintro (h1 | h1)
    · exact Or.inl h1
    · exact h.elim (fun hd => Or.inr ⟨hd, h1⟩) Or.inl
  · rintro (h1 | h1)
    · exact Or.inl h1
    · exact Or.inr h1.2

/-- The main objection: were čl. V.7a a reference to the list as it stood when the canton's text was written, the clause would
still be on it and nothing would collide. The words ("identična je listi sadržanoj u …") keep the two lists the same, not alike
once. -/
theorem no_conflict_if_list_frozen :
    ¬ GenuineConflict clubDecides { closedList with scope := fun s => s.stage = .court ∧ ¬ onCantonList s } :=
  fun ⟨_, hg⟩ => hg.1.2.1.1.2 (Or.inr hg.1.1.1.2.2)

end BihLaw.Findings.Bih3503CrossCheck
