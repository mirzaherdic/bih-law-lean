import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1617 (rejected): programme of measures for improving the state of space in Bosansko-podrinjski kanton: four years (FBiH decree čl. 23 st. 5) and one (čl. 54 st. 1)

Formalized in MH-1173.

* Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (FBiH) čl. 23 st. 5: "U skladu sa članom 11. Zakona o prostornom
  planiranju i korištenju zemljišta, nakon četiri godine radi se Izvještaj o stanju u prostoru. Na osnovu Izvještaja donosi se
  četvorogodišnji Program mjera za unapređenje stanja u prostoru".
* FBiH law čl. 11 st. 2: "O stanju prostora na teritoriju Federacije i kantona radi se, po isteku dvije godine od donošenja Prostornog
  plana Federacije, Izvještaj o stanju u prostoru (u daljnjem tekstu: Izvještaj)." čl. 12 st. 1: "Parlament na osnovu Izvještaja donosi
  četverogodišnji Program mjera za unapređenje stanja u prostoru Federacije".
* BPK Zakon o prostornom uređenju i građenju čl. 54 st. 1: "Skupština Kantona, odnosno predstavničko tijelo jedinice lokalne samouprave, na osnovu izvještaja donosi godišnji program mjera i aktivnosti za unapređenje stanja u prostoru (u daljem tekstu: program mjera), najkasnije do kraja marta tekuće godine za tu godinu".

**The decree's programme is the Federation's.** Its st. 5 is written 'u skladu sa članom 11.' of the law and uses the law's two defined
terms. The 'Izvještaj' of čl. 11 st. 2 is the one report made after the adoption of the Spatial Plan of the Federation; the programme
adopted 'na osnovu Izvještaja' is that of čl. 12 st. 1, with the same period and the same content (čl. 12 st. 2), adopted by the
Parliament. The law treats both as the Federation's: they are paid from its budget and published in its gazette (čl. 13 st. 3–4), and the
cantons only give an opinion on the programme (čl. 13 st. 1). The canton's programme rests on
another report, made every year by the canton's Ministry and the municipal services and submitted by the end of February (čl. 53), and the canton's
Assembly or the municipal council adopts it. That decree čl. 1 covers planning at all levels does not
change this: it says which planning documents the decree is about, and the law does not list the programme among them (čl. 6 st. 2). The
law does know a canton's programme, 'Programa mjera kantona', on which municipal plans rest (čl. 15 st. 1), and one for carrying out the canton's
plan (čl. 14 st. 3), but it sets no period for either and does not tie them to the report of čl. 11. So the two rules are about two programmes, on two reports, of different bodies (`not_genuine`).

**If st. 5 did reach a canton's programme** (it names no body, and stands among the rules on every spatial plan, čl. 10 to 26), both could still
be honoured: each rule orders a programme of a given period and neither forbids another (`not_genuine_if_reaches_cantons`), as with the
reports of BIH-1601. A collision needs a second reading on top: that the four-year programme is the only one (`conflict_if_reaches_and_only`).
The first is arguable, the second is not in the text.
-/

namespace BihLaw.Findings.Bih1617

open BihLaw

/-- The level whose body has a report on the state of its space before it and adopts a programme of measures on it. -/
inductive Level where
  | federation
  | canton
  | municipality
  deriving DecidableEq, Repr

/-- The programmes of measures for improving the state of space that the body of that level adopts on the report. -/
structure Programmes where
  /-- a programme for this many months is adopted -/
  adopted : Nat → Prop

/-- Decree čl. 23 st. 5, second sentence, with the reach given by `reach`. The content is a duty to adopt a programme for four years. -/
def decreeFor (reach : Level → Prop) : Norm Level Programmes :=
  { source := { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata",
                gazette := "Službene novine Federacije BiH 63/04, 50/07, 84/10", article := "čl. 23 st. 5" }
    scope := reach
    deontic := .duty fun _ p => p.adopted 48 }

/-- The decree as read here: the programme of the Federation (law čl. 11 st. 2, čl. 12 st. 1, quoted above). -/
def decree : Norm Level Programmes := decreeFor fun l => l = .federation

/-- BPK Zakon o prostornom uređenju i građenju čl. 54 st. 1 (quoted above). Condition: the Assembly of the canton or a municipality's representative body has its yearly report. -/
def canton : Norm Level Programmes :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26",
                article := "čl. 54 st. 1" }
    scope := fun l => l = .canton ∨ l = .municipality
    deontic := .duty fun _ p => p.adopted 12 }

/-- No programme falls under both rules. -/
theorem no_common_case (l : Level) : ¬ (decree.applies l ∧ canton.applies l) := by
  intro ⟨⟨h, _⟩, ⟨h', _⟩⟩
  have e : l = .federation := h
  subst e
  exact Or.elim h' (fun e => Level.noConfusion e) (fun e => Level.noConfusion e)

/-- The two rules collide in no case. -/
theorem not_genuine : ¬ GenuineConflict decree canton :=
  fun ⟨l, ⟨hd, hc, _⟩, _⟩ => no_common_case l ⟨hd, hc⟩

/-- Whatever levels the decree reaches, adopting a programme for each period follows both. -/
theorem not_genuine_if_reaches_cantons (reach : Level → Prop) : ¬ GenuineConflict (decreeFor reach) canton :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨fun m => m = 48 ∨ m = 12⟩ ⟨Or.inl rfl, Or.inr rfl⟩

/-- The two readings not taken, together: the decree reaches every level, and the four-year programme is the only one. -/
def decreeOnly : Norm Level Programmes :=
  { decreeFor (fun _ => True) with deontic := .duty fun _ p => p.adopted 48 ∧ ∀ m, p.adopted m → m = 48 }

/-- Only on both of them would the rules collide. -/
theorem conflict_if_reaches_and_only : GenuineConflict decreeOnly canton :=
  ⟨.canton,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      fun _ ⟨⟨_, h⟩, h'⟩ => absurd (h 12 h') (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1617
