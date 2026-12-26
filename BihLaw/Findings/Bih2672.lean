import BihLaw.Findings.Bih2667

/-!
# BIH-2672: the assembly must dismiss a member of the independent board for the police director who is convicted of a criminal offence (USK Zakon o unutrašnjim poslovima čl. 34 st. 1 tač. a, čl. 30 st. 1 tač. f) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1936, with BIH-2667, whose module (`BihLaw/Findings/Bih2667.lean`) holds the federal norm with its quotes, the member, the measure, the shape
of the cantonal duty, the common questions, the priority question and the readings not taken.

**The cantonal law.** Zakon o unutrašnjim poslovima Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 13/16 (1. 9. 2016) with its amendments to 8/24, in force
9. 9. 2016.
* čl. 34 st. 1: 'Skupština Kantona će razriješiti člana Nezavisnog odbora ako: a) prestane ispunjavati bilo koji od uslova na osnovu kojih je imenovan za
  člana Nezavisnog odbora; …'
* čl. 34 st. 4, 5: the commission 'je dužna provjeriti navode' within 15 days and, if it finds the reason, 'odmah pokreće postupak razrješenja'.
* čl. 30 st. 1: 'Član Nezavisnog odbora može biti svako lice koje: … f) nije osuđivano za krivično djelo; …'
* čl. 28 st. 3: the board 'je nezavisno tijelo Skupštine Kantona'; čl. 32 st. 1: four years.

A person convicted before the appointment falls under the bar on becoming a member (BIH-1801), not under this duty.
-/

namespace BihLaw.Findings.Bih2672

open BihLaw Bih1792 Bih2667

/-- USK čl. 34 st. 1 tač. a with čl. 30 st. 1 tač. f (quoted above). Conditions: those of `Bih2667.dismissal`, the ground put to the assembly by its commission. -/
def cantonal : Norm Member Measure :=
  dismissal { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona",
              gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24",
              article := "čl. 34 st. 1 tač. a" } 20160909 true

/-- The witness in words: a member without convictions when appointed is fined for theft (KZ čl. 286 st. 1 allows a fine) and the judgment becomes final during
the mandate. Čl. 34 st. 1 tač. a orders the assembly to dismiss them because of the conviction; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no such consequence
follow a fine. -/
theorem conflict : GenuineConflict federal cantonal := ⟨_, genuine_after_fine "Unsko-sanski" rfl⟩

/-- The same after a suspended sentence for theft (KZ čl. 62 st. 3). -/
theorem conflict_suspended : GenuineConflictAt federal cantonal (onFinality .suspended) := genuine_after_suspended "Unsko-sanski" rfl

end BihLaw.Findings.Bih2672
