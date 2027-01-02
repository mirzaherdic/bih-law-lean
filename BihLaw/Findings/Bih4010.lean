import BihLaw.Findings.Bih2177

/-!
# BIH-4010: a person once convicted of an offence 'nespojivo' with the duty may not be head or board member of a social care institution in Kanton Sarajevo, without a limit of time or sentence (Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom čl. 113 st. 1, čl. 115 st. 1) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-3531, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon ("KZ") čl. 117 to 121 and 125, quoted
there; the common questions; the readings not taken) and the bar after an offence **judged** unfit of BIH-2177 (`judgedBar`, its controls).

**The cantonal law.** Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25.
* čl. 113 st. 1: 'Za direktora ustanove može biti imenovana osoba koja ispunjava slijedeće uvjete: … - da nije osuđivan za krivično djelo koje je nespojivo sa
  obavljanjem dužnosti direktora'.
* čl. 115 st. 1: 'Za predsjednika i člana upravnog odbora ustanove i predsjednika i člana nadzornog odbora ustanove može biti imenovana osoba koja pored opštih
  uvjeta … ispunjava i slijedeće uvjete: … - da nije osuđivan za krivično djelo koje je nespojivo sa obavljanjem dužnosti predsjednika i člana upravnog odbora
  ustanove i predsjednika i člana nadzornog odbora ustanove'.
Both items stand in the consolidated text of 25. 9. 2014 (38/14), whose day is used as their date; 28/18 changed other words of čl. 113. The date decides
nothing between two legal orders. 'Može biti imenovana osoba koja ispunjava': somebody who does not meet a condition may not be appointed.

**The open term.** Which offence is 'nespojivo' with the duty is left to the appointing body, so the theorems hold only if it is so judged for the witness.
The words tie it to the offence and the duty, not to the time passed or the sentence, so a body that applies them has no ground to let an old conviction go.
If it did so once KZ ended the consequence, nothing would collide (`Bih2177.no_collision_if_judged_within_limits`); the text does not ask for it.

**Is the bar a legal consequence of the conviction? Yes, as decided for BIH-1792, 2177 and 2180.** A law closes a function in a legal person (KZ čl. 118 st. 2
tač. a; an 'ustanova' is one, čl. 2 st. 18) because of a conviction. Judging the offence is applying a described condition, not weighing the person. This
is an inference. The case after prison does not need it (`conflict_on_either_reading`); the one after a suspended sentence does
(`Bih2177.no_conflict_after_fine_if_own_decision`).

**The witnesses** (embezzlement in service, KZ čl. 384; not an offence whose conviction is never deleted, čl. 125 st. 4):
* prison: above 50.000 KM, čl. 384 st. 3, 'kaznom zatvora najmanje tri godine'; six years imposed, served eleven years ago, the gain taken away. A ban on the
  function as a security measure lasts ten years at most, prison not counted (čl. 76 st. 2), so it is over;
* a suspended sentence: čl. 384 st. 1, 'od šest mjeseci do pet godina'; possible for a sentence of up to two years (čl. 62 st. 3); the probation still runs.
No fine: čl. 384 names prison only, with a least measure, so even a mitigated punishment is prison (čl. 51 st. 1 tač. e).

Not modelled: the bar after a misdemeanour; the dismissal of čl. 114 and 116 ('može'); convictions under the codes of BiH, RS and Brčko.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4010

open BihLaw Bih1792 Bih2177

/-- Six years of prison for embezzlement in service above 50.000 KM, served eleven years ago. -/
def embezzlementPrison (p : Post) : Applicant := ⟨afterPrison p, .embezzlementInService⟩

/-- A suspended sentence for embezzlement in service, the probation still running. -/
def embezzlementSuspended (p : Post) : Applicant :=
  { person := { post := p, sanction := .suspended, monthsSince := none, deletionBlocked := false, deletedByCourt := false,
                consequenceEndedByCourt := false, securityMeasure := false, eligible := true }
    offence := .embezzlementInService }

/-- While the probation runs, no period for deletion has begun (čl. 125 st. 1 tač. b). -/
theorem embezzlementSuspended_not_deleted (p : Post) : ¬ (embezzlementSuspended p).person.Deleted :=
  fun ⟨_, _, ht, _⟩ => Option.noConfusion ht

/-- After prison: if the offence is judged not to go with the duty, the bar is in genuine conflict with KZ čl. 121 st. 1, whether or not it is a legal
consequence of the conviction. -/
theorem after_prison (isConsequence : Bool) {src : Source} {inForce : Nat} {ps : List Post} {t : OpenTerm Applicant} (canton : String)
    (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps) (h : Determined [t] (embezzlementPrison p)) :
    GenuineConflict (onApplicant (rehabilitationUnder ⟨isConsequence, true⟩)) (judgedBar src inForce ps t) := by
  refine ⟨embezzlementPrison p, ⟨⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl
      ⟨⟨hp, by simp [Convicted, embezzlementPrison, afterPrison], afterPrison_not_deleted p⟩, h _ (List.Mem.head _)⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onApplicant, rehabilitationUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- During probation: if the offence is judged not to go with the duty, the bar is in genuine conflict with KZ čl. 117 st. 2, on the reading that it is a legal
consequence. -/
theorem after_suspended {src : Source} {inForce : Nat} {ps : List Post} {t : OpenTerm Applicant} (canton : String)
    (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps) (h : Determined [t] (embezzlementSuspended p)) :
    GenuineConflict (onApplicant noConsequence) (judgedBar src inForce ps t) := by
  refine ⟨embezzlementSuspended p, ⟨⟨⟨rfl, rfl, trivial, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl
      ⟨⟨hp, by simp [Convicted, embezzlementSuspended], embezzlementSuspended_not_deleted p⟩, h _ (List.Mem.head _)⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onApplicant, noConsequence, noConsequenceUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.false_ne_true

/-! ## Kanton Sarajevo: social care institutions -/

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := article }

/-- The description of the offence in čl. 113 st. 1. -/
def incompatibleHead : OpenTerm Applicant :=
  { term := "krivično djelo koje je nespojivo sa obavljanjem dužnosti direktora"
    source := cantonalSource "čl. 113 st. 1"
    decidedBy := "the governing board of the institution, which appoints the head"
    why := "the law lists no offences and gives no measure beyond the offence and the duty" }

/-- The description of the offence in čl. 115 st. 1. -/
def incompatibleBoard : OpenTerm Applicant :=
  { term := "krivično djelo koje je nespojivo sa obavljanjem dužnosti predsjednika i člana upravnog odbora ustanove i predsjednika i člana nadzornog odbora ustanove"
    source := cantonalSource "čl. 115 st. 1"
    decidedBy := "the body that appoints the board members"
    why := "the law lists no offences and gives no measure beyond the offence and the duty" }

/-- KS čl. 113 st. 1 (quoted above). Conditions: to be appointed head of a social care institution; a conviction, not deleted; an offence judged not to go with
the duty. Compliant: not appointing the person. -/
def cl113 : Norm Applicant Decision := judgedBar (cantonalSource "čl. 113 st. 1") 20140925 [.socialCareHead] incompatibleHead

/-- KS čl. 115 st. 1 (quoted above). The same for the chair and members of the governing and supervisory boards. -/
def cl115 : Norm Applicant Decision := judgedBar (cantonalSource "čl. 115 st. 1") 20140925 [.socialCareBoard] incompatibleBoard

/-- After prison, for the head, whether or not the bar is a legal consequence. -/
theorem conflict_on_either_reading (isConsequence : Bool) (h : Determined [incompatibleHead] (embezzlementPrison .socialCareHead)) :
    GenuineConflict (onApplicant (rehabilitationUnder ⟨isConsequence, true⟩)) cl113 :=
  after_prison isConsequence "Sarajevo" rfl .socialCareHead (by decide) h

/-- The witness in words: a person sentenced to six years of prison for embezzling more than 50.000 KM in service served the sentence eleven years ago, has no
later conviction, meets every other condition and applies as head of a social care institution; the offence is judged not to go with the duty. The
conviction is deleted only after 15 years, so čl. 113 st. 1 bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121
st. 1 lets them acquire every right. -/
theorem conflict (h : Determined [incompatibleHead] (embezzlementPrison .socialCareHead)) : GenuineConflict (onApplicant rehabilitation) cl113 :=
  conflict_on_either_reading true h

/-- The same for a member of the governing or supervisory board, whether or not the bar is a legal consequence. -/
theorem conflict_board (isConsequence : Bool) (h : Determined [incompatibleBoard] (embezzlementPrison .socialCareBoard)) :
    GenuineConflict (onApplicant (rehabilitationUnder ⟨isConsequence, true⟩)) cl115 :=
  after_prison isConsequence "Sarajevo" rfl .socialCareBoard (by decide) h

/-- A candidate for head on probation after a suspended sentence for embezzlement in service. KZ čl. 117 st. 2 lets no legal consequence follow a suspended
sentence; čl. 113 st. 1 bars them. -/
theorem conflict_after_suspended (h : Determined [incompatibleHead] (embezzlementSuspended .socialCareHead)) :
    GenuineConflict (onApplicant noConsequence) cl113 :=
  after_suspended "Sarajevo" rfl .socialCareHead (by decide) h

/-- The same for a member of a board. -/
theorem conflict_board_after_suspended (h : Determined [incompatibleBoard] (embezzlementSuspended .socialCareBoard)) :
    GenuineConflict (onApplicant noConsequence) cl115 :=
  after_suspended "Sarajevo" rfl .socialCareBoard (by decide) h

/-- Within ten years after prison the bar is a legal consequence KZ allows: nothing collides with čl. 121 st. 1, unless a court ended it. -/
theorem no_collision_within_ten_years {a : Applicant} (ht : ∀ t, a.person.monthsSince = some t → t ≤ 120)
    (hcourt : a.person.consequenceEndedByCourt = false) : ¬ Collide (onApplicant rehabilitation) cl113 a :=
  fun ⟨hf, hb, _⟩ => hf.2 { source := (byConsequence taken).source, holds := fun a => (byConsequence taken).holds a.person }
    (by simp [onApplicant, rehabilitation, rehabilitationUnder]) ⟨rfl, hf.1.2.1, ht, hb.1.1.2.2, hcourt⟩

end BihLaw.Findings.Bih4010
