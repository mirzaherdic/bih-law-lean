import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1659: who decides a secondary-school teacher's objection to the grade for his or her work: the governing board (Zakon o srednjoj školi čl. 100) vs, finally, the minister (Pravilnik o ocjenjivanju 7/21 čl. 23 st. 4)

Formalized in MH-1227. Srednjobosanski kanton.

Zakon o srednjoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; the amending law 15/12 is not in corpus):
* čl. 100: the governing board 'odlučuje, na prijedlog nastavničkog vijeća ili direktora, o prigovoru nastavnika, stručnog saradnika i saradnika, izjavljenom na ocjenu o radu'.

Pravilnik o ocjenjivanju … (Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25):
* čl. 23 st. 1: a teacher or professional associate 'koji je nezadovoljan ocjenom može podnijeti prigovor komisiji iz člana 15.
  ovoga pravilnika u roku od tri dana od dana upoznavanja s ocjenom.'
* čl. 23 st. 2: the commission 'obavezna je odgovoriti na podneseni prigovor' within 15 days.
* čl. 23 st. 3: 'Ako nastavnik i stručni saradnik nije zadovoljan odgovorom na prigovor iz stava (2) ovoga člana, može podnijeti
  prigovor Ministarstvu.'
* čl. 23 st. 4: 'Ministar …, na osnovu zapisnika i mišljenja inspekcije, donosi konačnu odluku.'

**The reading that decides it** (`Reading`).
* `.oneObjection` (taken): both provisions speak of the same thing, the objection of the teacher to the grade for his or her work, and
  each says whose decision disposes of it. The law gives the decision to the board; the rulebook calls the minister's decision
  final ('konačnu'), so no decision of the board stands beside it or after it.
* `.twoRemedies`: the rulebook opens a remedy of its own beside the board's. Then both can be used and nothing collides
  (`no_collision_twoRemedies`). The rulebook does not mention the board and does not reserve its decision.

Modelling choices.
* Situation: an objection, with the school, who objects, against what, and how far the way of čl. 23 has gone. Čl. 100 also covers
  'saradnici', whom the rulebook does not; they are left out of the situation type, for both norms alike.
* 'Na prijedlog' of the teachers' council and the director says how the board comes to its decision; it is no condition of its power.
* Conduct: whether the board and the minister decide, and whose decision settles the objection.
* Priority: a bylaw against its law. The law leaves the closer rules on assessment to the Ministry, with no clause that lets them depart
  from it, so neither norm yields; *lex superior* names the law and does not settle.
-/

namespace BihLaw.Findings.Bih1659

inductive School where
  | primary
  | secondary
  deriving Repr, DecidableEq

inductive Objector where
  | teacher
  | professionalAssociate
  | parent
  deriving Repr, DecidableEq

/-- What the objection is against. -/
inductive Subject where
  | gradeForWork
  | other
  deriving Repr, DecidableEq

/-- An objection lodged in a school of the canton. -/
structure Objection where
  school : School
  by_ : Objector
  against : Subject
  /-- Lodged with the commission within three days of learning the grade (rulebook čl. 23 st. 1). -/
  toCommissionInTime : Bool
  /-- Not satisfied with the commission's answer, the objector turned to the Ministry (čl. 23 st. 3). -/
  toMinistry : Bool
  deriving Repr, DecidableEq

inductive Body where
  | governingBoard
  | minister
  | other
  deriving Repr, DecidableEq

/-- How the objection is dealt with. -/
structure Handling where
  boardDecides : Bool
  ministerDecides : Bool
  /-- The body whose decision disposes of the objection. -/
  settledBy : Body
  deriving Repr, DecidableEq

inductive Reading where
  /-- The law and the rulebook say who disposes of one and the same objection. -/
  | oneObjection
  /-- The rulebook's way to the minister is a separate remedy beside the board's decision. -/
  | twoRemedies
  deriving Repr, DecidableEq

/-- The objector is a teacher or professional associate ('nastavnika i stručnih saradnika'). -/
def Staff (o : Objection) : Prop := o.by_ = .teacher ∨ o.by_ = .professionalAssociate

/-- Zakon o srednjoj školi čl. 100 (quoted above). Conditions encoded: a secondary school; the objection of a teacher or professional associate; against
the grade for his or her work. Compliant: the board decides, and on the reading taken its decision disposes of the objection. In force
1 September 2001. -/
def boardDecides (r : Reading) : Norm Objection Handling :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 100" }
    enacted := 20010901
    scope := fun o => o.school = .secondary ∧ Staff o ∧ o.against = .gradeForWork
    deontic := .duty fun _ h => h.boardDecides = true ∧ (r = .oneObjection → h.settledBy = .governingBoard) }

/-- Rulebook čl. 23 st. 4, with st. 1 to 3 (quoted above). Conditions encoded: a primary or secondary school (all of `School`, čl. 1); a
teacher or professional associate; dissatisfied with the grade; objected to the commission in time; then to the Ministry. Compliant:
the minister decides, and that decision is the final one. In force 10 June 2021 (čl. 41). -/
def ministerDecides : Norm Objection Handling :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
        act := "Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu",
        gazette := "Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25", article := "čl. 23 st. 4" }
    enacted := 20210610
    scope := fun o => Staff o ∧ o.against = .gradeForWork ∧ o.toCommissionInTime = true ∧ o.toMinistry = true
    deontic := .duty fun _ h => h.ministerDecides = true ∧ h.settledBy = .minister }

def witness : Objection :=
  { school := .secondary, by_ := .teacher, against := .gradeForWork, toCommissionInTime := true, toMinistry := true }

theorem collide : Collide (boardDecides .oneObjection) ministerDecides witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Body.noConfusion ((h1.2 rfl).symm.trans h2.2)⟩

/-- The witness in words: a secondary-school teacher graded 'zadovoljava' objects to the commission the next day, is not satisfied with
its answer and objects to the Ministry. If the minister's decision is final, the board has not decided the objection the law gives it;
if the board's decision disposes of it, the minister's is not final. -/
theorem conflict : GenuineConflict (boardDecides .oneObjection) ministerDecides :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* names the law wherever both govern; it does not reconcile them. -/
theorem law_prevails (o : Objection) (ha : (boardDecides .oneObjection).applies o) (hb : ministerDecides.applies o) :
    Prevails (boardDecides .oneObjection) ministerDecides o :=
  (superior_beats_posterior (a := boardDecides .oneObjection) (b := ministerDecides) rfl (by decide) (fun h => h)
    (fun h => h) ha hb).2

/-- On the reading not taken nothing collides anywhere: the board decides its objection, the minister the other. -/
theorem no_collision_twoRemedies (o : Objection) : ¬ Collide (boardDecides .twoRemedies) ministerDecides o :=
  fun ⟨_, _, h⟩ => h ⟨true, true, .minister⟩ ⟨⟨rfl, fun h => Reading.noConfusion h⟩, rfl, rfl⟩

/-- Control: where the teacher accepts the commission's answer the minister decides nothing. -/
theorem no_collision_without_ministry (r : Reading) (o : Objection) (h : o.toMinistry = false) :
    ¬ Collide (boardDecides r) ministerDecides o :=
  fun ⟨_, ⟨hs, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hs.2.2.2)

/-- Control: a parent's objection is no objection to the grade by the person graded. -/
theorem no_collision_parent (r : Reading) (o : Objection) (h : o.by_ = .parent) :
    ¬ Collide (boardDecides r) ministerDecides o := by
  intro ⟨_, ⟨hs, _⟩, _⟩
  rcases hs.1 with h' | h'
  · exact Objector.noConfusion (h.symm.trans h')
  · exact Objector.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih1659
