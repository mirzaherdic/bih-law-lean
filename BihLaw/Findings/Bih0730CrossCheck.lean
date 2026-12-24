import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0730, cross-check (MH-1122)

Second formalization, written without reading `BihLaw.Findings.Bih0730` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text of the Закон о средњем образовању и одгоју of
Bosansko-podrinjski kanton Goražde (10/11, 5/16, 9/20, 4/24, 6/25) in `corpus/`.

**The texts.**

* čl. 117a st. 1 (inserted by 4/24): "Радник школе привремено се суспендује са послова и радних задатака које врши ако
  је против њега покренут кривични поступак за дјела из члана 120. став (1) овог Закона, до окончања кривичног
  поступка."
* čl. 120, whole, one unnumbered paragraph: "Наставници и стручни сарадници имају право и дужност да организују и
  обављају непосредан образовно-одгојни рад, прате, подстичу и помажу развој ученика, стручно се усавршавају и
  извршавају друге задатке утврђене овим Законом и правилима школе."
* čl. 117 st. 1 lists offences ("кривично дјело против уставног поретка, против живота и тијела, …"); čl. 144 st. 1
  suspends the director "за кривична дјела из члана 117. став (1), овог Закона".

**The reading.** "дјела из члана 120. став (1)" for which criminal proceedings are brought are criminal offences
(st. 2 of the same article says so: "кривично дјело из члана 120. став (1)") that the paragraph names. "став (1)" is
read generously as the only paragraph. It names teaching, following pupils, training: things a teacher has the right
and duty to do, none of them an offence.

**Reading not taken** (`breach_reading_live`): an offence committed by breaching the duties of čl. 120. The words are
"дјела из члана", not breaches of duties from it; čl. 144 st. 1 and čl. 136 tač. а use the same form for offences an
article lists; and breaches of duty have their own ground in čl. 117a st. 2 ("тежу повреду радне дужности").
-/

namespace BihLaw.Findings.Bih0730CrossCheck

open BihLaw

/-- What a paragraph of the act may name as a deed. -/
inductive Djelo where
  /-- an offence of a group listed in čl. 117 st. 1 -/
  | saPopisa117
  /-- any other criminal offence -/
  | drugoKrivicno
  /-- čl. 120: "непосредан образовно-одгојни рад" -/
  | odgojnoObrazovniRad
  /-- čl. 120: "прате, подстичу и помажу развој ученика" -/
  | pracenjeUcenika
  /-- čl. 120: "стручно се усавршавају" -/
  | usavrsavanje
  /-- čl. 120: "друге задатке утврђене овим Законом и правилима школе" -/
  | drugiZadaci
  deriving DecidableEq, Repr

/-- Whether the deed is a criminal offence. -/
def Djelo.krivicno : Djelo → Bool
  | .saPopisa117 | .drugoKrivicno => true
  | _ => false

/-- What čl. 117 st. 1 names. -/
def clan117 : List Djelo := [.saPopisa117]

/-- What čl. 120 names, in its order. -/
def clan120 : List Djelo := [.odgojnoObrazovniRad, .pracenjeUcenika, .usavrsavanje, .drugiZadaci]

/-- A person against whom criminal proceedings are brought and not yet ended. -/
structure Postupak where
  /-- "Радник школе" -/
  radnikSkole : Bool
  djelo : Djelo
  /-- criminal proceedings are brought only for a criminal offence -/
  zaKrivicnoDjelo : djelo.krivicno = true
  /-- the offence is also a breach of a duty of čl. 120 (used only by the reading not taken) -/
  krsiDuznost120 : Bool

/-- What the school does while the proceedings last. -/
inductive Mjera where
  | suspendovan
  | radi
  deriving DecidableEq, Repr

/-- čl. 117a st. 1 for the proceedings `za` selects. Conditions: a worker of the school, and proceedings brought for
such deeds. Consequence: suspended until they end. -/
def pravilo (za : Postupak → Prop) : Norm Postupak Mjera :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
        act := "Закон о средњем образовању и одгоју"
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25"
        article := "čl. 117a st. 1" }
    enacted := 20240508
    scope := fun s => s.radnikSkole = true ∧ za s
    deontic := .duty fun _ c => c = .suspendovan }

/-- The rule as printed: "за дјела из члана 120. став (1)". -/
def rule : Norm Postupak Mjera := pravilo fun s => s.djelo ∈ clan120

/-- čl. 120 names no criminal offence. -/
theorem clan120_bez_krivicnih : ∀ d ∈ clan120, d.krivicno = false := by decide

/-- No criminal proceedings are for a deed čl. 120 names, so the mandatory suspension applies to nobody. -/
theorem defect : DeadRule rule := by
  intro s h
  have hn := clan120_bez_krivicnih s.djelo h.2
  rw [s.zaKrivicnoDjelo] at hn
  cases hn

/-- Control: referring to čl. 117 st. 1, as čl. 144 st. 1 does for the director, the rule is live. -/
theorem repaired_live : ¬ DeadRule (pravilo fun s => s.djelo ∈ clan117) :=
  not_deadRule_of_scope (s := (⟨true, .saPopisa117, rfl, false⟩ : Postupak)) ⟨rfl, by decide⟩

/-- The reading not taken (offences that breach a duty of čl. 120) would be live. -/
theorem breach_reading_live : ¬ DeadRule (pravilo fun s => s.krsiDuznost120 = true) :=
  not_deadRule_of_scope (s := (⟨true, .drugoKrivicno, rfl, true⟩ : Postupak)) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0730CrossCheck
