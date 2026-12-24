import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1146, cross-check (MH-1232)

Second formalization, written without reading `BihLaw.Findings.Bih1146` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1232 and the texts in `corpus/`.

**The texts** (one act, one gazette):

* čl. 25 st. 3: "Godišnji plan i program rada dužno je donijeti upravno vijeće dječjeg vrtića do 30. rujna za tekuću pedagošku
  godinu."
* čl. 52 st. 3: "Odgojiteljsko vijeće sudjeluje u: 1. utvrđivanju prijedloga plana i programa rada dječjeg vrtića, … 5. donosi
  godišnji plan i program rada dječjeg vrtića na prijedlog ravnatelja, i …"
* čl. 46 st. 2 tač. 2: the director "predlaže godišnji plan i program rada".
* State Okvirni zakon čl. 27 st. 2: the board adopts the yearly programme on the proposal of the expert council. It agrees with
  čl. 25 but belongs to another legal order and does not change the words of čl. 52.

**Readings.**

* Both provisions speak of the same act, 'godišnji plan i program rada dječjeg vrtića', and 'donijeti' is the same verb: the final
  adoption. One act has one adopting body, so the conduct records who adopts it. The board (čl. 44, 45) and the educators' council
  (čl. 52 st. 2) are two bodies of different composition; the names čl. 44 st. 1 and čl. 52 st. 1 allow do not merge them.
* Tač. 5 breaks the sentence "sudjeluje u". Its own verb is 'donosi', with its own procedure ('na prijedlog ravnatelja'), and the
  council's part in the proposal is already tač. 1, so tač. 5 is not read as mere participation. On that other reading nothing
  collides (`sudjelovanje_bez_sukoba`).
* Both cover every kindergarten, public or private (čl. 50 exempts private ones only from the rules on appointment), and every
  pedagogical year. Neither is narrower and no clause orders them.
-/

namespace BihLaw.Findings.Bih1146CrossCheck

open BihLaw

/-- The cantonal law, in force since 15. 8. 2000 (čl. 92; published 7. 8. 2000). -/
def kanton (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o predškolskom odgoju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00", article := article }

/-- The bodies of a kindergarten. -/
inductive Organ where
  | upravnoVijece | odgojiteljskoVijece | ravnatelj
  deriving Repr, DecidableEq

/-- What is to be adopted. -/
inductive Akt where
  | godisnjiPlanIProgram
  /-- the statute and other acts (čl. 45 tač. 2) -/
  | drugiAkt
  deriving Repr, DecidableEq

structure Situation where
  akt : Akt
  privatni : Bool
  deriving Repr, DecidableEq

/-- How the act comes about. -/
structure Donosenje where
  donio : Organ
  predlozio : Organ
  /-- the educators' council took part in the work on it -/
  sudjelovaloOdgojiteljsko : Bool
  /-- days after 30 September of the pedagogical year on which it is adopted (0: by that day) -/
  danaNakonRoka : Nat
  deriving Repr, DecidableEq

/-- Čl. 25 st. 3: the board adopts the plan by 30 September. -/
def upravno : Norm Situation Donosenje where
  source := kanton "čl. 25 st. 3"
  enacted := 20000815
  scope s := s.akt = .godisnjiPlanIProgram
  deontic := .duty fun _ c => c.donio = .upravnoVijece ∧ c.danaNakonRoka = 0

/-- Čl. 52 st. 3 tač. 5: the educators' council adopts the plan on the director's proposal. -/
def odgojiteljsko : Norm Situation Donosenje where
  source := kanton "čl. 52 st. 3 tač. 5"
  enacted := 20000815
  scope s := s.akt = .godisnjiPlanIProgram
  deontic := .duty fun _ c => c.donio = .odgojiteljskoVijece ∧ c.predlozio = .ravnatelj

/-- The yearly plan of any (here a public) kindergarten: whoever adopts it, one provision is breached. Both norms stand in one act
with the same conditions, so neither specialis nor posterior orders them. -/
theorem conflict : GenuineConflict upravno odgojiteljsko := by
  refine ⟨⟨.godisnjiPlanIProgram, false⟩, ⟨⟨rfl, by simp [upravno]⟩, ⟨rfl, by simp [odgojiteljsko]⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩
  intro c ⟨h1, h2⟩
  have h := h1.1.symm.trans h2.1
  cases h

/-- Tač. 5 read as participation only (the reading not taken). -/
def odgojiteljskoSudjeluje : Norm Situation Donosenje :=
  { odgojiteljsko with deontic := .duty fun _ c => c.sudjelovaloOdgojiteljsko = true ∧ c.predlozio = .ravnatelj }

/-- Control: on that reading the board can adopt what the director proposed and the council worked on. -/
theorem sudjelovanje_bez_sukoba : ¬ GenuineConflict upravno odgojiteljskoSudjeluje := by
  intro ⟨_, hg⟩
  exact hg.1.2.2 ⟨.upravnoVijece, .ravnatelj, true, 0⟩ ⟨⟨rfl, rfl⟩, rfl, rfl⟩

end BihLaw.Findings.Bih1146CrossCheck
