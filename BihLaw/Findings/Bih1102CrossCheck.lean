import BihLaw.Defeasible

/-!
# BIH-1102, cross-check: transfer to another primary school as a pedagogical measure (Hercegovačko-neretvanski kanton)

Second formalization, written from the claim and the articles only (MH-1229).

**Texts.** The state law as in `corpus/` (Službeni glasnik BiH 18/03, no amending law). The cantonal law is an
unofficial consolidation; no gazette page was read. Its čl. 73 and 75 say the same in the second consolidation two
schools post (compared in MH-1229).

**Readings.**

* *'Pohađanje određene škole' (state čl. 12 st. 2)* is attendance of the school of the enrolment area in which the
  pupil lives (st. 1). The rule binds the canton's authorities and the schools too (čl. 1 st. 16), so a school
  may not order a pupil to attend a school the pupil is not allowed to attend.
* *The exemption* is only the one 'predviđen ovim zakonom': čl. 12 st. 3, by the competent ministry, on the parents'
  request. The Ministry's decision on an objection against the measure (cantonal čl. 75 st. 2) is not one: the
  parents then ask that the pupil stay (`conflict_after_objection`).
* *The other school* of čl. 73 st. 3 is 'najbliža druga osnovna škola'. It may serve the pupil's area too, or be
  private; then nothing collides (`no_collision_same_area`, `no_collision_private`).
-/

namespace BihLaw.Findings.Bih1102CrossCheck

/-- A pupil of a primary school in the canton and the nearest other primary school. -/
structure Situation where
  /-- the pupil is of the age of compulsory schooling (state čl. 12 st. 1, čl. 16; cantonal čl. 5 st. 2, čl. 56) -/
  compulsoryAge : Bool
  /-- the pupil's present school serves the enrolment area in which the pupil lives -/
  presentServesArea : Bool
  presentPrivate : Bool
  /-- the nearest other primary school serves that area -/
  otherServesArea : Bool
  otherPrivate : Bool
  /-- state čl. 12 st. 3: 'Na zahtjev roditelja djeteta' -/
  parentsAskedExemption : Bool
  /-- state čl. 12 st. 3: the competent ministry exempted the pupil from attending the particular school -/
  ministryExempted : Bool
  /-- state čl. 19 st. 2: educated in a special institution because of serious difficulties in development -/
  specialInstitution : Bool
  /-- cantonal čl. 75 st. 2 and 3: an objection to the Ministry is pending and delays the measure -/
  objectionPending : Bool
  /-- cantonal čl. 75 st. 2: the Ministry rejected the parents' objection -/
  objectionRejected : Bool

/-- The school the pupil attends after the school's decision. -/
inductive Conduct where
  | stays
  | movedToOther
  deriving DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o osnovnom odgoju i obrazovanju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22"
    article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03"
    article }

/-- Cantonal čl. 73 st. 2: the behaviour for which a measure is imposed. -/
def improperBehaviour : OpenTerm Situation :=
  { term := "neprimjereno odnosi prema učenju, učiteljima, si drugim djelatnicima škole, učenicima i školskoj imovini"
    source := cantonSource "čl. 73 st. 2"
    decidedBy := "the school organ that imposes pedagogical measures under the school's general act (čl. 74 st. 3), on appeal the school's second-instance organ, and for a transfer the Ministry on an objection (čl. 75)"
    why := "an evaluation of the pupil's behaviour, for which the law gives no measure" }

/-- Cantonal čl. 73 st. 2: 'Učeniku koji se neprimjereno odnosi prema učenju, učiteljima, si drugim djelatnicima
škole, učenicima i školskoj imovini izriču se pedagoške mjere: opomena, ukor, strogi ukor i premještaj u drugu
školu.' St. 3: 'Aktom o izrečenoj pedagoškoj mjeri premještaja u drugu školu obvezno se određuje najbliža druga
osnovna škola koja je dužna primiti učenika radi nastavka osnovnog školovanja.' The school chooses among four
measures, so the transfer is allowed, not required. The measure is carried out only when no objection is pending
(čl. 75 st. 3: 'Ulaganje prigovora odlaže izvršenje izrečene mjere'). -/
def transferMeasure : Norm Situation Conduct :=
  { source := cantonSource "čl. 73 st. 2"
    scope := improperBehaviour.Holds
    exceptions := [{ source := cantonSource "čl. 75 st. 3", holds := fun s => s.objectionPending = true }]
    deontic := .permission fun _ c => c = .movedToOther }

/-- State čl. 12 st. 1: 'Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
nastave upisuju se u školu u upisnom području u kojem su nastanjeni.' St. 2: 'Pohađanje određene škole je obavezno,
osim ako učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.'
The private school is part of the duty's content, since it depends on which school the pupil attends after the
decision. Exceptions: st. 3 ('Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima,
dijete izuzeti …') and čl. 19 st. 2 (special institutions). -/
def attendAreaSchool : Norm Situation Conduct :=
  { source := stateSource "čl. 12 st. 2"
    scope := fun s => s.compulsoryAge = true
    exceptions :=
      [{ source := stateSource "čl. 12 st. 3"
         holds := fun s => s.parentsAskedExemption = true ∧ s.ministryExempted = true },
       { source := stateSource "čl. 19 st. 2", holds := fun s => s.specialInstitution = true }]
    deontic := .duty fun s c =>
      match c with
      | .stays => s.presentServesArea = true ∨ s.presentPrivate = true
      | .movedToOther => s.otherServesArea = true ∨ s.otherPrivate = true }

/-- A pupil of compulsory age in the public school of the area where they live; the nearest other school is
public and serves another area; the parents asked for no exemption and none was granted. -/
def witness : Situation :=
  { compulsoryAge := true, presentServesArea := true, presentPrivate := false, otherServesArea := false
    otherPrivate := false, parentsAskedExemption := false, ministryExempted := false
    specialInstitution := false, objectionPending := false, objectionRejected := false }

/-- The parents objected to the measure and the Ministry rejected the objection. -/
def afterObjection : Situation := { witness with objectionRejected := true }

theorem unsettled :
    ¬ Settled transferMeasure attendAreaSchool ∧ ¬ Settled attendAreaSchool transferMeasure :=
  unsettled_of_order_ne (by decide) id id

theorem genuine_at (s : Situation) (h : improperBehaviour.Holds s) (hp : s.objectionPending = false)
    (ha : s.compulsoryAge = true) (he : ¬ (s.parentsAskedExemption = true ∧ s.ministryExempted = true))
    (hi : s.specialInstitution = false) (ho : s.otherServesArea = false) (hv : s.otherPrivate = false) :
    GenuineConflictAt transferMeasure attendAreaSchool s := by
  refine ⟨⟨⟨h, ?_⟩, ⟨ha, ?_⟩, .movedToOther, rfl, ?_⟩, unsettled⟩
  · intro e hm hh
    cases List.mem_singleton.1 hm
    exact Bool.noConfusion (hp.symm.trans hh)
  · intro e hm hh
    rcases List.mem_cons.1 hm with rfl | hm
    · exact he hh
    · cases List.mem_singleton.1 hm
      exact Bool.noConfusion (hi.symm.trans hh)
  · intro hd
    cases hd with
    | inl h' => exact Bool.noConfusion (ho.symm.trans h')
    | inr h' => exact Bool.noConfusion (hv.symm.trans h')

/-- If the school's organ finds that the pupil of `witness` behaves improperly, the cantonal law lets it move the
pupil to the nearest other school, which serves another area. The state law makes attendance of the school of the
pupil's own area compulsory, and nobody asked for or granted the exemption of čl. 12 st. 3. The laws are of two
legal orders and neither yields. -/
theorem conflict (h : Determined [improperBehaviour] witness) :
    GenuineConflict transferMeasure attendAreaSchool :=
  ⟨witness, genuine_at witness (h _ (List.mem_singleton.2 rfl)) rfl rfl (fun x => Bool.noConfusion x.1) rfl rfl rfl⟩

/-- The Ministry's rejection of the parents' objection changes nothing: it is no exemption on their request. -/
theorem conflict_after_objection (h : Determined [improperBehaviour] afterObjection) :
    GenuineConflictAt transferMeasure attendAreaSchool afterObjection :=
  genuine_at afterObjection (h _ (List.mem_singleton.2 rfl)) rfl rfl (fun x => Bool.noConfusion x.1) rfl rfl rfl

/-! ## Controls -/

theorem no_collision_of_lawful_move (s : Situation) (h : s.otherServesArea = true ∨ s.otherPrivate = true) :
    ¬ Collide transferMeasure attendAreaSchool s := by
  intro ⟨_, _, c, hc, hn⟩
  cases (show c = .movedToOther from hc)
  exact hn h

/-- Where the nearest other school serves the pupil's area too, nothing collides. -/
theorem no_collision_same_area :
    ¬ Collide transferMeasure attendAreaSchool { witness with otherServesArea := true } :=
  no_collision_of_lawful_move _ (Or.inl rfl)

/-- A private school is open to every pupil under state čl. 12 st. 2. -/
theorem no_collision_private :
    ¬ Collide transferMeasure attendAreaSchool { witness with otherPrivate := true } :=
  no_collision_of_lawful_move _ (Or.inr rfl)

/-- With an exemption granted on the parents' request the state duty is defeated. -/
theorem no_collision_exempted :
    ¬ Collide transferMeasure attendAreaSchool
      { witness with parentsAskedExemption := true, ministryExempted := true } :=
  not_collide_of_defeated_right ⟨_, (List.mem_cons_self _ _), rfl, rfl⟩

end BihLaw.Findings.Bih1102CrossCheck
