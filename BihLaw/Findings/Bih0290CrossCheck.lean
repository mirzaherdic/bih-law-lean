import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0290, cross-check (MH-546)

Second formalization, written without reading `BihLaw.Findings.Bih0290` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
18/03):

* čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
  šest godina života …".
* čl. 16 st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s
  drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka
  obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta." Read with st. 2: a start one year
  earlier or later than st. 2 is lawful only as such an allowance, so a change made by anyone else, or
  without the parents' initiative or consent, is not.
* čl. 1 st. 16: "Organi vlasti nadležni za organiziranje obrazovnog sistema u … Republici Srpskoj … (u
  daljem tekstu: nadležne obrazovne vlasti)", and the institutions registered for primary education "(u
  daljem tekstu: škole)", must apply the law's norms. A school, or a body of a school, is not a
  "nadležna obrazovna vlast": the article names the two apart.

**RS law.** Zakon o osnovnom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 81/22, 59/26):

* čl. 68 st. 8: "U prvi razred se mogu upisati i djeca mlađa od šest godina ili se može odgoditi upis,
  ukoliko komisija za upis djece u prvi razred procijeni da je to u najboljem interesu djeteta." No word
  on the parents (st. 7, by contrast, needs "zahtjev roditelja").
* čl. 68 st. 10: "Raniji upis, kao i odgoda upisa mogu biti najduže za jednu školsku godinu."
* čl. 68 st. 11, 12: "Komisiju za upis djece u prvi razred imenuje direktor škole"; it is made of the
  school's "stručni saradnici" and a class teacher.
* čl. 68 st. 6: children who turn six by 31 August are enrolled (`due`); st. 7: on the parents' request,
  children who turn six by the end of the year, if the commission finds them ready.

**The conduct.** A change of the start year (none, one year earlier, one year deferred) and the body that
makes it.

**Open words.** "u najboljem interesu djeteta" is not an `OpenTerm` here. In the RS permission the condition
is the commission's assessment ("komisija … procijeni"), an act of a named body, so the witness is the case
where the commission has made that assessment; the claim is that the RS law lets it act on it. In the state
duty, best interest and the consultations are further conditions of a lawful change; they are left out of
`compliant`, which only makes the state duty allow more, and so can only weaken the conflict.
-/

namespace BihLaw.Findings.Bih0290CrossCheck

open BihLaw

/-- A change of the start of compulsory education, at most one year (RS čl. 68 st. 10, Okvirni zakon čl. 16
st. 4 "jednu godinu"). -/
inductive Change where
  | none
  | earlier
  | deferred
  deriving Repr, DecidableEq

/-- The body that decides the change. -/
inductive Body where
  /-- the competent education authorities (Okvirni zakon čl. 1 st. 16), e.g. the RS Ministry -/
  | educationAuthority
  /-- the school's commission for enrolment in the first grade (RS čl. 68 st. 11) -/
  | enrolmentCommission
  deriving Repr, DecidableEq

/-- A child due to begin primary education, `year` being the calendar year in which it turns six. -/
structure Situation where
  /-- the child's education is organised by competent education authorities and schools in BiH (čl. 1
  st. 16, čl. 16 st. 1) -/
  inBiH : Bool
  /-- the child belongs to the enrolment area of an RS primary school (čl. 3 t. 12) -/
  rsEnrolmentArea : Bool
  month : Nat
  day : Nat
  /-- the parents took the initiative for, or consented to, the change (Okvirni zakon čl. 16 st. 4) -/
  parentsInitiativeOrConsent : Bool
  /-- the RS enrolment commission assessed the change to be in the child's best interest (čl. 68 st. 8) -/
  commissionAssessed : Bool
  deriving Repr, DecidableEq

structure Conduct where
  change : Change
  by_ : Body
  deriving Repr, DecidableEq

/-- RS čl. 68 st. 6: the child turns six on or before 31 August of the year. -/
def Situation.due (s : Situation) : Prop := s.month < 8 ∨ (s.month = 8 ∧ s.day ≤ 31)

instance (s : Situation) : Decidable s.due :=
  inferInstanceAs (Decidable (s.month < 8 ∨ (s.month = 8 ∧ s.day ≤ 31)))

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def zovo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o osnovnom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 81/22, 59/26", article }

/-- Okvirni zakon čl. 16 st. 2 with st. 4: the start is the st. 2 year, unless the competent education
authorities allow one year earlier or later on the parents' initiative or with their consent. Condition: a
child in BiH. -/
def stateChange : Norm Situation Conduct :=
  { source := ozoso "čl. 16 st. 4",
    scope := fun s => s.inBiH = true,
    deontic := .duty fun s c => c.change = .none ∨
      (c.by_ = .educationAuthority ∧ s.parentsInitiativeOrConsent = true) }

/-- RS čl. 68 st. 8, with st. 10 and 11: the enrolment commission appointed by the school's director may
enrol a child younger than six or defer the enrolment of a child due, by one school year, "ukoliko komisija
… procijeni da je to u najboljem interesu djeteta". Conditions: a child of an RS school's enrolment area,
the commission's assessment. -/
def rsCommission : Norm Situation Conduct :=
  { source := zovo "čl. 68 st. 8",
    scope := fun s => s.rsEnrolmentArea = true ∧ s.commissionAssessed = true,
    deontic := .permission fun s c => c.by_ = .enrolmentCommission ∧
      ((c.change = .deferred ∧ s.due) ∨ (c.change = .earlier ∧ ¬ s.due)) }

/-- The witness: a child of an RS school's enrolment area who turns six on 10 February (six by 1 April, so
due in that year under both laws); the commission assesses a deferral to be in its best interest; the
parents neither asked for nor agreed to it. -/
def witness : Situation :=
  { inBiH := true, rsEnrolmentArea := true, month := 2, day := 10,
    parentsInitiativeOrConsent := false, commissionAssessed := true }

/-- The commission's deferral. -/
def deferral : Conduct := { change := .deferred, by_ := .enrolmentCommission }

theorem clash : Deontic.Clash rsCommission.deontic stateChange.deontic witness := by
  refine ⟨deferral, ⟨rfl, Or.inl ⟨rfl, by decide⟩⟩, ?_⟩
  intro h
  rcases h with h | ⟨h, _⟩
  · cases h
  · cases h

/-- A child due in its sixth year whose enrolment the RS school commission defers, without the parents:
the RS law allows it, the Okvirni zakon allows a deferral only by the competent education authorities on
the parents' initiative or with their consent. Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict rsCommission stateChange :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The parents' consent does not remove the clash: the commission is not a competent education
authority. -/
theorem clash_with_consent :
    Deontic.Clash rsCommission.deontic stateChange.deontic { witness with parentsInitiativeOrConsent := true } := by
  refine ⟨deferral, ⟨rfl, Or.inl ⟨rfl, by decide⟩⟩, ?_⟩
  intro h
  rcases h with h | ⟨h, _⟩
  · cases h
  · cases h

end BihLaw.Findings.Bih0290CrossCheck
