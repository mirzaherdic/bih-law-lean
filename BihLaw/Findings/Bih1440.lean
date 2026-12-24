import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1440 (rejected): moving a civil servant one post up by transfer (BPK Zakon o državnoj službi čl. 30 st. 4) and promotion by internal advertisement (čl. 43 st. 2)

Закон о државној служби у Босанско-подрињском кантону Горажде (Službene novine Bosansko-podrinjskog kantona Goražde 3/18, 6/20,
5/24, the amendments applied in `corpus/`). Formalized in MH-1032. The counterpart in Kanton Sarajevo is BIH-0935, rejected on
the same ground.

* Čl. 29: 'Попуна упражњеног радног мјеста … врши се на начин утврђен у члановима од 30. до 34. овог Закона, за који се, у зависности
  од конкретне потребе и ситуације, одлучи руководилац органа државне службе.'
* Čl. 30 st. 4: 'Премјештај се може извршити са или без сагласности државног службеника који се премјешта са једног радног мјеста на
  друго радно мјесто исте или непосредно више позиције радног мјеста које је упражњено у органу државне службе, односно у другом органу
  државне службе истог нивоа власти, а у оквиру радних мјеста прописаних у члану 10. став (1) тачке од б) до i) овог Закона, ако постоји
  потреба службе, према оцјени руководиоца органа државне службе.'
* Čl. 43 st. 1: 'Руководилац органа државне службе може вршити унапређење државног службеника у органу којим руководи на више радно
  мјесто, у оквиру радних мјеста из члана 10. став (1) тачке од б) до и) овог Закона, а врши се када постоји упражњено радно мјесто.'
* Čl. 43 st. 2: 'Унапређење се врши путем интерног огласа, који траје најмање седам дана од дана објављивања, …'

**The act's reading: two instruments.** Čl. 43 st. 2 says how an 'унапређење' is made, not how every higher post is filled. The act
keeps the two apart: čl. 41 st. 6 names both side by side ('приликом унапређења и интерних премјештаја'), each has its own decision
(čl. 30 st. 5, čl. 43 st. 5) and its own limits (čl. 30 st. 4 service need, st. 7 once a year; čl. 42 a positive grade), and čl. 29
leaves the choice among the ways of čl. 30 to 34 to the head. Čl. 30 st. 4 names the immediately higher position in terms. So a
transfer upwards honours čl. 43 st. 2, and the norms never collide (`not_genuine`).

**The other reading.** If every move to a higher vacant post of the body were an 'унапређење', the two would collide
(`collide_if_every_rise_is_promotion`). But the limb of čl. 30 st. 4 on the higher post in the same body then covers a part of what
čl. 43 covers and would have no application if čl. 43 prevailed: it is the special rule (`settled_if_every_rise_is_promotion`).
-/

namespace BihLaw.Findings.Bih1440

open BihLaw

/-- Where the vacant post stands against the civil servant's present one. -/
inductive Level where
  | lower | equal
  /-- higher by `extra + 1` steps; 0 is 'непосредно више' -/
  | higher (extra : Nat)
  deriving DecidableEq

/-- A vacant post and a civil servant who might be moved to it. -/
structure Vacancy where
  level : Level
  /-- the post is in the body the civil servant works in -/
  sameBody : Bool
  /-- in another body of the same level of government -/
  sameGovernment : Bool
  /-- both posts are among those of čl. 10 st. 1 tač. б to и -/
  inRange : Bool

inductive Instrument where
  | transfer | promotion
  deriving DecidableEq

/-- What the head does. -/
structure Filling where
  instrument : Instrument
  /-- an internal advertisement of at least seven days was held on the notice board -/
  internalAd : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о државној служби у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/18, 6/20, 5/24", article }

/-- 'ако постоји потреба службе, према оцјени руководиоца органа државне службе'. -/
def serviceNeed : OpenTerm Vacancy :=
  { term := "ако постоји потреба службе", source := src "čl. 30 st. 4",
    decidedBy := "the head of the civil service body",
    why := "the article leaves it to the head's assessment and gives no criteria" }

/-- Čl. 30 st. 4 (quoted above). Conditions encoded: the post is equal or one step higher; it is vacant in the body or in another
body of the same level of government; within the range of posts; there is a service need. Allowed: a transfer, with or without an
advertisement. -/
def mayTransfer : Norm Vacancy Filling :=
  { source := src "čl. 30 st. 4",
    scope := fun v => (v.level = .equal ∨ v.level = .higher 0) ∧
      (v.sameBody = true ∨ v.sameGovernment = true) ∧ v.inRange = true ∧ serviceNeed.Holds v,
    deontic := .permission fun _ f => f.instrument = .transfer }

/-- The conditions of čl. 43 st. 1: a higher vacant post in the body, within the range. -/
def rise (v : Vacancy) : Prop := (∃ n, v.level = .higher n) ∧ v.sameBody = true ∧ v.inRange = true

/-- Čl. 43 st. 2 with st. 1 (quoted above), on the act's reading. Compliant: a promotion is made through an internal advertisement. -/
def promotionByAd : Norm Vacancy Filling :=
  { source := src "čl. 43 st. 2",
    scope := rise,
    deontic := .duty fun _ f => f.instrument = .promotion → f.internalAd = true }

/-- The two norms collide in no situation: čl. 30 st. 4 allows a transfer, čl. 43 st. 2 asks an advertisement of promotions. -/
theorem not_collide (v : Vacancy) : ¬ Collide mayTransfer promotionByAd v := by
  intro ⟨_, _, f, hp, hn⟩
  apply hn
  intro h
  have hp' : f.instrument = .transfer := hp
  rw [hp'] at h
  exact Instrument.noConfusion h

theorem not_genuine : ¬ GenuineConflict mayTransfer promotionByAd :=
  fun ⟨v, h⟩ => not_collide v h.1

/-- The other reading: every move to a higher vacant post of the body is a promotion and needs the advertisement. -/
def everyRiseByAd : Norm Vacancy Filling :=
  { promotionByAd with deontic := .duty fun _ f => f.internalAd = true }

/-- The limb of čl. 30 st. 4 that meets čl. 43: the immediately higher post in the same body. -/
def mayTransferUp : Norm Vacancy Filling :=
  { mayTransfer with
    scope := fun v => v.level = .higher 0 ∧ v.sameBody = true ∧ v.inRange = true ∧ serviceNeed.Holds v }

/-- On that reading they collide wherever the head finds a service need. -/
theorem collide_if_every_rise_is_promotion (v : Vacancy) (h : mayTransferUp.scope v) :
    Collide mayTransferUp everyRiseByAd v := by
  refine ⟨Norm.applies_of_no_exceptions rfl h,
    Norm.applies_of_no_exceptions rfl ⟨⟨0, h.1⟩, h.2.1, h.2.2.1⟩, ⟨.transfer, false⟩, rfl, ?_⟩
  intro hc
  exact Bool.noConfusion hc

/-- And the transfer rule is the special one: every case of it is a case of čl. 43, and a post two steps up is not a case of it. -/
theorem settled_if_every_rise_is_promotion : Settled mayTransferUp everyRiseByAd := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro v h
    exact ⟨⟨0, h.1⟩, h.2.1, h.2.2.1⟩
  · refine ⟨⟨.higher 1, true, true, true⟩, ⟨⟨1, rfl⟩, rfl, rfl⟩, ?_⟩
    intro h
    exact absurd h.1 (by decide)

theorem not_genuine_if_every_rise_is_promotion : ¬ GenuineConflict mayTransferUp everyRiseByAd :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_if_every_rise_is_promotion) h

end BihLaw.Findings.Bih1440
