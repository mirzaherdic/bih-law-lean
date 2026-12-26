import BihLaw.Findings.Bih2667

/-!
# BIH-2669: the assembly must dismiss a member of the independent board for the police director who is convicted of a criminal offence (Posavina Zakon o unutarnjim poslovima čl. 32 st. 1 tač. a, čl. 28 tač. g) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1936, with BIH-2667, whose module (`BihLaw/Findings/Bih2667.lean`) holds the federal norm with its quotes, the member, the measure, the shape
of the cantonal duty, the common questions, the priority question and the readings not taken.

**The cantonal law.** Zakon o unutarnjim poslovima Županije Posavske, Narodne novine Županije Posavske 14/21 (5. 10. 2021), in force
13. 10. 2021.
* čl. 32 st. 1: 'Skupštinaće' (so printed) 'razriješiti člana Neovisnog odbora prije isteka mandata u slučajevima ako: a) prestane ispunjavati bilo koji od
  uvjeta na temelju kojih je imenovan za člana Neovisnog odbora; …'
* čl. 32 st. 4, 5: the commission 'je dužna provjeriti navode' within 15 days and, if it finds the reason, 'odmah pokreće postupak razrješenja'.
* čl. 28: 'Član Neovisnog odbora može biti svaka osoba: … g) koja nije osuđivana za kazneno djelo; h) protiv koje nije pokrenut kazneni postupak i potvrđena
  optužnica …'
* čl. 26 st. 3: the board 'je neovisno tijelo Skupštine'; čl. 30 st. 1: four years.

A person convicted before the appointment falls under the bar on becoming a member (BIH-1796), not under this duty.
-/

namespace BihLaw.Findings.Bih2669

open BihLaw Bih1792 Bih2667

/-- Posavina čl. 32 st. 1 tač. a with čl. 28 tač. g (quoted above). Conditions: those of `Bih2667.dismissal`, the ground put to the assembly by its commission. -/
def cantonal : Norm Member Measure :=
  dismissal { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o unutarnjim poslovima Županije Posavske",
              gazette := "Narodne novine Županije Posavske 14/21",
              article := "čl. 32 st. 1 tač. a" } 20211013 true

/-- The witness in words: a member without convictions when appointed is fined for theft (KZ čl. 286 st. 1 allows a fine) and the judgment becomes final during
the mandate. Čl. 32 st. 1 tač. a orders the assembly to dismiss them because of the conviction; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no such consequence
follow a fine. -/
theorem conflict : GenuineConflict federal cantonal := ⟨_, genuine_after_fine "Posavski" rfl⟩

/-- The same after a suspended sentence for theft (KZ čl. 62 st. 3). -/
theorem conflict_suspended : GenuineConflictAt federal cantonal (onFinality .suspended) := genuine_after_suspended "Posavski" rfl

end BihLaw.Findings.Bih2669
