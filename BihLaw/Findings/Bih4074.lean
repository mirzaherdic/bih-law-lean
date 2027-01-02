import BihLaw.Defeasible

/-!
# BIH-4074: data from monitoring the state of nature: public, save for named exceptions (RS Zakon o zaštiti prirode čl. 96 st. 5) vs the Institute may not publish or pass them on without the consent of the Ministry of Agriculture (čl. 96 st. 4)

Formalized in MH-3547. RS Zakon o zaštiti prirode (Službeni glasnik Republike Srpske 49/24), one act of one date.

* Čl. 96 st. 4: 'Завод прикупљене и обрађене податке из става 3. овог члана не смије дистрибуирати другој институцији, домаћој и међународној
  организацији, нити објављивати на било који начин без сагласности Министарства пољопривреде, шумарства и водопривреде.'
* Čl. 96 st. 5: 'Подаци прикупљени праћењем стања очуваности природе су јавни, осим ако се ради о подацима о критично угроженим врстама или о подацима
  о распрострањености ендемичних врста или њихових станишта, те о подацима изузетно ријетких фосила и минерала.'

'Javni' is read as: whoever asks may be given them. St. 4 names no ground for refusing consent and no time for it.

**Priority: the result depends on how the two are compared, and no words decide.**
* St. 4 is about the data the Institute has collected and processed, sensitive or not; st. 5 about the data that are not sensitive, processed or not, in
  whoever's hands. The conditions cross (`conflict`).
* If all monitoring data are the Institute's (st. 6: 'прикупљају се и чувају у Заводу'), st. 5 covers a part of what st. 4 covers and prevails: consent
  would then be needed for the sensitive data only (`settled_if_all_data_at_institute`).
* If the exceptions of st. 5 are left out of the comparison of conditions, st. 4 is the narrower rule and prevails (`settled_if_exceptions_apart`).
* If 'javni' only says what the data are once the Ministry has agreed, nothing collides (`apart_if_public_after_consent`).
* Čl. 97 st. 1 has the Ministry, the municipalities and the managers of protected areas 'обезбиједе јавност података', and does not name the Institute. It
  shows that such data are in other hands too, so the conditions do cross. It may also mean that the public gets the data from those bodies and not from
  the Institute; then nothing collides (`apart_if_public_elsewhere`). St. 5 itself makes no such difference.
-/

namespace BihLaw.Findings.Bih4074

/-- A request by another institution for data from the monitoring of the state of nature (čl. 96). -/
structure Request where
  /-- data the Institute has collected and processed (st. 3, 4) and is asked for -/
  instituteData : Bool
  /-- one of the exceptions of st. 5: critically endangered species, distribution of endemic species, very rare fossils and minerals -/
  sensitive : Bool
  /-- the Ministry of Agriculture, Forestry and Water Management has consented -/
  consent : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о заштити природе"
    gazette := "Službeni glasnik Republike Srpske 49/24", article }

/-- St. 5 (quoted above). Condition: monitoring data that are none of its exceptions. Allowed: giving them out. The conduct is whether the data are given. -/
def publicData : Norm Request Bool :=
  { source := src "čl. 96 st. 5"
    scope := fun r => r.sensitive = false
    deontic := .permission fun _ given => given = true }

/-- St. 4 (quoted above). Condition: data the Institute has collected and processed. Compliant: given only with the Ministry's consent. -/
def consentNeeded : Norm Request Bool :=
  { source := src "čl. 96 st. 4"
    scope := fun r => r.instituteData = true
    deontic := .duty fun r given => given = true → r.consent = true }

def witness : Request := { instituteData := true, sensitive := false, consent := false }

/-- The witness in words: a university asks the Institute for its processed counts of a common marsh bird; the Ministry has not consented. St. 5 makes
the counts public, st. 4 forbids the Institute to pass them to another institution. -/
theorem conflict : GenuineConflict publicData consentNeeded :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, true, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with instituteData := false }) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := { witness with sensitive := true }) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- With the Ministry's consent both are honoured. -/
theorem apart_with_consent (r : Request) (h : r.consent = true) : ¬ Collide publicData consentNeeded r :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- All monitoring data are the Institute's: st. 4 covers every request. -/
theorem settled_if_all_data_at_institute : Settled publicData { consentNeeded with scope := fun _ => True } :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { witness with sensitive := true }, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 5 with its exceptions kept apart from its conditions. -/
def publicDataWithExceptions : Norm Request Bool :=
  { publicData with
    scope := fun _ => True
    exceptions := [{ source := src "čl. 96 st. 5", holds := fun r => r.sensitive = true }] }

theorem settled_if_exceptions_apart : Settled consentNeeded publicDataWithExceptions :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { witness with instituteData := false }, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- 'Javni' only within the consent that st. 4 asks for. -/
theorem apart_if_public_after_consent (r : Request) :
    ¬ Collide { publicData with deontic := .permission fun r given => given = true ∧ (r.instituteData = true → r.consent = true) }
      consentNeeded r :=
  fun ⟨_, h4, _, hp, hn⟩ => hn fun _ => hp.2 h4.1

/-- St. 5 only for data in the hands of the bodies of čl. 97 st. 1. -/
theorem apart_if_public_elsewhere (r : Request) :
    ¬ Collide { publicData with scope := fun r => r.sensitive = false ∧ r.instituteData = false } consentNeeded r :=
  fun ⟨h5, h4, _⟩ => Bool.noConfusion (h5.1.2.symm.trans h4.1)

end BihLaw.Findings.Bih4074
