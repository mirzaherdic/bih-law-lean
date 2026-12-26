import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1959, cross-check (MH-1751)

Second formalization, written without reading `BihLaw.Findings.Bih1959` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1751 and the texts in `corpus/`.

**The texts**

* ŽZH čl. 27 st. 3: 'Arbitražno tijelo činit će jedan predstavnik Ministarstva financija Županije, jedan predstavnik općinskog
  vijeća, jedan predstavnik općinskog načelnika.'
* FBiH čl. 19 st. 3: 'Arbitražno tijelo činit će predstavnici Federalnog ministarstva finansija, kantonalnog ministarstva finansija,
  općinskog vijeća i općinskog načelnika/ce, nezavisni ekspert iz oblasti finansija i predstavnik Saveza općina i gradova Federacije
  Bosne i Hercegovine.'
* St. 1 is the same in both articles: 'Ukoliko načelnik/ca, vijeće ili jedna trećina vijećnika smatraju da usvojeni budžet u
  određenoj poziciji može ugroziti funkcioniranje jedinice lokalne samouprave, mogu u roku od sedam dana tražiti arbitražu.'
  Neither says from when the seven days run; the adoption is taken, in both alike.

**Readings**

* 'Činit će' gives the whole composition. Even if the federal list were open to further members, the cantonal one counts
  three, so the conflict does not depend on the federal list being closed (`sukob_i_otvoreno`).
* Both st. 3 say 'općinskog' vijeća and načelnika. Whether they reach a city is not needed: the situation is a municipality.
* The federal law on the principles binds the cantons: its čl. 58 st. 2 orders them to bring their laws into line with it, and its st. 4
  ended contrary provisions of the cantonal laws in force on 7. 9. 2006. The cantonal law is later, so st. 4 did not end it. The
  two laws are of different legal orders; neither has a clause giving way to the other.

-/

namespace BihLaw.Findings.Bih1959CrossCheck

open BihLaw

/-- Who asks for the arbitration. -/
inductive Trazilac where
  | nacelnik
  | vijece
  /-- a group of councillors -/
  | vijecnici (broj : Nat)
  /-- anybody else -/
  | drugi
  deriving Repr, DecidableEq

/-- A request for arbitration over the budget of a unit of local self-government of the canton. -/
structure Situation where
  /-- the budget has been adopted ('usvojeni budžet') -/
  budzetUsvojen : Bool
  trazilac : Trazilac
  /-- number of councillors in the council -/
  ukupnoVijecnika : Nat
  /-- the asker considers that the budget 'u određenoj poziciji može ugroziti funkcioniranje jedinice lokalne samouprave' -/
  smatraDaUgrozava : Bool
  /-- days from the adoption to the request -/
  danaDoZahtjeva : Nat
  deriving Repr, DecidableEq

/-- 'načelnik/ca, vijeće ili jedna trećina vijećnika'. -/
def ovlasten (s : Situation) : Prop :=
  match s.trazilac with
  | .nacelnik => True
  | .vijece => True
  | .vijecnici n => s.ukupnoVijecnika ≤ 3 * n
  | .drugi => False

/-- St. 1 of both articles, in the same words: the arbitration that st. 2 and 3 regulate. -/
def arbitraza (s : Situation) : Prop :=
  s.budzetUsvojen = true ∧ ovlasten s ∧ s.smatraDaUgrozava = true ∧ s.danaDoZahtjeva ≤ 7

/-- The composition of the arbitration body: how many members each source gives. -/
structure Sastav where
  federalnoMinistarstvo : Nat
  kantonalnoMinistarstvo : Nat
  vijece : Nat
  nacelnik : Nat
  nezavisniEkspert : Nat
  savez : Nat
  ostali : Nat
  deriving Repr, DecidableEq

/-- The federal act. -/
def izvorFBiH (clanak : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article := clanak }

/-- The cantonal act. -/
def izvorZZH (clanak : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o lokalnoj samoupravi Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/09, 18/11, 11/17", article := clanak }

/-- ŽZH čl. 27 st. 3: exactly one from each of the three. -/
def sastavZZH (c : Sastav) : Prop :=
  c = { federalnoMinistarstvo := 0, kantonalnoMinistarstvo := 1, vijece := 1, nacelnik := 1, nezavisniEkspert := 0
        savez := 0, ostali := 0 }

/-- FBiH čl. 19 st. 3: the body consists of representatives of the two ministries, the council and the mayor, an independent expert
and a representative of the association. The plural 'predstavnici' is read as at least one from each of the four; 'nezavisni ekspert' and
'predstavnik Saveza' are one each; nobody else is listed. -/
def sastavFBiH (c : Sastav) : Prop :=
  1 ≤ c.federalnoMinistarstvo ∧ 1 ≤ c.kantonalnoMinistarstvo ∧ 1 ≤ c.vijece ∧ 1 ≤ c.nacelnik ∧
    c.nezavisniEkspert = 1 ∧ c.savez = 1 ∧ c.ostali = 0

/-- ŽZH čl. 27 st. 3, for the arbitration of st. 1, as amended by 11/17 (in force 18. 8. 2017; the blind version gave the date of the law
of 2009, corrected after the comparison). -/
def zupanijski : Norm Situation Sastav where
  source := izvorZZH "čl. 27 st. 3"
  enacted := 20170818
  scope := arbitraza
  deontic := .duty fun _ c => sastavZZH c

/-- FBiH čl. 19 st. 3, for the arbitration of st. 1. -/
def federalni : Norm Situation Sastav where
  source := izvorFBiH "čl. 19 st. 3"
  enacted := 20060907
  scope := arbitraza
  deontic := .duty fun _ c => sastavFBiH c

/-- The mayor asks for arbitration five days after the council adopted the budget. -/
def zahtjevNacelnika : Situation :=
  { budzetUsvojen := true, trazilac := .nacelnik, ukupnoVijecnika := 25, smatraDaUgrozava := true
    danaDoZahtjeva := 5 }

theorem zahtjev_arbitraza : arbitraza zahtjevNacelnika := by
  simp [arbitraza, ovlasten, zahtjevNacelnika]

/-- The cantonal body has no federal member, no expert and no member from the association: each alone is enough. -/
theorem sukob_i_otvoreno (c : Sastav) (h : sastavZZH c) :
    ¬ 1 ≤ c.federalnoMinistarstvo ∧ ¬ 1 ≤ c.nezavisniEkspert ∧ ¬ 1 ≤ c.savez := by
  subst h
  decide

/-- Every arbitration over a municipal budget in the canton falls under both, and no body has both compositions. -/
theorem sukob (s : Situation) (h : arbitraza s) : GenuineConflictAt zupanijski federalni s := by
  refine ⟨⟨⟨h, ?_⟩, ⟨h, ?_⟩, ?_⟩, unsettled_of_order_ne ?_ id id⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro c hc
    exact (sukob_i_otvoreno c hc.1).1 hc.2.1
  · exact fun e => Jurisdiction.noConfusion e

/-- Witness: the mayor of a municipality in Zapadnohercegovački kanton asks for arbitration five days after the budget was
adopted. The cantonal law gives the body three members, the federal law at least six, three of them from sources the
cantonal law leaves out. -/
theorem conflict : GenuineConflict zupanijski federalni :=
  ⟨zahtjevNacelnika, sukob _ zahtjev_arbitraza⟩

/-- Control: the federal composition can be met, so the federal duty is not itself impossible. -/
theorem federalni_ispunjiv : ∃ c, sastavFBiH c :=
  ⟨⟨1, 1, 1, 1, 1, 1, 0⟩, by simp [sastavFBiH]⟩

end BihLaw.Findings.Bih1959CrossCheck
