import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0975: expert council of the UKC Tuzla, made up of the directors of the organisational units (TK founder law of the UKC čl. 19 st. 2) vs 'uz ravnopravnu zastupljenost oba pola' (FBiH Zakon o zdravstvenoj zaštiti čl. 73 st. 2)

Canton: Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla (Službene novine
Tuzlansko-podrinjskog kantona 9/97, 1/98; Službene novine Tuzlanskog kantona 6/02; čl. 19 is the text of 6/02).
Federation: Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13). Formalized in MH-889.

On which days do both govern the council?

* Federal čl. 234 st. 3–4 does not postpone čl. 73. St. 3 is about who exercises the founder's rights; st. 4 about the
  'organe upravljanja, rukovođenja i nadzora' that a government or council of the founder appoints from the takeover. The
  expert council is the director's advisory organ (čl. 73 st. 1; cantonal čl. 19 st. 1) and the director appoints it.
  For the institution's organisation the transitional rule is čl. 237: clinical institutions that were teaching bases
  had 36 months from the entry into force to align it (st. 4), others 24 (st. 1). The federal law was published on
  2 August 2010 and entered into force on the eighth day, 10 August 2010 (čl. 249); the longer period ended on
  10 August 2013.
* Čl. 19 st. 2 in the text of 6/02 governs from 21 May 2002; no law repeals it. TK Zakon o zdravstvenoj zaštiti 12/25
  (in force 21 August 2025) repeats the federal rule in čl. 67 st. (2), but gives the UKC 36 months to align its
  organisation (čl. 221 st. (2)), so until 21 August 2028 at least the earlier organisation may stand. After that day
  the cantonal norm is not claimed here. The collision does not depend on this reading: it was there before 12/25
  (`conflict_before_12_25`).

Two legal orders, neither article defers to the other: `unsettled_of_order_ne`. No constitutional priority clause is
encoded (as in BIH-0458).

Readings, each the weakest that the words bear, so that the collision holds on any stricter one.
* 'čine ga direktori organizacionih jedinica': only directors of organisational units are members; whether all of them
  must be is left open.
* 'ravnopravna zastupljenost oba pola' is not defined; it is encoded as its minimum, at least one member of each sex.
-/

namespace BihLaw.Findings.Bih0975

open BihLaw

/-- The appointment of the expert council of the UKC Tuzla. -/
structure Situation where
  /-- The day, `YYYYMMDD`. -/
  day : Nat
  /-- Men among the directors of the organisational units (the governing board appoints them, čl. 16). -/
  unitDirectorsMen : Nat
  /-- Women among them. -/
  unitDirectorsWomen : Nat
  /-- The founder's rights are taken over and the UKC is brought into line with TK 12/25 (čl. 221 st. (2), (3)); added
  after the cross-check (MH-1189). -/
  takenOverAndAligned : Bool := false
  deriving Repr

/-- The council the director appoints. -/
structure Council where
  /-- Unit directors who are men. -/
  directorsMen : Nat
  /-- Unit directors who are women. -/
  directorsWomen : Nat
  /-- Other men. -/
  othersMen : Nat
  /-- Other women. -/
  othersWomen : Nat
  /-- The members were proposed by the heads of the organisational units. -/
  proposedByHeads : Bool
  deriving DecidableEq, Repr

def cantonSrc : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla",
    gazette := "Službene novine Tuzlansko-podrinjskog kantona 9/97, 1/98; Službene novine Tuzlanskog kantona 6/02",
    article := "čl. 19 st. 2" }

def federalSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 73 st. 2" }

/-- Čl. 19 st. 2 (6/02 čl. 8): "Stručno vijeće imenuje direktor i čine ga direktori organizacionih jedinica."

Conditions encoded: the UKC (the situation type), a day from 21 May 2002 until the end of the alignment period of TK 12/25
čl. 221 st. (2), and before the takeover and alignment of st. (3) ("До преузимања оснивачких права као и усклађивања"),
which may come earlier (condition added in MH-1189). Compliant: the members are taken from the existing directors of units, nobody else. -/
def cantonal : Norm Situation Council :=
  { source := cantonSrc
    enacted := 20020521
    scope := fun s => 20020521 ≤ s.day ∧ s.day < 20280821 ∧ s.takenOverAndAligned = false
    deontic := .duty fun s c => c.directorsMen ≤ s.unitDirectorsMen ∧ c.directorsWomen ≤ s.unitDirectorsWomen ∧
      c.othersMen = 0 ∧ c.othersWomen = 0 }

/-- Čl. 73 st. 2: "Članove stručnog vijeća, na prijedlog šefova organizacionih jedinica zdravstvene ustanove, uz
ravnopravnu zastupljenost oba pola, imenuje direktor."

Conditions encoded: a health institution in the Federation (čl. 1; the UKC, the situation type), a day after the
alignment period of čl. 237 st. 4. Compliant: proposed by the heads, and at least one member of each sex. -/
def federal : Norm Situation Council :=
  { source := federalSrc
    enacted := 20100810
    scope := fun s => 20130810 ≤ s.day
    deontic := .duty fun _ c => c.proposedByHeads = true ∧ 1 ≤ c.directorsMen + c.othersMen ∧
      1 ≤ c.directorsWomen + c.othersWomen }

/-- On every day both govern (before the takeover and alignment), the norms collide when the unit directors are all of one sex. -/
theorem collide_of (s : Situation) (h1 : 20130810 ≤ s.day) (h2 : s.day < 20280821)
    (h3 : s.takenOverAndAligned = false)
    (hs : s.unitDirectorsMen = 0 ∨ s.unitDirectorsWomen = 0) : Collide cantonal federal s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨by omega, h2, h3⟩, Norm.applies_of_no_exceptions rfl h1, ?_⟩
  intro c ⟨⟨a, b, d, e⟩, ⟨_, f, g⟩⟩
  omega

/-- 1 December 2026, ten units, all directed by men. -/
def witness : Situation := ⟨20261201, 10, 0, false⟩

theorem unsettled : ¬ Settled cantonal federal ∧ ¬ Settled federal cantonal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness in words: on 1 December 2026 the director of the UKC Tuzla appoints the expert council; the directors of
all organisational units are men. Under čl. 19 st. 2 the council consists of directors of units, so of men only; under
federal čl. 73 st. 2, whose alignment period ended in 2013, both sexes must be represented. No council meets both. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide_of witness (by decide) (by decide) rfl (Or.inr rfl), unsettled⟩

/-- The same on 1 March 2025, before TK 12/25 existed: the collision does not rest on how its čl. 67 and 221 are read. -/
theorem conflict_before_12_25 : GenuineConflictAt cantonal federal ⟨20250301, 10, 0, false⟩ :=
  ⟨collide_of _ (by decide) (by decide) rfl (Or.inr rfl), unsettled⟩

/-- Control: with a man and a woman among the unit directors the encoded minimum can be met together with čl. 19 st. 2. -/
theorem no_collision_mixed (s : Situation) (hm : 1 ≤ s.unitDirectorsMen) (hw : 1 ≤ s.unitDirectorsWomen) :
    ¬ Collide cantonal federal s :=
  fun h => h.2.2 ⟨1, 1, 0, 0, true⟩ ⟨⟨hm, hw, rfl, rfl⟩, rfl, by decide, by decide⟩

/-- Control: during the federal alignment period nothing collides. -/
theorem no_collision_before_alignment (s : Situation) (h : s.day < 20130810) : ¬ Collide cantonal federal s := by
  intro hc
  have : 20130810 ≤ s.day := hc.2.1.1
  omega

end BihLaw.Findings.Bih0975
