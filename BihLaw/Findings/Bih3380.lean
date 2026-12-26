import BihLaw.Findings.Bih3378

/-!
# BIH-3380: an assembly notified late must be banned (BPK Zakon o javnom okupljanju čl. 16 st. 1 tač. j) vs only limits necessary in a democratic society (European Convention čl. 11, Covenant čl. 21)

Formalized in MH-2377. Treaty norms and open terms: `BihLaw/Findings/Bih3377.lean`; the ban, its general proof and the controls: `BihLaw/Findings/Bih3378.lean`.

**The cantonal law** (Službene novine Bosansko-podrinjskog kantona Goražde 11/15):
* čl. 16 st. 1: 'Полицијска управа рјешењем ће забранити одржавање мирног окупљања ако: … ј) мирно окупљање није благовремено и уредно пријављено.' Danger is a separate ground (тач. д). St. 2: the ban must be made 'најкасније 48 сати прије пријављеног почетка'.
  Unlike the law of Kanton Sarajevo, тач. ј does not say 'when notice is obligatory'; čl. 13 frees the same kinds of assemblies, and one freed from notice cannot be late, so the condition is read in.
* čl. 12 st. 2: notice 'најкасније пет дана прије почетка' (120 hours); st. 3: 'Изузетно …, а из нарочито оправданих разлога, … најкасније 72 сата прије почетка …, уз образложење'. No reason allows less than 72 hours.
* čl. 14 st. 6: an incomplete notice may be completed. Nothing cures a late one.
* čl. 22 тач. е lets a police officer ('је овлаштен') stop an assembly that was not notified. A power; the ban of čl. 16 is none.
* čl. 5 st. 1: 'Овим се Законом прописују ограничења слободе јавног окупљања која су нужна у демократском друштву …' describes the law's limits and gives the police no test (`Bih3378.no_collision_if_art5_is_a_condition` for the other reading).

**Two witnesses.** `conflict`: a notice 60 hours before, for an assembly in response to an event that had just happened. It is after the exceptional time too, so no reason helps, and there are twelve hours left for the ban. Here the Guide on Article 11, § 111,
supports the hypothesis: the law must make allowance for an immediate response to a current event. `conflict_four_days`: the weaker case of BIH-3378.
-/

namespace BihLaw.Findings.Bih3380

open BihLaw BihLaw.Findings.Bih3377 BihLaw.Findings.Bih3378

def bpkSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о јавном окупљању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/15", article := "čl. 16 st. 1 tač. j, čl. 12 st. 2 i 3" }

/-- Čl. 16 st. 1 tač. j with čl. 12 st. 2 (five days) and st. 3 (72 hours). -/
def ban : Norm Gathering Stopped := lateNoticeBan bpkSource 120 72

/-- The witness in words: something happens in Goražde that moves people at once. One of them sends a complete notice for a quiet assembly in the square 60 hours later. No notice of that event could have come earlier. Nobody is in danger. Čl. 16 st. 1 tač. j has the
police ban it. If the ban is not necessary in a democratic society in this case, čl. 11 of the Convention forbids it. -/
theorem conflict (h : ¬ necessary.Holds (lateWitness 60 true)) : GenuineConflict ban freedom :=
  conflict_of "Bosansko-podrinjski" bpkSource rfl (by decide) (by decide) h

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds (lateWitness 60 true)) : GenuineConflict ban freedomCovenant :=
  conflict_covenant_of "Bosansko-podrinjski" bpkSource rfl (by decide) (by decide) h

/-- A notice four days before, without reasons, for an assembly that could have been notified in time. -/
theorem conflict_four_days (h : ¬ necessary.Holds (lateWitness 96 false)) : GenuineConflict ban freedom :=
  conflict_of "Bosansko-podrinjski" bpkSource rfl (by decide) (by decide) h

/-- Under 72 hours no reason helps, however good: the ban applies to every such notice that leaves time for it. -/
theorem no_reason_helps (s : Gathering) (n : Nat) (he : s.exempt = false) (hn : s.notice = some n) (h48 : 48 ≤ n) (h72 : n < 72) : ban.applies s := by
  refine Norm.applies_of_no_exceptions rfl ⟨he, n, hn, h48, ?_⟩
  intro ⟨ht, _⟩
  rcases ht with ht | ht
  · omega
  · have := ht.1
    omega

end BihLaw.Findings.Bih3380
