import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1403 (rejected): moving a civil servant to a higher vacant post by transfer (TK Zakon o državnoj službi čl. 33 st. 3) and promotion by internal advertisement (čl. 46 st. 2)

Закон о државној служби у Тузланском кантону (Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst). Formalized in
MH-1018. The counterpart in Kanton Sarajevo is BIH-0935, rejected on the same ground.

* Čl. 33 st. 1: "Државни службеник се може премјестити на друго слично радно мјесто у истом органу државне службе, …"
* Čl. 33 st. 2: "Под сличним радним мјестом подразумијева се радно мјесто исте стручне спреме у оквиру органа државне службе,
  за које државни службеник испуњава опште и посебне услове, прописане правилником о унутрашњој организацији."
* Čl. 33 st. 3: "Премјештај се може извршити са или без сагласности државног службеника који се премјешта с једног радног
  мјеста на друго радно мјесто у истом, односно у другом органу државне службе истог нивоа власти, а у оквиру радних мјеста
  прописаних у члану 10. став (1) тачке б) до к) овог закона, ако постоји потреба службе, према оцјени руководиоца …"
* Čl. 46 st. 1: "Руководилац органа државне службе може вршити унапређење државног службеника у органу државне службе којим
  руководи на више радно мјесто, у оквиру радних мјеста из члана 10. став (1) тачке б) до к) овог закона, а врши се када
  постоји упражњено радно мјесто."
* Čl. 46 st. 2: "Унапређење се врши путем интерног огласа, који траје најмање седам дана …"

**The act's reading: two instruments.** Čl. 46 st. 2 says how an 'унапређење' is made, not how every higher post is filled. The
act keeps the two apart: čl. 44 st. 6 names both side by side ("приликом унапређења и интерних премјештаја"), each has its own
decision (čl. 33 st. 4, čl. 46 st. 6) and its own limits (čl. 33 st. 3 service need, st. 6 once a year; čl. 45 a positive
grade), and čl. 32 leaves the way of filling a vacancy to the head. What čl. 33 allows is a transfer; the advertisement is asked
of promotions; so they never collide (`not_genuine`).

**'Слично радно мјесто'.** Unlike the Sarajevo law, čl. 33 does not say that a transfer may go a step up. Whether 'similar' lets
a higher post in is left open here as a parameter (`higherIsSimilar`), and `not_genuine` holds either way. If it does not, the
norms do not even share a situation (`apart_if_similar_excludes_higher`).

**What the candidate needed.** Both that a higher post is 'similar' and that every move to a higher post of the body is a
promotion. Only then do they collide (`collide_if_every_rise_is_promotion`). The two assumptions pull against each other: the
second gives upward moves to čl. 46 alone, which leaves no reason to read them into 'similar'.
-/

namespace BihLaw.Findings.Bih1403

open BihLaw

/-- A vacant post and a civil servant who might be moved to it. -/
structure Vacancy where
  /-- higher than the civil servant's present post -/
  higher : Bool
  /-- čl. 33 st. 2: it asks for the same level of education -/
  sameEducation : Bool
  /-- čl. 33 st. 2, 46 st. 3: the civil servant meets the general and special conditions -/
  meetsConditions : Bool
  /-- in the body the civil servant works in -/
  sameBody : Bool
  /-- in another body of the same level of government -/
  sameGovernment : Bool
  /-- both posts are among those of čl. 10 st. 1 tač. б to к -/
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
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article }

/-- "ако постоји потреба службе, према оцјени руководиоца органа државне службе". -/
def serviceNeed : OpenTerm Vacancy :=
  { term := "ако постоји потреба службе", source := src "čl. 33 st. 3",
    decidedBy := "the head of the civil service body",
    why := "the article leaves it to the head's assessment and gives no criteria" }

/-- 'Слично радно мјесто' (čl. 33 st. 2); `higherIsSimilar`: whether a higher post can be one. -/
def similar (higherIsSimilar : Bool) (v : Vacancy) : Prop :=
  v.sameEducation = true ∧ v.meetsConditions = true ∧ (v.higher = true → higherIsSimilar = true)

/-- Čl. 33 st. 3 with st. 1, 2 (quoted above). Conditions: a similar post, in the body or in another of the same level of
government, within the range, and a service need. Allowed: a transfer, with or without an advertisement. -/
def mayTransfer (higherIsSimilar : Bool) : Norm Vacancy Filling :=
  { source := src "čl. 33 st. 3",
    scope := fun v => similar higherIsSimilar v ∧ (v.sameBody = true ∨ v.sameGovernment = true) ∧ v.inRange = true ∧
      serviceNeed.Holds v,
    deontic := .permission fun _ f => f.instrument = .transfer }

/-- Čl. 46 st. 2 with st. 1 (quoted above). Conditions: a higher vacant post in the body, within the range. Compliant: a
promotion is made through an internal advertisement. -/
def promotionByAd : Norm Vacancy Filling :=
  { source := src "čl. 46 st. 2",
    scope := fun v => v.higher = true ∧ v.sameBody = true ∧ v.inRange = true,
    deontic := .duty fun _ f => f.instrument = .promotion → f.internalAd = true }

theorem not_collide (b : Bool) (v : Vacancy) : ¬ Collide (mayTransfer b) promotionByAd v := by
  intro ⟨_, _, f, hp, hn⟩
  apply hn
  intro h
  have hp' : f.instrument = .transfer := hp
  rw [hp'] at h
  exact Instrument.noConfusion h

/-- Whatever 'similar' means, a transfer and the advertisement of promotions do not collide. -/
theorem not_genuine (b : Bool) : ¬ GenuineConflict (mayTransfer b) promotionByAd :=
  fun ⟨v, h⟩ => not_collide b v h.1

/-- The other reading: every move to a higher vacant post of the body is a promotion and needs the advertisement. -/
def everyRiseByAd : Norm Vacancy Filling :=
  { promotionByAd with deontic := .duty fun _ f => f.internalAd = true }

/-- If a higher post is no similar one, the two share no situation, on this reading too. -/
theorem apart_if_similar_excludes_higher (v : Vacancy) : ¬ Collide (mayTransfer false) everyRiseByAd v :=
  fun h => Bool.noConfusion (h.1.1.1.2.2 h.2.1.1.1)

/-- If a higher post is a similar one *and* every rise is a promotion, they collide wherever the head finds a service need. -/
theorem collide_if_every_rise_is_promotion (v : Vacancy) (ht : (mayTransfer true).scope v)
    (hr : everyRiseByAd.scope v) : Collide (mayTransfer true) everyRiseByAd v :=
  ⟨Norm.applies_of_no_exceptions rfl ht, Norm.applies_of_no_exceptions rfl hr, ⟨.transfer, false⟩, rfl,
    fun hc => Bool.noConfusion hc⟩

end BihLaw.Findings.Bih1403
