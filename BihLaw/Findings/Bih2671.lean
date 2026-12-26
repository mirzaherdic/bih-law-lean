import BihLaw.Findings.Bih2667

/-!
# BIH-2671: the assembly must dismiss a member of the independent board for the police director who is convicted of a criminal offence (TK Zakon o unutarnjim poslovima čl. 29 st. 1 tač. a, čl. 25 st. 1 tač. e) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1936, with BIH-2667, whose module (`BihLaw/Findings/Bih2667.lean`) holds the federal norm with its quotes, the member, the measure, the shape
of the cantonal duty, the common questions, the priority question and the readings not taken.

**The cantonal law.** Zakon o unutarnjim poslovima Tuzlanskog kantona, Službene novine Tuzlanskog kantona 4/10 (12. 4. 2010) with its amendments to 14/18, in force
20. 4. 2010.
* čl. 29 st. 1: 'Skupština Kantona će smijeniti člana Nezavisnog odbora, ako: a) prestane ispunjavati bilo koji od uvjeta na temelju kojih je imenovan za
  člana Nezavisnog odbora; …'
* čl. 29 st. 4, 5: the commission 'je dužna provjeriti navode' within 15 days and, if it finds the reason, 'odmah pokreće postupak izbora novog člana'.
* čl. 25 st. 1: 'Član Nezavisnog odbora može biti svaka osoba koja: … e) nije proglašena krivom za krivično djelo; …'
* čl. 23 st. 2: the board 'je tijelo Skupštine Kantona'; čl. 27 st. 1: four years.

'Proglašena krivom' (found guilty) is the wording of this canton alone. A judgment that fines, gives a suspended sentence or frees from punishment also finds
the person guilty, so it covers every case of `Convicted`. It would cover a court admonition too, left out here in favour of no conflict; only a final judgment is
claimed. KZ čl. 125 st. 7 makes the person 'neosuđivan' after deletion; whether they were still once 'proglašena krivom' is left open, and only the time
before is claimed. The bar on becoming a member with these words is in no other finding.
-/

namespace BihLaw.Findings.Bih2671

open BihLaw Bih1792 Bih2667

/-- TK čl. 29 st. 1 tač. a with čl. 25 st. 1 tač. e (quoted above). Conditions: those of `Bih2667.dismissal`, the ground put to the assembly by its commission. -/
def cantonal : Norm Member Measure :=
  dismissal { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o unutarnjim poslovima Tuzlanskog kantona",
              gazette := "Službene novine Tuzlanskog kantona 4/10, 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18, 14/18",
              article := "čl. 29 st. 1 tač. a" } 20100420 true

/-- The witness in words: a member without convictions when appointed is fined for theft (KZ čl. 286 st. 1 allows a fine) and the judgment becomes final during
the mandate. Čl. 29 st. 1 tač. a orders the assembly to dismiss them because of the conviction; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no such consequence
follow a fine. -/
theorem conflict : GenuineConflict federal cantonal := ⟨_, genuine_after_fine "Tuzlanski" rfl⟩

/-- The same after a suspended sentence for theft (KZ čl. 62 st. 3). -/
theorem conflict_suspended : GenuineConflictAt federal cantonal (onFinality .suspended) := genuine_after_suspended "Tuzlanski" rfl

end BihLaw.Findings.Bih2671
