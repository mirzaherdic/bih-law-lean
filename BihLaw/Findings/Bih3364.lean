import BihLaw.Defeasible

/-!
# BIH-3364: late contractor, rise above 5 % (ZOO čl. 636 st. 2, 3) vs fixed price, only the rise above 10 % (čl. 637): rejected

Formalized in MH-2370. Act: Zakon o obligacionim odnosima (Službeni list SFRJ 29/78 with later changes, taken over in the Federation; "ZOO"). The corpus has the
ekavian edition of a Serbian Government body, not a gazette page; the quotes are from it.

* Čl. 636 st. 2: a contractor late through its own fault 'može zahtevati povećanje cene radova ako su se u vremenu između zaključenja ugovora i dana kad
  je prema ugovoru trebalo da radovi budu završeni povećale cene elemenata …, tako da bi trebalo da ona … bude veća za više od pet procenata'. St. 3:
  'samo razliku u ceni radova koja prelazi dva, odnosno pet procenata'.
* Čl. 637 st. 1: 'Ako je ugovoreno da se cena radova neće menjati …, izvođač može, i pored ovakve odredbe ugovora, zahtevati izmenu cene radova ako …
  bi trebalo da cena radova bude veća za više od deset procenata.' St. 2: 'Ali, i u ovom slučaju izvođač može zahtevati samo razliku u ceni koja prelazi
  deset procenata, osim ako je do povećanja cene elemenata došlo posle njegovog dolaska u docnju.'

**Čl. 637 takes the contract with a fixed price out of čl. 636, also for the late contractor.**
1. It says what a clause on a fixed price does. 'I pored ovakve odredbe' presupposes that the clause otherwise shuts out the claims of the article before.
2. It has the late contractor in view: st. 2 deals with 'njegovog dolaska u docnju'. So its ten per cent, for a rise before the delay, is meant for that
   contractor too. Čl. 639 st. 2, the mirror rule for a fall in prices, says 'a oni su izvršeni u ugovorenom roku' where only work on time is meant.
3. Otherwise a contractor late through its own fault could claim more than one on time, whose claim yields to the contract (čl. 636 st. 1).

This is an inference, not a clause. The reading not taken: čl. 636 st. 2 does not repeat the words of st. 1 'Ako ugovorom u pogledu izmene cene nije
predviđeno što drugo', so it stands against the clause (`conflict_literal`).
-/

namespace BihLaw.Findings.Bih3364

open BihLaw

/-- A building contract and the rise of the prices on which the price of the works rests. -/
structure Works where
  /-- The works were not done in the agreed time, through the contractor's fault (čl. 636 st. 2). -/
  lateByFault : Bool
  /-- It is agreed that the price will not change (čl. 637 st. 1). -/
  fixedPrice : Bool
  /-- By how much the price of the works should be higher, in hundredths of a per cent, for rises up to the agreed day of completion; later rises are
  outside both articles (čl. 636 st. 4, 637 st. 2). -/
  rise : Nat
  deriving DecidableEq, Repr

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- Čl. 637, as the rule on every contract with a fixed price. -/
def fixedPriceRule : Exception Works := { source := zoo "čl. 637", holds := fun s => s.fixedPrice = true }

/-- Čl. 636 st. 2 and 3 read alone. Conditions: late through own fault; a rise above five per cent. The conduct is the increase claimed, in
hundredths of a per cent of the agreed price; allowed is the part above five per cent. -/
def lateLiteral : Norm Works Nat :=
  { source := zoo "čl. 636 st. 2, 3"
    scope := fun s => s.lateByFault = true ∧ 500 < s.rise
    deontic := .permission fun s claim => claim ≤ s.rise - 500 }

/-- Čl. 636 st. 2 and 3 with čl. 637. -/
def late : Norm Works Nat := { lateLiteral with exceptions := [fixedPriceRule] }

/-- Čl. 637 (quoted above). Condition: a fixed price is agreed. Only the part above ten per cent may be claimed, so nothing up to ten. -/
def fixed : Norm Works Nat :=
  { source := zoo "čl. 637"
    scope := fun s => s.fixedPrice = true
    deontic := .duty fun s claim => claim ≤ s.rise - 1000 }

/-- A contract with a fixed price is under čl. 637 alone: nothing collides. -/
theorem not_genuine : ¬ GenuineConflict late fixed := by
  rintro ⟨s, hg⟩
  have hd : late.Defeated s := ⟨fixedPriceRule, List.Mem.head _, hg.1.2.1.1⟩
  exact not_genuine_of_defeated (Or.inl hd) hg

/-- Čl. 636 st. 2 keeps its use: a late contractor without a clause on a fixed price. -/
theorem late_not_empty : late.applies ⟨true, false, 1200⟩ := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  simp [late, fixedPriceRule]

/-- The reading not taken. Fixed price, late contractor, a rise of 12 per cent: čl. 636 lets it claim seven per cent, čl. 637 only two. -/
theorem conflict_literal : GenuineConflict lateLiteral fixed := by
  refine ⟨⟨true, true, 1200⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl, 700, ?_, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false, 1200⟩) ⟨rfl, by decide⟩ (fun e => Bool.noConfusion e))
      (not_moreSpecific_of (t := ⟨false, true, 1200⟩) rfl (fun e => Bool.noConfusion e.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · show 700 ≤ 1200 - 500
    decide
  · show ¬ 700 ≤ 1200 - 1000
    decide

end BihLaw.Findings.Bih3364
