import BihLaw.Findings.Bih2655

/-!
# BIH-2654 (rejected): the senate or the council decides on dismissing a rector, college director or dean convicted of a criminal offence (KS Zakon o visokom obrazovanju čl. 64 st. 2 tač. a, čl. 74 st. 2 tač. a) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2)

Judged in MH-1933. The office holder, the measure and the quotes of KZ are those of BIH-2655 (`BihLaw/Findings/Bih2655.lean`).

**The cantonal law.** Zakon o visokom obrazovanju, Službene novine Kantona Sarajevo 36/22 (8. 9. 2022), 28/25; in force on the eighth day after publication
(čl. 180), 16. 9. 2022.
* čl. 64 st. 2: 'Senat donosi odluku o razrješenju rektora univerziteta i direktora visoke škole i prije isteka perioda na koji je izabran, odnosno imenovan:
  a) ako bude pravosnažno osuđen za krivično djelo; …'; st. 3: a reasoned proposal 'može podnijeti' the founder and others.
* čl. 63 st. 1: 'Rektora univerziteta, odnosno direktora visoke škole bira i razrješava senat tajnim glasanjem natpolovične većine članova senata'.
* čl. 74 st. 2: 'Vijeće članice donosi odluku o razrješenju dekana/direktora i prije isteka perioda na koji je imenovan: a) ako bude pravosnažno osuđen za
  krivično djelo; …'; st. 3: the proposal 'može podnijeti'; st. 6: 'O prijevremenom razrješenju dekana vijeće članice odlučuje tajnim glasanjem, pri čemu je za
  donošenje odluke o razrješenju potrebna natpolovična većina od ukupnog broja članova vijeća.'

**Duty or own decision? The body's own decision.** Both dismissals are put to a secret ballot that needs a majority of all members. Such a vote can fail, the
law says nothing for that case, and no member can be held to a vote nobody sees. The words 'i prije isteka perioda' say when a mandate may be cut short; the
list says on which grounds. Other grounds need a judgment (poor performance, harm to reputation), and nobody has to file a proposal. The law has no 'može' beside it
that would give 'donosi' another sense, as the BPK law has (BIH-2656); there the secret ballot stands with 'може' (čl. 60 st. 2, 5).

**What follows.** A legal consequence of a conviction arises 'po sili zakona' (KZ čl. 117 st. 3). Here the law ends no mandate; the body does, or does not. So
čl. 117 st. 2 does not speak to it, and a body that keeps the person honours both laws. This is a reading, not a clause; the two readings on which it rests are
the fields of `Reading2`, and both controls are proved.
-/

namespace BihLaw.Findings.Bih2654

open BihLaw Bih1792 Bih2655

/-- The two questions the rejection rests on. -/
structure Reading2 where
  /-- 'donosi odluku' binds the body to dismiss. -/
  bodyBound : Bool
  /-- KZ čl. 117 st. 2 also reaches a dismissal the body is free to refuse. -/
  reachesFreeDecision : Bool

/-- The reading taken. -/
def followed : Reading2 := ⟨false, false⟩

/-- KZ čl. 117 st. 2 with st. 3: as `Bih2655.federal`, for a loss that arises by force of the law (the body is bound), or for any loss on the wider reading. -/
def federal2 (r : Reading2) : Norm OfficeHolder Measure :=
  { federal with scope := fun h => federal.scope h ∧ (r.bodyBound = true ∨ r.reachesFreeDecision = true) }

/-- The shape of čl. 64 st. 2 tač. a and čl. 74 st. 2 tač. a. Conditions: one of the offices; convicted by a judgment that became final during the mandate; the
conviction not deleted; a proposal before the body. A duty to dismiss if the body is bound, otherwise leave to dismiss or to keep. -/
def dismissal (r : Reading2) (article : String) (offices : List Office) : Norm OfficeHolder Measure :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
                gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article := article }
    enacted := 20220916
    scope := fun h => h.office ∈ offices ∧ Convicted h.conviction.sanction ∧ h.finalDuringMandate = true ∧ ¬ h.conviction.Deleted ∧
      h.proposalBeforeBody = true
    deontic := if r.bodyBound then .duty fun _ m => m.onConviction = true else .permission fun _ _ => True }

def cl64 (r : Reading2) : Norm OfficeHolder Measure := dismissal r "čl. 64 st. 2 tač. a" [.rector, .collegeDirector]

def cl74 (r : Reading2) : Norm OfficeHolder Measure := dismissal r "čl. 74 st. 2 tač. a" [.dean, .instituteDirector]

/-- On the reading taken neither article is in conflict with KZ čl. 117 st. 2. -/
theorem not_genuine : ¬ GenuineConflict (federal2 followed) (cl64 followed) ∧ ¬ GenuineConflict (federal2 followed) (cl74 followed) := by
  constructor <;> exact fun ⟨_, h, _⟩ => h.1.1.2.elim Bool.false_ne_true Bool.false_ne_true

/-- Whatever KZ reaches, a body that keeps the person honours both laws. -/
theorem keeping_honours_both (b : Bool) (h : OfficeHolder) :
    (∃ allows, (cl64 ⟨false, b⟩).deontic = .permission allows ∧ allows h ⟨false, false⟩) ∧
      (∃ allows, (cl74 ⟨false, b⟩).deontic = .permission allows ∧ allows h ⟨false, false⟩) ∧
      ∃ compliant, (federal2 ⟨false, b⟩).deontic = .duty compliant ∧ compliant h ⟨false, false⟩ :=
  ⟨⟨_, rfl, trivial⟩, ⟨_, rfl, trivial⟩, ⟨_, rfl, rfl⟩⟩

theorem federal2_applies {r : Reading2} (hr : r.bodyBound = true ∨ r.reachesFreeDecision = true) (o : Office) :
    (federal2 r).applies (onFinality o .fine) :=
  have h := federal_applies (h := onFinality o .fine) trivial rfl rfl
  ⟨⟨h.1, hr⟩, h.2⟩

theorem dismissal_applies (r : Reading2) (article : String) {offices : List Office} {o : Office} (ho : o ∈ offices) :
    (dismissal r article offices).applies (onFinality o .fine) :=
  Norm.applies_of_no_exceptions rfl ⟨ho, by simp [onFinality, Convicted], rfl, onFinality_not_deleted _ _, rfl⟩

theorem unsettled (r : Reading2) (article : String) (offices : List Office) :
    ¬ Settled (federal2 r) (dismissal r article offices) ∧ ¬ Settled (dismissal r article offices) (federal2 r) :=
  unsettled_of_order_ne (by show Jurisdiction.fbih ≠ .canton "Sarajevo"; exact Jurisdiction.noConfusion) id id

/-- The first reading not taken: if 'donosi odluku' bound the body, a rector and a dean fined for theft would be cases of a conflict. -/
theorem conflict_if_bound (b : Bool) :
    GenuineConflict (federal2 ⟨true, b⟩) (cl64 ⟨true, b⟩) ∧ GenuineConflict (federal2 ⟨true, b⟩) (cl74 ⟨true, b⟩) :=
  ⟨⟨onFinality .rector .fine, ⟨federal2_applies (Or.inl rfl) _, dismissal_applies _ _ (by decide), no_measure⟩, unsettled _ _ _⟩,
   ⟨onFinality .dean .fine, ⟨federal2_applies (Or.inl rfl) _, dismissal_applies _ _ (by decide), no_measure⟩, unsettled _ _ _⟩⟩

/-- The second: if KZ also reached a dismissal the body is free to refuse, the canton would allow what KZ forbids (a permission against a duty, not the
candidate's claim). -/
theorem conflict_if_free_decision_reached :
    GenuineConflict (federal2 ⟨false, true⟩) (cl64 ⟨false, true⟩) ∧ GenuineConflict (federal2 ⟨false, true⟩) (cl74 ⟨false, true⟩) :=
  ⟨⟨onFinality .rector .fine, ⟨federal2_applies (Or.inr rfl) _, dismissal_applies _ _ (by decide),
      ⟨⟨true, false⟩, trivial, fun h => Bool.false_ne_true (Eq.symm h)⟩⟩, unsettled _ _ _⟩,
   ⟨onFinality .dean .fine, ⟨federal2_applies (Or.inr rfl) _, dismissal_applies _ _ (by decide),
      ⟨⟨true, false⟩, trivial, fun h => Bool.false_ne_true (Eq.symm h)⟩⟩, unsettled _ _ _⟩⟩

end BihLaw.Findings.Bih2654
