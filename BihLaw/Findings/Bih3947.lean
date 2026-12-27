import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3947 (rejected): a submission e-mailed after 14.00 on the last day is handed in at the time of the signature (RS Zakon o parničnom postupku čl. 325 st. 3) vs received on the next working day (čl. 337v st. 2)

Decided in MH-2640. Act: Zakon o parničnom postupku (Službeni glasnik Republike Srpske 58/03 to 29/26; the corpus's consolidation, not an official one;
quoted here in Latin letters). Čl. 325 st. 1 to 3 have their text of 58/03; čl. 337v is of 27/24.

* Čl. 325 st. 1: 'Kad je podnesak vezan za rok, smatra se da je podnijet u roku ako je prije nego što rok istekne predat nadležnom sudu.'
* Čl. 325 st. 3: 'Ako je podnesak upućen elektronskom poštom, kao vrijeme predaje sudu smatra se vrijeme koje je naznačeno na verifikaciji
  kvalifikovanog elektronskog potpisa.'
* Čl. 337v st. 2: 'Ukoliko stranka dostavi dokument u elektronskom obliku, danom prijema dokumenta smatra se onaj dan kada je elektronskim putem dokument
  primljen, odnosno prvi naredni radni dan ukoliko je elektronska pošta u sudu primljena poslije 14.00 časova.'

**Two facts, not one.** Whether a time limit is kept turns on the handing in ('predat', st. 1), and čl. 325 keeps it apart from receipt: for registered post
the day of posting counts, though the court receives the letter later (st. 2). Where receipt is to count, the law says so (telefax: 'danom predaje smatra
se dan prijema telefaksa u sud', st. 2). For e-mail st. 3 says something else, and 27/24 left it. Čl. 337v st. 2 fixes the day of receipt and says nothing
of handing in or of time limits.

**Čl. 337v st. 2 is not empty so read.** The law counts the court's own time limits from the day a party's document is received: 'od dana prijema ispravne i
potpune tužbe u sudu' (čl. 69), 'od dana prijema u sudu pismenog odgovora na tužbu' (čl. 75 st. 4, 433v st. 4), 'od dana prijema žalbe' (čl. 214 st. 1),
'od dana prijema tužbe' (čl. 433j st. 1, also of 27/24). So an appeal signed at 15.00 on the last day is in time, and the eight days of čl. 214 st. 1 run from the next
working day.

This is an inference from the words of the act. The other reading, that the day of receipt is also the day of handing in, is kept as a control. Even then
the result is open to *lex specialis*: among the documents of the parties čl. 325 st. 3 is the narrower rule and prevails (`settled_if_receipt_decides`);
only submissions of others make the conditions cross (`conflict_if_receipt_decides`).
-/

namespace BihLaw.Findings.Bih3947

open BihLaw

structure Submission where
  /-- sent by a party (čl. 337v st. 2 'stranka'), not by another participant -/
  byParty : Bool
  /-- sent by e-mail with a qualified electronic signature (čl. 325 st. 3, 334 st. 4) -/
  signedEmail : Bool
  /-- tied to a time limit (čl. 325 st. 1) -/
  tiedToLimit : Bool
  /-- the day shown on the verification of the signature, counted from some first day -/
  signedOn : Nat
  /-- the day the e-mail reached the court -/
  arrivedOn : Nat
  /-- the first working day after that -/
  nextWorkingDay : Nat
  after14 : Bool
  deriving DecidableEq, Repr

/-- The days the court takes for the submission. -/
structure Dating where
  handedIn : Nat
  received : Nat
  deriving DecidableEq, Repr

inductive Reading where
  /-- čl. 337v st. 2 fixes the day of receipt and no more -/
  | receiptOnly
  /-- the day of receipt is also the day of handing in -/
  | receiptIsHandingIn
  deriving DecidableEq, Repr

def zpp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о парничном поступку",
    gazette := "Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 109/21, 27/24, 29/26", article }

def receiptDay (s : Submission) : Nat := if s.after14 then s.nextWorkingDay else s.arrivedOn

/-- Čl. 325 st. 3 with st. 1 (quoted above). Conditions encoded: a submission tied to a time limit; sent by e-mail with the signature. -/
def handingIn : Norm Submission Dating :=
  { source := zpp "čl. 325 st. 3"
    scope := fun s => s.tiedToLimit = true ∧ s.signedEmail = true
    deontic := .duty fun s c => c.handedIn = s.signedOn }

/-- Čl. 337v st. 2 (quoted above). Conditions encoded: a party; a document in electronic form (every submission of this type is one). -/
def receipt (r : Reading) : Norm Submission Dating :=
  { source := zpp "čl. 337v st. 2"
    scope := fun s => s.byParty = true
    deontic := .duty fun s c => c.received = receiptDay s ∧ (r = .receiptIsHandingIn → c.handedIn = receiptDay s) }

/-- The court honours both by dating the handing in and the receipt each by its own rule. -/
theorem no_collision (s : Submission) : ¬ Collide handingIn (receipt .receiptOnly) s := by
  rintro ⟨_, _, h⟩
  exact h ⟨s.signedOn, receiptDay s⟩ ⟨rfl, rfl, fun e => Reading.noConfusion e⟩

theorem not_genuine : ¬ GenuineConflict handingIn (receipt .receiptOnly) :=
  fun ⟨s, hg⟩ => no_collision s hg.1

/-! ## Controls: the reading not taken -/

/-- An appeal signed, sent and received at 15.00 on day 15, the last day; the next working day is day 16. -/
def lastDay : Submission := ⟨true, true, true, 15, 15, 16, true⟩

theorem collide_if_receipt_decides : Collide handingIn (receipt .receiptIsHandingIn) lastDay := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  rintro c ⟨h₁, _, h₂⟩
  have h : (15 : Nat) = 16 := h₁.symm.trans (h₂ rfl)
  exact absurd h (by decide)

/-- If receipt decided time limits too, the claim as filed would hold: the conditions cross, since a participant who is no party also hands in submissions. -/
theorem conflict_if_receipt_decides : GenuineConflict handingIn (receipt .receiptIsHandingIn) :=
  ⟨lastDay, collide_if_receipt_decides,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨false, true, true, 15, 15, 16, true⟩) ⟨rfl, rfl⟩ (fun e => Bool.noConfusion e))
      (not_moreSpecific_of (t := ⟨true, true, false, 15, 15, 16, true⟩) rfl (fun e => Bool.noConfusion e.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 325 st. 3 compared for the submissions of parties alone. -/
def handingInByParty : Norm Submission Dating :=
  { handingIn with scope := fun s => s.byParty = true ∧ handingIn.scope s }

/-- On the same reading, compared for parties alone, čl. 325 st. 3 is the narrower rule of one act and prevails: the appeal is in time all the same. -/
theorem settled_if_receipt_decides : Settled handingInByParty (receipt .receiptIsHandingIn) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨true, true, false, 15, 15, 16, true⟩, rfl, fun e => Bool.noConfusion e.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3947
