import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0258: start of compulsory primary school in Unsko-sanski kanton: children who turn 5 years and 6 months in March are enrolled in the first grade that year (Zakon o osnovnom odgoju i obrazovanju čl. 76 st. 5) vs compulsory education begins in the calendar year in which the child is six by 1 April, an earlier start only with an authority's permission on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4)

Formalized in MH-633, in the shape of the certified BIH-0289 (RS) and BIH-0551 (Županija Posavska).

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 2:
'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života i traje bez
prekida …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
ukoliko je to u najboljem interesu djeteta.' čl. 1 st. 16: the education authorities of the cantons 'obavezni su
primjenjivati i poštivati principe i norme utvrđene ovim zakonom'; čl. 59 st. 3: cantonal laws are to be harmonised.

Zakon o osnovnom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26; čl. 21, 22, 74, 76
and 162 as published in 19/23, not amended), čl. 76: st. 1 'Upis u redovnu osnovnu školu obavlja se u mjesecu aprilu, na
osnovi spiska školskih obveznika, koji školi dostavljaju nadležni organi grada/općine …'; st. 2 'Upis se vrši na osnovi
nalaza školske komisije za ocjenu sposobnosti i ljekarskog uvjerenja …'; st. 5 'U prvi razred se upisuju djeca koja u
martu tekuće godine napune 5 godina i šest mjeseci i koja su zdravstveno sposobna.' čl. 74 st. 1: 'Roditelji djeteta
koje je uzrasta za obavezno školovanje dužni su osigurati da dijete bude upisano u školu …'; čl. 162: a fine of 500,00
KM for a parent who 'bez osnovanog razloga ne osigura upis'. čl. 22 st. 1: 'Ministar, na inicijativu roditelja i uz
konsultaciju s nadležnom službom u primarnoj zdravstvenoj zaštiti može dozvoliti jednu godinu ranijeg ili odgođenog
početka obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta.'; st. 2: the minister decides by rješenje.

Modelling choices.
* Situation: a child in Unsko-sanski kanton and the calendar year `year` whose enrolment (in April, for the school year
  that starts in `year`) is in question: date of birth; whether the commission and the medical certificate find the
  child fit (`fit`, čl. 76 st. 2, 5); whether the minister has allowed an earlier start (`earlyStartAllowed`, framework
  čl. 16 st. 4, cantonal čl. 22: the minister is the canton's competent education authority) or a deferred start
  (`deferralAllowed`, čl. 22). The two permissions and the finding of fitness are decisions in the case, facts of the
  situation; the witness is a fit child for whom the minister made neither decision.
* Conduct: whether the child is enrolled in the first grade and begins compulsory education in `year` (`Bool`).
* Framework čl. 16 st. 2 on the cut-off reading of BIH-0289 and BIH-0551 (certified twice each): a child whose sixth
  birthday falls after 1 April of `year` begins in `year + 1`, so a start in `year` is the 'jednu godinu ranijeg …
  početka' of st. 4. The framework norm is a duty not to begin in `year`, with st. 4 as its `Exception`, written for
  every permission (the parents' initiative, the consultation and the best-interest test dropped, which only narrows
  the framework norm).
* Cantonal čl. 76 st. 5 on its narrow reading: 'u martu tekuće godine napune 5 godina i šest mjeseci' is read as the
  half-birthday falling in March of `year`, that is, a child born in September of `year - 6`. The broad reading (by the
  end of March) adds every child born up to 30 September of `year - 6`; the narrow reading only narrows the cantonal
  norm, and the witness falls under both. 'Upisuju se' is a duty (of the school, which enrols from the list of
  'školski obveznici', and of the parents, čl. 74 st. 1, čl. 162); fitness is its condition; the minister's deferral
  (čl. 22) its `Exception`.
* The canton's čl. 22 copies framework st. 4, so within the canton too the earlier start is a matter for the minister;
  čl. 76 st. 5 treats the September child as of regular school age, not as an earlier start. čl. 21 st. 4 ('od šest do
  15 godina života') does not fix the year of the start and does not remove st. 5's duty (doubt (1) of the candidate).
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3, and the cantonal act names the framework law itself (čl. 5
  st. 2 tač. k, čl. 135 st. 4). Whether the State could bind the cantons in education is a constitutional question this
  module does not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0258

/-- A child in Unsko-sanski kanton and the calendar year of the enrolment in question. -/
structure Child where
  /-- The calendar year of the enrolment (April) and of the school year that starts in it. -/
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The school commission and the medical certificate find the child fit ('zdravstveno sposobna', čl. 76 st. 2, 5). -/
  fit : Bool
  /-- The minister has allowed one year earlier start (framework čl. 16 st. 4; cantonal čl. 22). -/
  earlyStartAllowed : Bool
  /-- The minister has allowed one year deferred start (cantonal čl. 22). -/
  deferralAllowed : Bool
  deriving Repr

/-- The child has turned six by the given month and day of `year` (both days included). -/
def Child.sixBy (c : Child) (month day : Nat) : Prop :=
  c.birthYear + 6 < c.year ∨
    (c.birthYear + 6 = c.year ∧ (c.birthMonth < month ∨ (c.birthMonth = month ∧ c.birthDay ≤ day)))

instance (c : Child) (m d : Nat) : Decidable (c.sixBy m d) := by unfold Child.sixBy; infer_instance

/-- The child turns five years and six months in March of `year` (narrow reading of 'u martu tekuće godine napune 5
godina i šest mjeseci'): born in September of `year - 6`. -/
def Child.halfBirthdayInMarch (c : Child) : Prop :=
  c.birthYear + 6 = c.year ∧ c.birthMonth = 9

instance (c : Child) : Decidable c.halfBirthdayInMarch := by unfold Child.halfBirthdayInMarch; infer_instance

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26",
    article := article }

/-- Framework čl. 16 st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja … mogu dozvoliti
jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta.' Written
for every permission of an earlier start. -/
def earlierStartPermitted : Exception Child :=
  { source := frameworkSource "čl. 16 st. 4"
    holds := fun c => c.earlyStartAllowed = true }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života', on the cut-off reading.

Conditions encoded: the child turns six in `year`, after 1 April, so its compulsory education begins in `year + 1`.
Exception: an authority's permission of an earlier start (st. 4). Compliant: the child does not begin in `year`. -/
def frameworkStart : Norm Child Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun c => c.birthYear + 6 = c.year ∧ ¬ c.sixBy 4 1
    exceptions := [earlierStartPermitted]
    deontic := .duty fun _ enrol => enrol = false }

/-- USK čl. 22: 'Ministar, na inicijativu roditelja … može dozvoliti jednu godinu ranijeg ili odgođenog početka
obaveznog obrazovanja …'; st. 2: 'Ministar donosi rješenje o odobravanju ranijeg ili odgođenog početka obrazovanja.'
The deferral half. -/
def deferral : Exception Child :=
  { source := uskSource "čl. 22"
    holds := fun c => c.deferralAllowed = true }

/-- USK čl. 76 st. 5 (with čl. 74 st. 1 and čl. 162): 'U prvi razred se upisuju djeca koja u martu tekuće godine
napune 5 godina i šest mjeseci i koja su zdravstveno sposobna.'

Conditions encoded: the child turns five years and six months in March of `year` (narrow reading: born in September
of `year - 6`) and is found fit. Exception: the minister's deferral (čl. 22). Compliant: the child is enrolled in
`year`. -/
def uskEnrolment : Norm Child Bool :=
  { source := uskSource "čl. 76 st. 5"
    scope := fun c => c.halfBirthdayInMarch ∧ c.fit = true
    exceptions := [deferral]
    deontic := .duty fun _ enrol => enrol = true }

/-- Witness: a child born on 15 September 2020 lives in Bihać. Its enrolment in April 2026, for the school year
2026/27, is in question; the commission and the medical certificate find it fit, and the minister has allowed neither
an earlier nor a deferred start. -/
def witness : Child :=
  { year := 2026, birthYear := 2020, birthMonth := 9, birthDay := 15, fit := true,
    earlyStartAllowed := false, deferralAllowed := false }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  simp [earlierStartPermitted, witness]

theorem usk_applies : uskEnrolment.applies witness := by
  refine ⟨⟨by decide, rfl⟩, ?_⟩
  intro e he
  simp only [uskEnrolment, List.mem_singleton] at he
  subst he
  simp [deferral, witness]

/-- In the witness both norms govern. The child turns five and a half on 15 March 2026, so the cantonal law enrols it
in the first grade for 2026/27, and a parent who does not ensure the enrolment is fined (čl. 74, čl. 162). On 1 April
2026 the child is five; it turns six on 15 September 2026, so under the framework its compulsory education begins in
2027, and a start in 2026 needs an authority's permission, which there is not. No conduct honours both. Different legal
orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkStart uskEnrolment :=
  ⟨witness, ⟨framework_applies, usk_applies, fun c ⟨h1, h2⟩ => by
      simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a child born on 15 March 2020 has turned six by 1 April 2026; the framework norm does not govern (its
compulsory education begins in 2026). -/
theorem no_collision_march :
    ¬ Collide frameworkStart uskEnrolment { witness with birthMonth := 3 } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact h (by decide)

/-- Control: with the minister's permission of an earlier start the framework norm does not govern. -/
theorem no_collision_permitted :
    ¬ Collide frameworkStart uskEnrolment { witness with earlyStartAllowed := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall earlierStartPermitted (List.mem_singleton.mpr rfl) rfl

/-- Control: with the minister's deferral the cantonal duty does not govern. -/
theorem no_collision_deferred :
    ¬ Collide frameworkStart uskEnrolment { witness with deferralAllowed := true } := by
  intro ⟨_, ⟨_, hall⟩, _⟩
  exact hall deferral (List.mem_singleton.mpr rfl) rfl

/-- Control: a child the commission finds unfit is outside the cantonal duty. -/
theorem no_collision_unfit :
    ¬ Collide frameworkStart uskEnrolment { witness with fit := false } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0258
