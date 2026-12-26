import BihLaw.Findings.Bih2667

/-!
# BIH-2673: the assembly must dismiss a member of the independent board for the police commissioner who is convicted of a criminal offence (ZDK Zakon o unutrašnjim poslovima čl. 32 st. 1 tač. a, čl. 26 tač. f) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1936, with BIH-2667, whose module (`BihLaw/Findings/Bih2667.lean`) holds the federal norm with its quotes, the member, the measure, the shape
of the cantonal duty, the common questions, the priority question and the readings not taken.

**The cantonal law.** Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona, Službene novine Zeničko-dobojskog kantona 13/18 (27. 9. 2018) with its amendments to 8/23, in force
5. 10. 2018, applied from 1. 1. 2019 (čl. 90).
* čl. 32 st. 1: 'Skupština Kantona razrješava dužnosti člana Nezavisnog odbora u sljedećim slučajevima i to: a) ako prestane ispunjavati bilo koji od uslova na
  osnovu kojih je imenovan za člana Nezavisnog odbora; …'
* čl. 26: 'Član Nezavisnog odbora mora ispunjavati sljedeće uslove: … f) da nije osuđivan za krivično djelo; …'
* čl. 24 st. 1: the board 'je tijelo Skupštine Kantona'; čl. 28 st. 1: four years.
* čl. 28 st. 5: appointment and dismissal follow the federal Zakon o ministarskim, vladinim i drugim imenovanjima (12/03, 34/03 and 11/13 as cited there); its
  čl. 14 ('Razrješenje') is deleted, so it adds no condition.

'Razrješava dužnosti' is read as a duty: the present tense orders, as 'će' does in the other cantons; 'mora ispunjavati' (čl. 26) makes the conditions binding;
the law has no 'može' for this decision, no secret ballot and no assessment of fitness. Čl. 32 gives no commission a part, so the proposal is no condition here
(`byCommission` is false). With BIH-2668 this is the weakest wording of the group; the finding says so.

A person convicted before the appointment falls under the bar on becoming a member (BIH-1804), not under this duty.
-/

namespace BihLaw.Findings.Bih2673

open BihLaw Bih1792 Bih2667

/-- ZDK čl. 32 st. 1 tač. a with čl. 26 tač. f (quoted above). Conditions: those of `Bih2667.dismissal`; no part of a commission. -/
def cantonal : Norm Member Measure :=
  dismissal { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona",
              gazette := "Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23",
              article := "čl. 32 st. 1 tač. a" } 20181005 false

/-- The witness in words: a member without convictions when appointed is fined for theft (KZ čl. 286 st. 1 allows a fine) and the judgment becomes final during
the mandate. Čl. 32 st. 1 tač. a orders the assembly to dismiss them because of the conviction; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no such consequence
follow a fine. -/
theorem conflict : GenuineConflict federal cantonal := ⟨_, genuine_after_fine "Zeničko-dobojski" rfl⟩

/-- The same after a suspended sentence for theft (KZ čl. 62 st. 3). -/
theorem conflict_suspended : GenuineConflictAt federal cantonal (onFinality .suspended) := genuine_after_suspended "Zeničko-dobojski" rfl

end BihLaw.Findings.Bih2673
