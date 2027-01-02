import BihLaw.Defeasible

/-!
# BIH-2726: who wants to care for children and for adults attends one basic training and one additional one (FBiH training programme for 2026, point 12.3), against all fields of both before the decision (Zakon o hraniteljstvu čl. 50 st. 1 and 2)

Formalized in MH-3080.

* Programme, point 12.3 (`čl. 12 st. 3`): 'Polaznik edukacija koji želi obavljati hraniteljstvo za djecu i hraniteljstvo za odrasla lica dužan je, po vlastitom izboru, pohađati
  samo jednu od osnovnih edukacija utvrđenih alinejama a) i b) tačke 10. ovoga Programa edukacija, kao i jednu od dodatnih edukacija koja će se tematski
  odnositi na kategoriju hranjenika koji nisu obuhvaćeni izabranom osnovnom edukacijom.'
* Programme, point 13.1 (`čl. 13`): 'Dodatne edukacije će se tokom 2026. godine provoditi kroz sljedeća tri modula:' and five modules follow, all on children: behaviour and
  emotional needs, discipline and boundaries, crises, contact with the biological family, the carer's strain.
* Programme, point 11.2: 'Sadržaj Dodatnih edukacija utvrđuje se posebno zavisno od iskazanih potreba za dodatnim edukovanjem u nekoj od tematskih oblasti definisanih
  članom 50. Zakona o hraniteljstvu …, kao i za polaznike koji se žele baviti hraniteljstvom i za djecu i za odrasle, a pohađali su samo jednu od osnovnih edukacija'.
* Programme, point 27.1: who completed PRIDE has no duty to attend the basic training for children.
* Law, čl. 50 st. 1 and 2: 'Osposobljavanje i edukacija za obavljanje hraniteljstva koje mora završiti hranitelj za djecu [za odrasla lica], izuzev srodničkog hranitelja, prije izdavanja
  rješenja o ispunjavanju uvjeta za obavljanje hraniteljstva obuhvata sljedeća područja:' with eleven fields for children and ten for adults.

**What the result depends on.** Whether the modules of point 13.1 are the whole additional training of 2026 (`Offer.modules`) or point 11.2 lets another be held for these
applicants (`Offer.tailored`). On the first the two duties cannot both be met (`conflict`); on the second they can (`not_genuine_if_tailored`). No words decide: 13.1
says how the trainings of the year 'će se … provoditi', 11.2 says that their content 'utvrđuje se posebno' for this very group.

'Samo jednu' is read as how many basic trainings are to be attended. If it only says what is enough, the programme lets the applicant stop there, and that
permission collides with the law on both offers, as point 11.2 asks for training in some field, not in all (`conflict_if_enough`).

Coverage is set in the programme's favour: each basic training covers all fields of its own paragraph (point 11.1) and the fields the two paragraphs share; the modules
of point 13.1 cover every field on children that they touch. Two they do not treat: the child's rights (st. 1 tač. f) and recognising and preventing abuse (tač. h),
which the programme teaches in modules 5 and 7 of the basic training for children (point 12.1 e, g).
-/

namespace BihLaw.Findings.Bih2726

inductive Group where
  | children
  | adults
  deriving Repr, DecidableEq

/-- The fields of čl. 50, joined where nothing turns on the difference. -/
inductive Field where
  /-- st. 1 a, b, d; st. 2 a, b, c: foster care, the carer's role, crises in the family -/
  | common
  /-- st. 1 f: 'prava, interesi i dobrobit djeteta' -/
  | childRights
  /-- st. 1 h: 'zaštita djece od zlostavljanja i zanemarivanja i prepoznavanje rizika' -/
  | childAbuse
  /-- st. 1 c, e, g, i, j, k: the other fields on children -/
  | childOther
  /-- st. 2 h: 'integracija odraslih smještenih lica u lokalnu sredinu' -/
  | adultIntegration
  /-- st. 2 i: 'prepoznavanje i praćenje promjena vezanih uz proces starenja' -/
  | ageing
  /-- st. 2 d, e, f, g, j: the other fields on adults -/
  | adultOther
  deriving Repr, DecidableEq

/-- Whether čl. 50 st. 1 (children) or st. 2 (adults) lists the field. -/
def Field.listedFor : Field → Group → Bool
  | .common, _ => true
  | .childRights, .children => true
  | .childAbuse, .children => true
  | .childOther, .children => true
  | .adultIntegration, .adults => true
  | .ageing, .adults => true
  | .adultOther, .adults => true
  | _, _ => false

/-- An additional training. -/
inductive Additional where
  /-- the modules of point 13.1 -/
  | modules2026
  /-- one set for these applicants under point 11.2, on all fields of the group the basic training left out -/
  | allFieldsOf (g : Group)
  /-- one under point 11.2 'u nekoj od tematskih oblasti', a single field -/
  | oneField (f : Field)
  deriving Repr, DecidableEq

/-- The group the training is about ('tematski odnositi na kategoriju hranjenika'). -/
def Additional.about : Additional → Group → Bool
  | .modules2026, .children => true
  | .modules2026, .adults => false
  | .allFieldsOf g, h => g == h
  | .oneField f, h => f.listedFor h

def Additional.covers : Additional → Field → Bool
  | .modules2026, .common => true
  | .modules2026, .childOther => true
  | .modules2026, _ => false
  | .allFieldsOf g, f => f.listedFor g
  | .oneField g, f => g == f

/-- The two readings of what is held in 2026. -/
inductive Offer where
  /-- point 13.1 is the whole offer -/
  | modules
  /-- point 11.2 lets other additional training be held -/
  | tailored
  deriving Repr, DecidableEq

def Offer.has : Offer → Additional → Bool
  | .modules, a => a == .modules2026
  | .tailored, _ => true

/-- Who applies. -/
structure Applicant where
  wantsChildren : Bool
  wantsAdults : Bool
  /-- 'srodnički hranitelj' (čl. 15) -/
  kinship : Bool
  /-- completed the PRIDE training (point 27.1) -/
  pride : Bool
  deriving Repr

def Applicant.wants (a : Applicant) : Group → Bool
  | .children => a.wantsChildren
  | .adults => a.wantsAdults

/-- What the applicant attends before the decision. -/
structure Attendance where
  basicChildren : Bool
  basicAdults : Bool
  additional : Option Additional
  deriving Repr

def Attendance.covers (c : Attendance) (f : Field) : Bool :=
  (c.basicChildren && f.listedFor .children) || (c.basicAdults && f.listedFor .adults) ||
    (match c.additional with
      | some a => a.covers f
      | none => false)

/-- Point 12.3: one basic training and one additional training, among those held, on the group the basic training leaves out. -/
def OneAndOne (o : Offer) (c : Attendance) : Prop :=
  ∃ a, c.additional = some a ∧ o.has a = true ∧
    ((c.basicChildren = true ∧ c.basicAdults = false ∧ a.about .adults = true) ∨
      (c.basicAdults = true ∧ c.basicChildren = false ∧ a.about .children = true))

def programmeSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Program osnovnih i dodatnih edukacija hranitelja u Federaciji Bosne i Hercegovine za 2026. godinu",
    gazette := "not in the gazette: website of the Federal Ministry of Labour and Social Policy, broj 05-31/11-671/26 of 20. 2. 2026",
    article := article }

/-- Point 12.3 (quoted above). Condition: the applicant wants to care for children and for adults. Exception: PRIDE (point 27.1). -/
def oneAndOne (o : Offer) : Norm Applicant Attendance :=
  { source := programmeSource "čl. 12 st. 3, čl. 13"
    enacted := 20260225
    scope := fun a => a.wantsChildren = true ∧ a.wantsAdults = true
    exceptions := [{ source := programmeSource "čl. 27 st. 1", holds := fun a => a.pride = true }]
    deontic := .duty fun _ c => OneAndOne o c }

/-- Čl. 50 st. 1 and 2 (quoted above). Conditions: wants to care for children or for adults; not a kinship carer, who is trained after the decision
(st. 3). Compliant: every field listed for each group the applicant wants to care for is covered. -/
def allFields : Norm Applicant Attendance :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 19/17", article := "čl. 50 st. 1, 2" }
    enacted := 20170323
    scope := fun a => (a.wantsChildren = true ∨ a.wantsAdults = true) ∧ a.kinship = false
    deontic := .duty fun a c => ∀ g f, a.wants g = true → f.listedFor g = true → c.covers f = true }

/-- A couple's representative applies to care for a mother with her child (čl. 20 st. 1 lets one family care for both). -/
def witness : Applicant := { wantsChildren := true, wantsAdults := true, kinship := false, pride := false }

theorem witness_programme (o : Offer) : (oneAndOne o).applies witness :=
  ⟨⟨rfl, rfl⟩, by
    intro e he
    cases he with
    | head => exact fun h => Bool.noConfusion h
    | tail _ h => cases h⟩

theorem witness_law : allFields.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩

/-- An applicant wants to care for a child and its parent. The additional training of 2026 is on children only, so point 12.3 can be met only with the basic
training for adults. The child's rights and the protection of children from abuse (čl. 50 st. 1 f, h) are then not covered. -/
theorem conflict : GenuineConflict (oneAndOne .modules) allFields := by
  refine ⟨witness, ⟨witness_programme _, witness_law, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  rintro ⟨bc, ba, ad⟩ ⟨⟨a, hc, ho, h⟩, hl⟩
  have ha : a = .modules2026 := eq_of_beq ho
  subst ha
  cases hc
  cases h with
  | inl h => exact Bool.noConfusion h.2.2
  | inr h =>
    obtain ⟨h1, h2, _⟩ := h
    cases h1
    cases h2
    have hx := hl .children .childRights rfl rfl
    exact Bool.noConfusion hx

/-- Control: if an additional training on all fields of the other group can be held under point 11.2, both are met. -/
theorem not_genuine_if_tailored : ¬ GenuineConflict (oneAndOne .tailored) allFields := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  refine h ⟨true, false, some (.allFieldsOf .adults)⟩ ⟨⟨_, rfl, rfl, Or.inl ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro g f _ hf
  cases g <;> cases f <;> first | rfl | exact Bool.noConfusion hf

/-- The reading of 'samo jednu' as what is enough: the applicant may stop at one basic and one additional training. -/
def enough (o : Offer) : Norm Applicant Attendance :=
  { oneAndOne o with deontic := .permission fun _ c => OneAndOne o c }

/-- On that reading the collision does not depend on the offer: the basic training for adults with the modules of point 13.1 is allowed, and the law asks for
more. -/
theorem conflict_if_enough (o : Offer) : GenuineConflict (enough o) allFields := by
  refine ⟨witness, ⟨witness_programme o, witness_law, ⟨false, true, some .modules2026⟩, ?_, ?_⟩,
    unsettled_of_rank_ne (show Rank.bylaw ≠ Rank.law by decide) (fun h => h) (fun h => h)⟩
  · exact ⟨_, rfl, by cases o <;> rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩
  · intro hl
    have hx := hl .children .childRights rfl rfl
    exact Bool.noConfusion hx

/-- Control: both basic trainings meet the law. -/
theorem both_basic_meet_law (a : Applicant) (g : Group) (f : Field) (_ : a.wants g = true) (hf : f.listedFor g = true) :
    (Attendance.mk true true none).covers f = true := by
  cases g <;> cases f <;> first | rfl | exact Bool.noConfusion hf

end BihLaw.Findings.Bih2726
