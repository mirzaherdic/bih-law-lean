import BihLaw.Defeasible

/-!
# BIH-3148, second formalization (MH-2395)

Written from the claim and the articles alone. Pravilnik 86/14 čl. 7 st. 2 says that an expulsion from before the
status was recognised does not affect the acquisition; čl. 16 st. 1 of the law keeps the condition of čl. 11 st. 1 tač. g,
that no such measure was imposed.
-/

namespace BihLaw.Findings.Bih3148CrossCheck

inductive Status where
  | stateless
  | refugee
  | otherForeigner
  deriving Repr, DecidableEq

/-- Zakon čl. 16 st. 1: 'Lice bez državljanstva i lice koje ima status izbjeglice'. -/
def Status.Cl16 : Status → Prop
  | .stateless | .refugee => True
  | .otherForeigner => False

/-- The measure imposed on the applicant by a competent body, if any. -/
inductive Measure where
  | none
  /-- 'mjera bezbjednosti protjerivanje stranca' (criminal law). -/
  | securityExpulsion
  /-- 'zaštitna mjera udaljavanje iz zemlje' (misdemeanour law); both articles name it. -/
  | protectiveRemoval
  /-- 'Рјешење о протјеривању странаца из земље' (the administrative measure). -/
  | expulsionRuling
  deriving Repr, DecidableEq

/-- Named in čl. 11 st. 1 tač. g of the law. -/
def Measure.InLaw : Measure → Prop
  | .securityExpulsion | .protectiveRemoval => True
  | _ => False

/-- Named in čl. 7 st. 2 of the rulebook. -/
def Measure.InRulebook : Measure → Prop
  | .protectiveRemoval | .expulsionRuling => True
  | _ => False

structure Situation where
  status : Status
  /-- Years of unbroken residence in RS in that status before the request (čl. 16 st. 1). -/
  yearsInStatus : Nat
  measure : Measure
  /-- It was issued before the refugee status, or the temporary stay on humanitarian grounds of a stateless person. -/
  beforeStatus : Bool
  measureInForce : Bool
  /-- Čl. 11 st. 1 tač. a, d, e, ž, j and k: the conditions other than g that čl. 16 st. 1 keeps. -/
  otherKeptMet : Bool
  /-- The procedure established a ground of čl. 11 st. 2 (security, public order, interests of BiH and RS). -/
  groundCl11St2 : Bool
  begunBeforeLaw : Bool
  deriving Repr, DecidableEq

/-- How the Ministry ends the procedure (zakon čl. 31 st. 1, pravilnik čl. 9 st. 3). -/
inductive Outcome where
  | acquires
  | refused
  | discontinued
  deriving Repr, DecidableEq

/-- Službeni glasnik RS 59/14 of 11 July 2014; čl. 46: in force on the eighth day after publication. -/
def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-- Službeni glasnik RS 86/14 of 29 September 2014; čl. 13: in force on the eighth day after publication. -/
def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем"
    gazette := "Službeni glasnik Republike Srpske 86/14", article := article }

/-- What the law asks of the person besides tač. g. -/
def RestMet (s : Situation) : Prop :=
  5 ≤ s.yearsInStatus ∧ s.otherKeptMet = true ∧ s.groundCl11St2 = false

/-- Pravilnik čl. 7 st. 2: "Рјешење о протјеривању странаца из земље или заштитна мјера удаљавања из земље изречена од
надлежног органа које је издато странцу из става 1. овог члана, прије признавања избјегличког статуса или привременог боравка
из хуманитарних разлога за лице без држављанства, неће утицати на његово стицање држављанства." St. 1: whoever applied under
čl. 16 of the law. If the rest is met, the person may acquire the citizenship in spite of the measure. -/
def noEffect : Norm Situation Outcome :=
  { source := rulebookSrc "čl. 7 st. 2"
    enacted := 20141007
    scope := fun s => s.status.Cl16 ∧ s.measure.InRulebook ∧ s.beforeStatus = true ∧ RestMet s
    deontic := .permission fun _ c => c = .acquires }

/-- Zakon čl. 43: procedures begun before the law entered into force end under whichever law favours the party. -/
def begunEarlier : Exception Situation :=
  { source := lawSrc "čl. 43", holds := fun s => s.begunBeforeLaw = true }

/-- Zakon čl. 11 st. 1 tač. g: "da mu nije izrečena mjera bezbjednosti protjerivanje stranca ili zaštitna mjera udaljavanje
iz zemlje od strane nadležnog organa …", which čl. 16 st. 1 does not waive (it waives tač. b, v, đ, z and i). As written it
asks that none was ever imposed. -/
def noMeasure : Norm Situation Outcome :=
  { source := lawSrc "čl. 11 st. 1 tač. g with čl. 16 st. 1"
    enacted := 20140719
    scope := fun s => s.status.Cl16
    exceptions := [begunEarlier]
    deontic := .duty fun s c => c = .acquires → RestMet s ∧ ¬ s.measure.InLaw }

/-- The narrower reading, as the state law writes it (Zakon o državljanstvu BiH čl. 9 st. 1 tač. d: 'i da je ova odluka još
uvijek na snazi'): only a measure still in force counts. -/
def noMeasureInForce : Norm Situation Outcome :=
  { noMeasure with
    deontic := .duty fun s c => c = .acquires → RestMet s ∧ ¬ (s.measure.InLaw ∧ s.measureInForce = true) }

/-- A refugee, six years in RS in that status, on whom removal from the country was imposed as a protective measure before
the status was recognised; it is still in force. -/
def witness : Situation :=
  { status := .refugee, yearsInStatus := 6, measure := .protectiveRemoval, beforeStatus := true, measureInForce := true
    otherKeptMet := true, groundCl11St2 := false, begunBeforeLaw := false }

theorem unsettled : ¬ Settled noEffect noMeasure ∧ ¬ Settled noMeasure noEffect :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem not_begunEarlier {s : Situation} (hb : s.begunBeforeLaw = false) :
    ∀ e ∈ noMeasure.exceptions, ¬ e.holds s := by
  intro e he
  simp only [noMeasure, List.mem_singleton] at he
  subst he
  simp [begunEarlier, hb]

theorem genuineAt (s : Situation) (ha : noEffect.scope s) (hm : s.measure.InLaw) (hb : s.begunBeforeLaw = false) :
    GenuineConflictAt noEffect noMeasure s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ha, ⟨ha.1, not_begunEarlier hb⟩, .acquires, rfl, fun h => (h rfl).2 hm⟩,
    unsettled⟩

theorem witness_scope : noEffect.scope witness := ⟨trivial, trivial, rfl, by decide, rfl, rfl⟩

/-- **BIH-3148.** Under the rulebook the removal does not stop the witness from acquiring citizenship; the law lets nobody
in that status acquire it on whom that measure was imposed. -/
theorem conflict : GenuineConflict noEffect noMeasure :=
  ⟨witness, genuineAt witness witness_scope trivial rfl⟩

/-- The same collision if only a measure still in force counts. -/
theorem conflict_if_only_in_force : GenuineConflict noEffect noMeasureInForce :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_scope, ⟨trivial, not_begunEarlier rfl⟩, .acquires, rfl,
    fun h => (h rfl).2 ⟨trivial, rfl⟩⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the administrative expulsion ruling is not among the measures tač. g names, so read by its words nothing
collides there. -/
theorem no_collision_for_expulsion_ruling (s : Situation) (h : s.measure = .expulsionRuling) :
    ¬ Collide noEffect noMeasure s := by
  intro ⟨ha, _, _, _, hn⟩
  exact hn fun _ => ⟨ha.1.2.2.2, by simp [h, Measure.InLaw]⟩

/-! ## Added after the comparison with the first module

The first module reads tač. g as reaching the administrative ruling too. That is the better reading: the rulebook čl. 2 has the
proof of tač. g obtained from the Service for Foreigners' Affairs, which issues those rulings (state Zakon o strancima čl. 105
st. 1 and 7). -/

/-- Tač. g read as reaching every measure that expels or removes the person. -/
def noMeasureAtAll : Norm Situation Outcome :=
  { noMeasure with deontic := .duty fun s c => c = .acquires → RestMet s ∧ s.measure = .none }

/-- The first module's witness: five years in the status, an expulsion ruling whose time has run out. -/
theorem conflict_expulsion_ruling : GenuineConflict noEffect noMeasureAtAll :=
  ⟨{ witness with yearsInStatus := 5, measure := .expulsionRuling, measureInForce := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, trivial, rfl, by decide, rfl, rfl⟩, ⟨trivial, not_begunEarlier rfl⟩,
      .acquires, rfl, fun h => Measure.noConfusion (h rfl).2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3148CrossCheck
