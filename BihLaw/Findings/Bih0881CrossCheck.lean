import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0881, cross-check (MH-1160)

Second formalization, written without reading `BihLaw.Findings.Bih0881` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in `corpus/canton-10/zakon-o-zdravstvenoj-zastiti/` (11/05,
10/22) and `corpus/fbih/zakon-o-zdravstvenoj-zastiti/` (46/10, 75/13).

**The texts.**

* HBŽ čl. 127 st. 1: "Novčanom kaznom u iznosu od 500 do 2.000 KM, kaznit će se za prekršaj zdravstvena ustanova ako: …
  - prestane obavljati zdravstvenu djelatnost suprotno odredbi članka 47. federalnog Zakona;". St. 2 fines the responsible
  person for the offence of st. 1.
* HBŽ čl. 33 st. 1: "… Zakona o zdravstvenoj zaštiti Federacije Bosne i Hercegovine (u daljem tekstu federalni Zakon)": the
  law is defined by its title, without a gazette.
* FBiH čl. 47: st. 1 "Dozvoljene su samo one metode i postupci alternativne medicine koji: 1) ne štete zdravlju; 2) … ne
  odvraćaju od upotrebe za njega korisnih zdravstvenih usluga; 3) se izvode u skladu sa priznatim standardima …"; st. 2 only
  health workers with a cantonal permit may perform them; st. 3 the federal minister's rulebook; st. 4 supervision by the
  cantonal ministry; st. 5 the licence rules apply to the workers who perform them.
* FBiH čl. 60 (control): when an institution "prestaje sa radom" (st. 1) and who decides (st. 2).
* FBiH čl. 248 st. 1: "Danom stupanja na snagu ovog zakona prestaje primjena Zakona o zdravstvenoj zaštiti ("Službene
  novine Federacije BiH", broj 29/97)".

**Readings.** `federalni Zakon` is the federal law of that title in force when the act is judged, so 46/10; the situations
are acts since it entered into force. The cantonal law was written under 29/97, and its other references (čl. 33 st. 1 to
federal čl. 37, čl. 89 to čl. 114, čl. 93 to čl. 37 st. 2 and 3) do not fit 46/10 either; 10/22 left them as they were. So
the reference was most likely meant for a rule of 29/97, whose text is not in `corpus/` and is not described here. 29/97 no
longer applies. Only a reading that keeps its čl. 47 alive inside the cantonal offence after 2010 would give the offence a
case; that needs words the cantonal law does not have, and is neither proved nor refuted here.
-/

namespace BihLaw.Findings.Bih0881CrossCheck

open BihLaw

/-- What a health institution does. -/
inductive Radnja where
  /-- it ceases to perform health activity; `osnov`: a ground of FBiH čl. 60 st. 1 exists; `odluka`: the owner's or the
  minister's decision of st. 2 was made -/
  | prestanak (osnov odluka : Bool)
  /-- a method of alternative medicine is performed in it: the three conditions of čl. 47 st. 1, the permit of st. 2, the
  licence of st. 5 -/
  | alternativnaMetoda (neSteti neOdvraca poStandardima dozvola licenca : Bool)
  | drugo
  deriving Repr, DecidableEq

/-- An act judged under the cantonal offence since 46/10 entered into force. -/
structure Situation where
  zdravstvenaUstanova : Bool
  radnja : Radnja
  /-- the day of the act, `YYYYMMDD` -/
  dan : Nat
  uPrimjeni : 20100810 ≤ dan

def Radnja.jePrestanak : Radnja → Prop
  | .prestanak _ _ => True
  | _ => False

/-- Contrary to čl. 47: an alternative method that is not allowed (st. 1), or is performed without a permit (st. 2) or a
licence (st. 5). St. 3 and 4 address the federal minister and the cantonal ministry. -/
def suprotno47 : Radnja → Prop
  | .alternativnaMetoda n o p d l => n = false ∨ o = false ∨ p = false ∨ d = false ∨ l = false
  | _ => False

/-- Contrary to čl. 60: a cessation without a ground or without the decision. -/
def suprotno60 : Radnja → Prop
  | .prestanak osnov odluka => osnov = false ∨ odluka = false
  | _ => False

/-- HBŽ čl. 127 st. 1 alineja 6, the federal article it names left as a parameter: a health institution; it ceases to
perform health activity; the cessation is contrary to that article. The consequence is the fine in KM. -/
def prekrsaj (suprotno : Radnja → Prop) : Norm Situation Nat :=
  { source :=
      { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article := "čl. 127 st. 1 alineja 6" }
    enacted := 20051228
    scope := fun s => s.zdravstvenaUstanova = true ∧ s.radnja.jePrestanak ∧ suprotno s.radnja
    deontic := .duty fun _ kazna => 500 ≤ kazna ∧ kazna ≤ 2000 }

/-- The rule as printed. -/
def rule : Norm Situation Nat := prekrsaj suprotno47

/-- Čl. 47 asks something only of those who perform alternative medicine; ceasing an activity is never contrary to it. So
no institution, and no responsible person through st. 2, can commit the offence. -/
theorem defect : DeadRule rule := by
  intro ⟨_, r, _, _⟩ ⟨_, hp, hs⟩
  cases r with
  | prestanak => exact hs
  | alternativnaMetoda => exact hp
  | drugo => exact hp

/-- Control: čl. 47 can be breached, by a method performed without a permit. -/
theorem cl47_moze_se_prekrsiti : suprotno47 (.alternativnaMetoda true true true false true) :=
  Or.inr (Or.inr (Or.inr (Or.inl rfl)))

/-- Control: with čl. 60 in place of čl. 47 the offence is live (a closure without the owner's decision). -/
theorem repaired_live : ¬ DeadRule (prekrsaj suprotno60) :=
  not_deadRule_of_scope (s := (⟨true, .prestanak true false, 20260101, by decide⟩ : Situation))
    ⟨rfl, trivial, Or.inr rfl⟩

end BihLaw.Findings.Bih0881CrossCheck
