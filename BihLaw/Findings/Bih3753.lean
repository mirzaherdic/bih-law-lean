import BihLaw.Defeasible

/-!
# BIH-3753: administrative disputes decided without the public unless a party asks (FBiH Zakon o upravnim sporovima čl. 28) vs all court proceedings public (Ustav FBiH čl. IV.C.4 tač. 5)

Formalized in MH-2476.

* Law 9/05 čl. 28 st. 1: 'O upravnim sporovima sud rješava nejavno, po sudiji pojedincu ili na sjednici.' St. 2: if a party asks to attend the 'nejavno
  rješavanje' or asks for a public hearing, the court has to tell the parties the day, 'odnosno održati usmenu raspravu javno'. St. 3: they may ask 'samo u
  tužbi ili odgovoru na tužbu'.
* The law's other place for a hearing, čl. 33 st. 3: where the court establishes the facts itself, it does so 'po pravilu, na raspravi'.
* Constitution čl. IV.C.4 tač. 5: 'Svi sudski postupci javni su, ukoliko, za određene izuzetne situacije, zakonom nije drugačije utvrđeno. Sve presude javno se
  objavljuju.'

**What 'javni su' asks** (`Reading`).
* `openToPublic`, taken: the proceedings are open to the public. The sentence takes in every proceeding ('svi sudski postupci'), and the law uses the opposite word
  of its own way of deciding ('nejavno'), also where the parties attend.
* `openOnRequest`: a party's right to ask for a public hearing is enough. Then nothing collides (`no_conflict_if_request_is_enough`). Against it: publicity is there
  for everyone, and nobody but a party can ask.
BIH-3551 was rejected because 'Sud će voditi javne rasprave' names no proceeding that needs a hearing. This sentence names all.

**The reservation for laws** covers 'određene izuzetne situacije' only. It is an exception, not a clause by which the Constitution gives way to any law; read as such a
clause it would settle the pair (`settled_if_any_law_suffices`). Whether an ordinary administrative dispute is such a situation is left as an open term. The law
names no situation: it closes the whole branch and makes the public hearing the case that has to be asked for.

Left out: extraordinary review (čl. 45, 'po pravilu, u nejavnoj sjednici') and reopening (čl. 51), which have rules of their own.
-/

namespace BihLaw.Findings.Bih3753

/-- A provision of the law. Text: the register of the Government of the Federation, not a gazette page. -/
def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o upravnim sporovima",
    gazette := "Službene novine Federacije BiH 9/05",
    article }

/-- A provision of the Constitution. Text: the unofficial consolidation of the House of Representatives. -/
def constitution (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- An administrative dispute before a court of the Federation, decided on the claim. -/
structure Dispute where
  /-- a party asked for a public hearing in the claim or in the answer to it (čl. 28 st. 2, 3) -/
  hearingRequested : Bool
  /-- the court establishes the facts itself (čl. 33 st. 3) -/
  courtFindsFacts : Bool
  deriving Repr, DecidableEq

/-- How the court decides. -/
inductive Way where
  /-- after a hearing held in public -/
  | publicHearing
  /-- 'nejavno', by a single judge or at a session; `partiesAttend`: a party that asked to attend does -/
  | closed (partiesAttend : Bool)
  deriving Repr, DecidableEq

/-- 'za određene izuzetne situacije' -/
def exceptional : OpenTerm Dispute :=
  { term := "za određene izuzetne situacije"
    source := constitution "čl. IV.C.4 tač. 5"
    decidedBy := "the Constitutional Court of the Federation, on a review of the law or a question of the court hearing the dispute (čl. IV.C.10)"
    why := "the Constitution does not say what makes a situation exceptional, and the law names none" }

/-- Law čl. 28 st. 1 with st. 2 and 3 (quoted above). Conditions encoded: no party asked for a public hearing in time, and the court does not establish the facts itself
(čl. 33 st. 3). Allowed: to decide without the public. St. 1 is worded as a rule for the court ('rješava nejavno'); what it orders it also allows, and no more is used. -/
def closedAsRule : Norm Dispute Way :=
  { source := law "čl. 28 st. 1–3", enacted := 20050224
    scope := fun s => s.hearingRequested = false ∧ s.courtFindsFacts = false
    deontic := .permission fun _ w => ∃ attend, w = .closed attend }

inductive Reading where
  | openToPublic
  | openOnRequest
  deriving Repr, DecidableEq

/-- Constitution čl. IV.C.4 tač. 5, first sentence (quoted above). Conditions: none ('svi sudski postupci'). Exception: the exceptional situations for which a law
provides otherwise; the law does provide otherwise here, so what is left to ask is whether the situation is one. -/
def publicProceedings (r : Reading) : Norm Dispute Way :=
  { source := constitution "čl. IV.C.4 tač. 5"
    scope := fun _ => True
    exceptions := [{ source := constitution "čl. IV.C.4 tač. 5", holds := exceptional.Holds }]
    deontic := .duty fun s w => match r with
      | .openToPublic => w = .publicHearing
      | .openOnRequest => s.hearingRequested = true → w = .publicHearing }

/-- A pensioner sues over the refusal of a benefit. Neither side asks for a hearing, and the facts are not in dispute. -/
def ordinary : Dispute := { hearingRequested := false, courtFindsFacts := false }

theorem collide (h : ¬ exceptional.Holds ordinary) : Collide closedAsRule (publicProceedings .openToPublic) ordinary := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨trivial, ?_⟩, .closed false, ⟨false, rfl⟩, fun hc => Way.noConfusion hc⟩
  intro e he
  cases he with
  | head => exact h
  | tail _ h' => cases h'

/-- Witness: the pensioner's dispute. Čl. 28 applies because nobody asked for a hearing: the court may decide it without the public. Čl. IV.C.4 tač. 5 applies because it is
a court proceeding, and, by hypothesis, no exceptional situation: it has to be public. The Constitution is of higher rank, which does not settle the pair. -/
theorem conflict (h : ¬ exceptional.Holds ordinary) : GenuineConflict closedAsRule (publicProceedings .openToPublic) :=
  ⟨ordinary, collide h, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails (h : ¬ exceptional.Holds ordinary) :
    Prevails (publicProceedings .openToPublic) closedAsRule ordinary :=
  (superior_beats_posterior (a := publicProceedings .openToPublic) (b := closedAsRule) rfl (by decide) (fun h => h) (fun h => h)
    (collide h).2.1 (collide h).1).2

/-- Control: in a situation determined to be exceptional nothing collides. -/
theorem no_collision_if_exceptional (r : Reading) (s : Dispute) (h : exceptional.Holds s) :
    ¬ Collide closedAsRule (publicProceedings r) s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- Control, the reading not taken: if a party's right to ask is enough, nothing collides. -/
theorem no_conflict_if_request_is_enough : ¬ GenuineConflict closedAsRule (publicProceedings .openOnRequest) := by
  rintro ⟨s, ⟨hl, _, _, _, hn⟩, _⟩
  exact hn fun hr => Bool.noConfusion (hl.1.1.symm.trans hr)

/-- Control: if the Constitution gave way to whatever a law provides, the pair would be settled for the law. -/
theorem settled_if_any_law_suffices :
    Settled closedAsRule { publicProceedings .openToPublic with yields := fun src => src.rank = .law } := by
  refine ⟨⟨.express, rfl, .inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion hp.2.1
  | posterior => exact Rank.noConfusion hp.2.1
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Findings.Bih3753
