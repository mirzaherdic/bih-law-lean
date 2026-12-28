import BihLaw.Defeasible

/-!
# BIH-3959, cross-check (MH-2782)

Second formalization, made from the claim and the two laws alone (`docs/method/cross-check.md`).

Brčko, Zakon o registru zemljišta i prava na zemljištu, čl. 73 st. 3: where the owner went bankrupt before the
application was filed, the entry for which priority had been noted is permitted if the deed was drawn up before the
opening and its date is proved by public certification. Zakon o stečaju, čl. 119 st. 1: after the opening no right in
property of the estate can be validly acquired.
-/

namespace BihLaw.Findings.Bih3959CrossCheck

/-- What the entry does: 'Prijedlog za upis ili brisanje prava' (land register law čl. 73 st. 1). -/
inductive EntryKind where
  /-- A right is acquired by it (ownership, a mortgage). -/
  | acquisition
  /-- A right is deleted (the mortgagee's note of čl. 70 st. 2). -/
  | deletion
  deriving DecidableEq

/-- An application for a full registration (uknjižba) in the Brčko land register. Days are numbered. -/
structure Application where
  kind : EntryKind
  /-- The owner of the land or the mortgagee 'padne pod stečaj'. -/
  bankrupt : Bool
  /-- The proceeding is governed by the present Brčko bankruptcy law: not one opened under another legal order's law,
  nor one begun before 29. 6. 2019 (čl. 296 st. 1). -/
  underPresentLaw : Bool
  /-- The land or the right belongs to the estate (čl. 2 tač. 17). -/
  inEstate : Bool
  openedDay : Nat
  /-- The priority of this entry was noted (čl. 70, 71). -/
  priorityNoted : Bool
  notedDay : Nat
  /-- Filed with the copy of the decision within the time limit of čl. 72 (čl. 73 st. 1). -/
  inTime : Bool
  filedDay : Nat
  /-- Days from the filing to the entry. -/
  delay : Nat
  deedDay : Nat
  /-- 'dan sastavljanja isprave dokazan javnom ovjerom'. -/
  deedDateCertified : Bool
  /-- What any registration needs (čl. 43, 44, 51 to 54, 107). -/
  generalConditions : Bool
  /-- The acquirer relies in good faith on what the register shows (čl. 8 st. 3 to 5), so does not know of the
  opening. -/
  reliesOnRegister : Bool

/-- What comes of the application. -/
inductive Outcome where
  | refused
  /-- Entered, but the right is not validly acquired. -/
  | enteredWithoutEffect
  /-- Entered with the effect of čl. 30 st. 2: 'upis kojim se konačno stiču, prenose, ograničavaju ili prestaju
  knjižna prava'. -/
  | enteredWithEffect
  deriving DecidableEq

def landAct : String := "Zakon o registru zemljišta i prava na zemljištu"
def bankruptcyAct : String := "Zakon o stečaju"

def landSource : Source where
  jurisdiction := .brcko
  rank := .law
  act := landAct
  gazette := "Službeni glasnik Brčko distrikta BiH 11/01, 1/03, 14/03, 19/07, 2/08"
  article := "čl. 73 st. 3, čl. 30 st. 2"

def bankruptcySource (article : String) : Source where
  jurisdiction := .brcko
  rank := .law
  act := bankruptcyAct
  gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)"
  article := article

/-- The conditions of čl. 73 st. 3, first sentence: 'Ako vlasnik zemljišta ili hipotekarni vjerovnik padnu pod stečaj
prije nego što bude podnesen prijedlog, upis za koji je bio zabilježen prvenstveni red dopustiće se samo ako je isprava
o poslu bila već sastavljena prije dana otvaranja stečaja, a dan sastavljanja isprave dokazan javnom ovjerom', with
st. 1 (time limit) and what every registration needs. As written it covers deletions too, and any bankruptcy. -/
def landScope (s : Application) : Prop :=
  s.bankrupt = true ∧ s.openedDay < s.filedDay ∧ s.priorityNoted = true ∧ s.inTime = true ∧
    s.deedDay < s.openedDay ∧ s.deedDateCertified = true ∧ s.generalConditions = true

/-- Čl. 73 st. 3 as a permission: 'dopustiće se', and the entry has the effect of čl. 30 st. 2.

`overrides`: the second sentence says when the bankruptcy law decides, 'Ako isprava ne ispunjava te pretpostavke,
prosuđivaće se prema propisima o stečaju da li je takav upis dopušten ili nije'. So where the deed does meet them, the
answer is this paragraph's and not that of the 'propisi o stečaju'. This is a reading a contrario, but the sentence says
nothing if those regulations decide in both cases. `conflict_without_clause` and `settled_without_clause` show what
follows without it.

Čl. 73 was never amended (1/03 to 2/12). 11/01 entered into force on the eighth day after publication; the day is that
of the property law published in the same issue, 14. 10. 2001. Only its being before 2019 matters. -/
def land : Norm Application Outcome where
  source := landSource
  enacted := 20011014
  scope := landScope
  overrides := fun src => src.act = bankruptcyAct
  deontic := .permission fun _ c => c = .enteredWithEffect

/-- The conditions of čl. 119 st. 1: 'Nakon otvaranja stečajnog postupka ne mogu se valjano sticati prava na dijelovima
imovine koja ulazi u stečajnu masu i u slučaju da se sticanje zasniva na raspolaganju stečajnog dužnika, prinudnom
izvršenju ili osiguranju u korist stečajnog povjerioca'. The right is acquired by the entry (land register law čl. 5
st. 1, čl. 30 st. 2), so its day is the day of the entry. -/
def bankruptcyScope (s : Application) : Prop :=
  s.bankrupt = true ∧ s.underPresentLaw = true ∧ s.inEstate = true ∧ s.kind = .acquisition ∧
    s.openedDay < s.filedDay + s.delay

/-- Čl. 119 st. 2: 'Odredbe stava 1 ovog člana ne odnose se na slučajeve sticanja povjerenjem u javne evidencije u kojima
se vode podaci o nepokretnostima i pravima na nepokretnostima.' -/
def publicFaith : Exception Application where
  source := bankruptcySource "čl. 119 st. 2"
  holds := fun s => s.reliesOnRegister = true

/-- Čl. 119 st. 1 as a prohibition. In force 29. 6. 2019 (čl. 299). It names no other law and has no priority clause. -/
def bankruptcy : Norm Application Outcome where
  source := bankruptcySource "čl. 119 st. 1"
  enacted := 20190629
  scope := bankruptcyScope
  exceptions := [publicFaith]
  deontic := .duty fun _ c => c ≠ .enteredWithEffect

/-- A company has the priority of a sale noted (day 10) and sells the land by a deed certified on day 20. Bankruptcy is
opened on day 30. The buyer, who knows of it, files on day 40, within the time limit; the entry is made on day 45. -/
def witness : Application where
  kind := .acquisition
  bankrupt := true
  underPresentLaw := true
  inEstate := true
  openedDay := 30
  priorityNoted := true
  notedDay := 10
  inTime := true
  filedDay := 40
  delay := 5
  deedDay := 20
  deedDateCertified := true
  generalConditions := true
  reliesOnRegister := false

theorem witness_land : landScope witness := by
  simp [landScope, witness]

theorem witness_bankruptcy : bankruptcyScope witness := by
  simp [bankruptcyScope, witness]

theorem bankruptcy_applies : bankruptcy.applies witness := by
  refine ⟨witness_bankruptcy, ?_⟩
  intro e he
  simp only [bankruptcy, List.mem_singleton] at he
  subst he
  simp [publicFaith, witness]

theorem collision : Collide land bankruptcy witness :=
  ⟨Norm.applies_of_no_exceptions rfl witness_land, bankruptcy_applies, .enteredWithEffect, rfl, fun h => h rfl⟩

theorem acts_differ : bankruptcyAct ≠ landAct := by decide

/-- The bankruptcy law is the later act. -/
theorem later : PrevailsBy .posterior bankruptcy land :=
  ⟨rfl, rfl, acts_differ, by decide, by decide⟩

/-- **The conflict.** In the witness case čl. 73 st. 3 permits the entry by which the buyer becomes owner, and čl. 119
st. 1 says that the right cannot be validly acquired. The buyer does not rely on the register, so čl. 119 st. 2 does not
help. The later date points to the bankruptcy law, the second sentence of čl. 73 st. 3 to the land register law:
nothing settles the pair. -/
theorem conflict : GenuineConflict land bankruptcy :=
  ⟨witness, collision, fun h => h.2 .posterior later, fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-! ## Controls: other readings -/

/-- Čl. 73 st. 3 without the priority clause. -/
def landNoClause : Norm Application Outcome :=
  { land with overrides := fun _ => False }

/-- As written, čl. 73 st. 3 is not the narrower norm: it also covers the deletion of a mortgage. -/
theorem not_narrower : ¬ MoreSpecific landNoClause bankruptcy :=
  not_moreSpecific_of (t := { witness with kind := .deletion })
    (by simp [landNoClause, land, landScope, witness])
    (by simp [bankruptcy, bankruptcyScope, witness])

/-- Without the clause, and with the whole paragraph compared, the later bankruptcy law prevails. -/
theorem settled_without_clause : Settled bankruptcy landNoClause := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, acts_differ, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_narrower hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- The part of čl. 73 st. 3 on which the laws meet: rights acquired in the estate of a present-day proceeding. -/
def landCase : Norm Application Outcome :=
  { landNoClause with
    scope := fun s => landScope s ∧ s.underPresentLaw = true ∧ s.inEstate = true ∧ s.kind = .acquisition }

theorem case_narrower : MoreSpecific landCase bankruptcy := by
  refine ⟨?_, { witness with priorityNoted := false }, ?_, ?_⟩
  · intro t ⟨h, hu, he, hk⟩
    exact ⟨h.1, hu, he, hk, Nat.lt_of_lt_of_le h.2.1 (Nat.le_add_right _ _)⟩
  · simp [bankruptcy, bankruptcyScope, witness]
  · simp [landCase, landScope, witness]

/-- Without the clause, but with that part compared, the earlier rule is the special one and the conflict is genuine. -/
theorem conflict_without_clause : GenuineConflict landCase bankruptcy := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨witness_land, rfl, rfl, rfl⟩, bankruptcy_applies,
    .enteredWithEffect, rfl, fun h => h rfl⟩, ?_⟩
  exact unsettled_specialis_posterior ⟨rfl, rfl, case_narrower⟩
    ⟨rfl, rfl, acts_differ, by decide, by decide⟩

/-- An acquirer who relies on the register in good faith is outside the ban: nothing collides. -/
theorem no_collision_if_relies (s : Application) (h : s.reliesOnRegister = true) :
    ¬ Collide land bankruptcy s :=
  not_collide_of_defeated_right ⟨publicFaith, List.mem_singleton.2 rfl, h⟩

/-- Čl. 119 st. 2 read so widely that a noted priority is itself 'povjerenje u javne evidencije', whatever the acquirer
knows. Not the reading taken: čl. 8 st. 3 protects who 'je u dobroj vjeri postupalo', and čl. 73 st. 3 asks for no
good faith. -/
def bankruptcyWide : Norm Application Outcome :=
  { bankruptcy with
    exceptions := [{ source := bankruptcySource "čl. 119 st. 2"
                     holds := fun s => s.reliesOnRegister = true ∨ s.priorityNoted = true }] }

theorem no_conflict_if_note_is_faith : ¬ GenuineConflict land bankruptcyWide := by
  intro ⟨s, h, _⟩
  exact not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, Or.inr h.1.1.2.2.1⟩ h

/-- Čl. 73 st. 3 read as a rule for the register only: the entry is made, and whether the right is valid is left to the
bankruptcy law. Then nothing collides. Not the reading taken: a registration acquires the right (čl. 30 st. 2). -/
def landFormal : Norm Application Outcome :=
  { land with deontic := .permission fun _ c => c = .enteredWithoutEffect }

theorem no_conflict_if_formal : ¬ GenuineConflict landFormal bankruptcy := by
  intro ⟨_, ⟨_, _, c, hc, hn⟩, _⟩
  change c = .enteredWithoutEffect at hc
  subst hc
  exact hn (fun h => Outcome.noConfusion h)

/-- 'Dopustiće se samo ako' read as one more requirement beside the bankruptcy law: a refusal then keeps both. Not the
reading taken: the second sentence sends only the other deeds to the bankruptcy law. -/
def landRequirement : Norm Application Outcome :=
  { land with
    scope := fun s => s.bankrupt = true ∧ s.openedDay < s.filedDay ∧ s.priorityNoted = true
    deontic := .duty fun s c => c = .refused ∨ (s.deedDay < s.openedDay ∧ s.deedDateCertified = true) }

theorem no_conflict_if_requirement : ¬ GenuineConflict landRequirement bankruptcy := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h .refused ⟨Or.inl rfl, fun h => Outcome.noConfusion h⟩

/-- The right treated as acquired on the day of the note, whose rank the entry has (čl. 73 st. 1). -/
def bankruptcyFromNote : Norm Application Outcome :=
  { bankruptcy with scope := fun s => bankruptcyScope s ∧ s.openedDay < s.notedDay }

/-- Then a note older than the opening takes the case out. Not the reading taken: čl. 73 st. 1 gives the entry the noted
rank, and no provision gives it an earlier day of acquisition. -/
theorem no_collision_if_from_note (s : Application) (h : s.notedDay ≤ s.openedDay) :
    ¬ Collide land bankruptcyFromNote s :=
  fun hc => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hc.2.1.1.2 h)

end BihLaw.Findings.Bih3959CrossCheck
