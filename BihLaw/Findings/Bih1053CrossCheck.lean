import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1053, cross-check (MH-1215)

Second formalization, written without reading `BihLaw.Findings.Bih1053` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1215 and the text in `corpus/` of Zeničko-dobojski kanton's Zakon o
osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje (11/97, 2/98, 11/98, "ZDK") and the Federation's
Zakon o zdravstvenom osiguranju (30/97 to 61/22, "ZZO").

**The question both answer**: which extended health insurance ('prošireno zdravstveno osiguranje') the governing board
of the ZDK institute carries out. ZDK: the one 'utvrđeno aktom Vlade'. ZZO: one 'ako je utvrđeno odlukom zakonodavnog
tijela kantona'.

**'Ako' is a condition, not an example.** ZZO čl. 8 gives the introduction of extended insurance to the canton's
legislature ('zakonodavno tijelo kantona može uvesti'), and by čl. 77 st. 1 its own decision fixes the kinds of care,
the contribution, the conditions of joining and the way the insurance is run. Nothing in ZZO lets the cantonal
government introduce it. So without the legislature's decision the board has no extended insurance to carry out.

**Vlada is not the legislature.** ZDK čl. 11 defines 'Vlada' as the Government of the canton, and ZDK čl. 23 st. 3 names
the 'Skupština Kantona' where it means the Assembly.

**Where nothing collides.** If the Assembly has decided and the Government also adopted an act for the same insurance,
carrying it out honours both (`no_collision_with_decision`). The conflict is the case of a Government act alone.

ZZO čl. 128 (earlier regulations on health insurance cease to apply on 2. 1. 1998) is not read as repealing the ZDK
law: ZZO presupposes the cantonal institutes and the Assembly amended the ZDK law after that day (2/98, in čl. 15 too;
11/98) and kept this item.
-/

namespace BihLaw.Findings.Bih1053CrossCheck

open BihLaw

/-- An extended health insurance scheme before the governing board of the ZDK institute. -/
structure Situation where
  /-- the day, `YYYYMMDD` -/
  day : Nat
  /-- determined by an act of the Government of the canton -/
  byGovernmentAct : Bool
  /-- introduced and determined by a decision of the canton's legislature (ZZO čl. 8, čl. 77 st. 1) -/
  byAssemblyDecision : Bool
  deriving DecidableEq, Repr

/-- Whether the governing board carries the scheme out. -/
structure Conduct where
  carriesOut : Bool
  deriving DecidableEq, Repr

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje"
    gazette := "Službene novine Zeničko-dobojskog kantona 11/97, 2/98, 11/98", article }

def zzo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- ZDK čl. 15 st. 1 alineja 9: "Upravni odbor Zavoda: … sprovodi prošireno zdravstveno osiguranje utvrđeno aktom
Vlade". A scheme the Government determined is to be carried out; on others the item is silent. In force on the eighth
day after 18. 8. 1997 (čl. 27). -/
def governmentScheme : Norm Situation Conduct :=
  { source := zdk "čl. 15 st. 1 alineja 9"
    enacted := 19970826
    scope := fun s => 19970826 ≤ s.day ∧ s.byGovernmentAct = true
    deontic := .duty fun _ c => c.carriesOut = true }

/-- ZZO čl. 103 st. 1 alineja 8: "Upravni odbor kantonalnog zavoda osigurana: … provodi prošireno zdravstveno osiguranje
ako je utvrđeno odlukom zakonodavnog tijela kantona", with čl. 8 ("zakonodavno tijelo kantona može uvesti prošireno
zdravstveno osiguranje") and čl. 77 st. 1 ("Ukoliko zakonodavno tijelo kantona, saglasno članu 8. ovog zakona uvede
prošireno zdravstveno osiguranje, odlukom će odrediti vidove zdravstvene zaštite …"). The board carries a scheme out if
the legislature's decision determined it, and only then. In force on the eighth day after 25. 12. 1997 (čl. 129). -/
def assemblyScheme : Norm Situation Conduct :=
  { source := zzo "čl. 103 st. 1 alineja 8; čl. 8; čl. 77 st. 1"
    enacted := 19980102
    scope := fun s => 19980102 ≤ s.day
    deontic := .duty fun s c => c.carriesOut = true ↔ s.byAssemblyDecision = true }

/-- A scheme determined by a Government act, on which the Assembly has decided nothing. -/
def witness : Situation := { day := 20261224, byGovernmentAct := true, byAssemblyDecision := false }

/-- Witness: the Government of the canton determines an extended health insurance by its act; the Assembly has adopted
no decision. The ZDK law tells the governing board to carry it out; the Federation's law lets the board carry out only
what the legislature's decision determined. The laws belong to different legal orders and neither yields. -/
theorem conflict : GenuineConflict governmentScheme assemblyScheme := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl (by simp [assemblyScheme, witness]), ?_⟩,
    unsettled_of_order_ne (by simp [governmentScheme, assemblyScheme, zdk, zzo]) id id⟩
  intro c ⟨hg, ha⟩
  have e : false = true := ha.1 hg
  cases e

/-- Where the Assembly's decision determined the scheme, nothing collides: carrying it out honours both laws. -/
theorem no_collision_with_decision {s : Situation} (h : s.byAssemblyDecision = true) :
    ¬ Collide governmentScheme assemblyScheme s :=
  fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => h, fun _ => rfl⟩

end BihLaw.Findings.Bih1053CrossCheck
