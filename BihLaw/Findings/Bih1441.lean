import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1441 (rejected): transfer without the civil servant's consent, at most six months (BPK Zakon o državnoj službi čl. 30 st. 2) and without a stated limit (čl. 30 st. 4)

Закон о државној служби у Босанско-подрињском кантону Горажде (Službene novine Bosansko-podrinjskog kantona Goražde 3/18, 6/20,
5/24, the amendments applied in `corpus/`). Formalized in MH-1032.

* Čl. 30 st. 1: 'Државни службеник се може премјестити на друго слично радно мјесто у истом органу државне службе, односно у други орган
  државне службе истог нивоа власти на основу споразума између руководиоца органа државне службе уз сагласност државног службеника.'
* Čl. 30 st. 2: 'Премјештај државног службеника из става (1) овог члана у изузетним случајевима може се извршити и без његове
  сагласности, ако постоји потреба службе, а најдуже до 6 мјесеци.'
* Čl. 30 st. 3: 'Под сличним радним мјестом подразумијева се радно мјесто исте стручне спреме …, за које државни службеник испуњава опште
  и посебне услове …'
* Čl. 30 st. 4: 'Премјештај се може извршити са или без сагласности државног службеника који се премјешта са једног радног мјеста на
  друго радно мјесто исте или непосредно више позиције радног мјеста које је упражњено …, а у оквиру радних мјеста прописаних у члану 10.
  став (1) тачке од б) до i) овог Закона, ако постоји потреба службе, према оцјени руководиоца органа државне службе.'
* Čl. 30 st. 5: 'Рјешење о премјештају из става (4) овог члана доноси руководилац органа државне службе, …'

**The article's reading: two transfers.** St. 2 limits 'премјештај … из става (1)', the transfer made on an agreement, to a similar post,
which need not be vacant. St. 4 is a transfer of its own: to a post that is vacant, on the head's assessment of a service need, by the
head's own decision, which st. 5 calls the 'рјешење о премјештају из става (4)'. The article cites the two by number, and the six months
stand only with the first. So a transfer under st. 4 honours st. 2 however long it lasts (`not_genuine`). St. 2 keeps its use: a
post whose holder is away, or an exchange, where the need passes. St. 4 fills a vacancy (čl. 29), which does not.

**If the limit of st. 2 followed the transfer into st. 4**, st. 4, which is silent on duration, would be read with it and again
nothing would collide (`not_genuine_if_limit_carried_over`).

**The reading the candidate needed.** The limit governs every move without consent to a similar post, and st. 4 allows such a move for
good. Then the two collide (`collide_if_limit_general`), but the limb of st. 4 on similar posts covers only vacant ones within the range
and for a service need: it is the special rule (`settled_if_limit_general`). 'У изузетним случајевима' and the service need of st. 2 are
encoded as what st. 2 asks of a move without consent, not as conditions for it to govern: st. 2 does not leave unexceptional moves free.
-/

namespace BihLaw.Findings.Bih1441

open BihLaw

/-- A post and a civil servant who refuses to be moved to it. That the consent is missing is common to both norms. -/
structure Move where
  /-- čl. 30 st. 3: the same level of education, and the civil servant meets the conditions -/
  similar : Bool
  /-- the same or the immediately higher position (st. 4) -/
  sameOrNext : Bool
  /-- in the same body, or in another of the same level of government (st. 1, 4) -/
  sameGovernment : Bool
  vacant : Bool
  /-- both posts are among those of čl. 10 st. 1 tač. б to и -/
  inRange : Bool

/-- Which transfer of čl. 30 is made. -/
inductive Basis where
  /-- st. 1 and 2: on an agreement, to a similar post -/
  | agreement
  /-- st. 4 and 5: by the head's decision, to a vacant post -/
  | decision
  deriving DecidableEq

/-- What the head does. -/
structure Transfer where
  basis : Basis
  /-- the case is one the head may treat as exceptional, with a service need (st. 2) -/
  exceptional : Bool
  /-- it lasts more than six months -/
  overSixMonths : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о државној служби у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/18, 6/20, 5/24", article }

/-- 'ако постоји потреба службе, према оцјени руководиоца органа државне службе'. -/
def serviceNeed : OpenTerm Move :=
  { term := "ако постоји потреба службе", source := src "čl. 30 st. 4",
    decidedBy := "the head of the civil service body",
    why := "the article leaves it to the head's assessment and gives no criteria" }

/-- The conditions of čl. 30 st. 4 (quoted above). -/
def vacancyCase (m : Move) : Prop :=
  m.sameOrNext = true ∧ m.sameGovernment = true ∧ m.vacant = true ∧ m.inRange = true ∧ serviceNeed.Holds m

/-- Čl. 30 st. 4. Allowed: the transfer by the head's decision, of any length. -/
def mayTransfer : Norm Move Transfer :=
  { source := src "čl. 30 st. 4",
    scope := vacancyCase,
    deontic := .permission fun _ t => t.basis = .decision }

/-- Čl. 30 st. 2 with st. 1 and 3 (quoted above), on the article's reading. Compliant: a transfer 'из става (1)' without consent is
made only in an exceptional case and for at most six months. -/
def limitOfAgreed : Norm Move Transfer :=
  { source := src "čl. 30 st. 2",
    scope := fun m => m.similar = true ∧ m.sameGovernment = true,
    deontic := .duty fun _ t => t.basis = .agreement → t.exceptional = true ∧ t.overSixMonths = false }

theorem not_collide (m : Move) : ¬ Collide mayTransfer limitOfAgreed m := by
  intro ⟨_, _, t, hp, hn⟩
  apply hn
  intro h
  have hp' : t.basis = .decision := hp
  rw [hp'] at h
  exact Basis.noConfusion h

theorem not_genuine : ¬ GenuineConflict mayTransfer limitOfAgreed :=
  fun ⟨m, h⟩ => not_collide m h.1

/-- The limit read as governing every move without consent to a similar post, whatever the basis. -/
def limitOfAll : Norm Move Transfer :=
  { limitOfAgreed with deontic := .duty fun _ t => t.exceptional = true ∧ t.overSixMonths = false }

/-- St. 4 read with the limit of st. 2 carried over into it. -/
def mayTransferWithinLimit : Norm Move Transfer :=
  { mayTransfer with
    deontic := .permission fun _ t => t.basis = .decision ∧ t.exceptional = true ∧ t.overSixMonths = false }

theorem not_genuine_if_limit_carried_over : ¬ GenuineConflict mayTransferWithinLimit limitOfAll :=
  fun ⟨_, h⟩ => h.1.2.2.elim fun _ ht => ht.2 ht.1.2

/-- The limb of st. 4 that meets st. 2: a vacant post that is also similar. -/
def mayTransferSimilar : Norm Move Transfer :=
  { mayTransfer with scope := fun m => m.similar = true ∧ vacancyCase m }

/-- On the candidate's reading they collide wherever the head finds a service need. -/
theorem collide_if_limit_general (m : Move) (h : mayTransferSimilar.scope m) :
    Collide mayTransferSimilar limitOfAll m := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.2.1⟩,
    ⟨.decision, true, true⟩, rfl, ?_⟩
  intro hc
  exact Bool.noConfusion hc.2

/-- And st. 4 is the special rule: a similar post that is not vacant is a case of st. 2 only. -/
theorem settled_if_limit_general : Settled mayTransferSimilar limitOfAll := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro m h
    exact ⟨h.1, h.2.2.1⟩
  · refine ⟨⟨true, true, true, false, true⟩, ⟨rfl, rfl⟩, ?_⟩
    intro h
    exact Bool.noConfusion h.2.2.2.1

theorem not_genuine_if_limit_general : ¬ GenuineConflict mayTransferSimilar limitOfAll :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_if_limit_general) h

end BihLaw.Findings.Bih1441
