import BihLaw.Findings.Bih2667

/-!
# BIH-2670: the assembly must dismiss a member of the independent board for the police commissioner who is convicted of a criminal offence (KS Zakon o unutrašnjim poslovima čl. 31 st. 1 tač. a, čl. 27 tač. f) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1936, with BIH-2667, whose module (`BihLaw/Findings/Bih2667.lean`) holds the federal norm with its quotes, the member, the measure, the shape
of the cantonal duty, the common questions, the priority question and the readings not taken.

**The cantonal law.** Zakon o unutrašnjim poslovima Kantona Sarajevo, Službene novine Kantona Sarajevo 1/16 (7. 1. 2016) with its amendments to 18/26, in force
15. 1. 2016.
* čl. 31 st. 1: 'Skupština Kantona će smijeniti člana Nezavisnog odbora ako: a) prestane ispunjavati bilo koji od uslova na osnovu kojih je imenovan za
  člana Nezavisnog odbora, …'
* čl. 31 st. 4, 5: the commission 'je dužna provjeriti navode' within 15 days and, if it finds the reason, 'odmah pokreće postupak smjene'.
* čl. 27: 'Član Nezavisnog odbora može biti svako lice koje: … f) nije osuđivano za krivično djelo, …'
* čl. 25 st. 3: the board 'je nezavisno tijelo Skupštine Kantona'; čl. 29 st. 1: four years.

A person convicted before the appointment falls under the bar on becoming a member (BIH-1798), not under this duty.
-/

namespace BihLaw.Findings.Bih2670

open BihLaw Bih1792 Bih2667

/-- KS čl. 31 st. 1 tač. a with čl. 27 tač. f (quoted above). Conditions: those of `Bih2667.dismissal`, the ground put to the assembly by its commission. -/
def cantonal : Norm Member Measure :=
  dismissal { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o unutrašnjim poslovima Kantona Sarajevo",
              gazette := "Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26",
              article := "čl. 31 st. 1 tač. a" } 20160115 true

/-- The witness in words: a member without convictions when appointed is fined for theft (KZ čl. 286 st. 1 allows a fine) and the judgment becomes final during
the mandate. Čl. 31 st. 1 tač. a orders the assembly to dismiss them because of the conviction; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no such consequence
follow a fine. -/
theorem conflict : GenuineConflict federal cantonal := ⟨_, genuine_after_fine "Sarajevo" rfl⟩

/-- The same after a suspended sentence for theft (KZ čl. 62 st. 3). -/
theorem conflict_suspended : GenuineConflictAt federal cantonal (onFinality .suspended) := genuine_after_suspended "Sarajevo" rfl

end BihLaw.Findings.Bih2670
