import BihLaw.Findings.Bih2667

/-!
# BIH-2668: the assembly must dismiss a member of the independent board for the police commissioner who is convicted of a criminal offence (BPK Zakon o unutrašnjim poslovima čl. 30 st. 1 tač. a, čl. 26 tač. f) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1936, with BIH-2667, whose module (`BihLaw/Findings/Bih2667.lean`) holds the federal norm with its quotes, the member, the measure, the shape
of the cantonal duty, the common questions, the priority question and the readings not taken.

**The cantonal law.** Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde, Službene novine Bosansko-podrinjskog kantona Goražde 6/15 (25. 6. 2015), in force
3. 7. 2015.
* čl. 30 st. 1: 'Skupština smjenjuje člana Nezavisnog odbora ako: a) prestane ispunjavati bilo koji od uvjeta iz člana 26. ovog Zakona, …'
* čl. 30 st. 4, 5: the commission 'je dužna ispitati razloge' within 15 days and, if it finds one, 'odmah predlaže Skupštini njegovu smjenu'.
* čl. 26: 'Član Nezavisnog odbora može biti svako lice koje: … f) nije osuđivano za krivično djelo, …'
* čl. 24 st. 2: the board 'je nezavisno tijelo Skupštine Kantona'; čl. 28 st. 2: four years.

'Smjenjuje' is read as a duty: the present tense orders, as 'će' does in the other cantons; the law has no 'može' for this decision, no secret ballot and no
assessment of fitness, and the commission must propose the dismissal at once. The words 'kada Skupština donese odluku o smjeni' (st. 5) say when the search for a
new member starts, not that the assembly may refuse. With BIH-2673 this is the weakest wording of the group; the finding says so.

A person convicted before the appointment falls under the bar on becoming a member (BIH-1795), not under this duty.
-/

namespace BihLaw.Findings.Bih2668

open BihLaw Bih1792 Bih2667

/-- BPK čl. 30 st. 1 tač. a with čl. 26 tač. f (quoted above). Conditions: those of `Bih2667.dismissal`, the ground put to the assembly by its commission. -/
def cantonal : Norm Member Measure :=
  dismissal { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde",
              gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/15",
              article := "čl. 30 st. 1 tač. a" } 20150703 true

/-- The witness in words: a member without convictions when appointed is fined for theft (KZ čl. 286 st. 1 allows a fine) and the judgment becomes final during
the mandate. Čl. 30 st. 1 tač. a orders the assembly to dismiss them because of the conviction; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no such consequence
follow a fine. -/
theorem conflict : GenuineConflict federal cantonal := ⟨_, genuine_after_fine "Bosansko-podrinjski" rfl⟩

/-- The same after a suspended sentence for theft (KZ čl. 62 st. 3). -/
theorem conflict_suspended : GenuineConflictAt federal cantonal (onFinality .suspended) := genuine_after_suspended "Bosansko-podrinjski" rfl

end BihLaw.Findings.Bih2668
