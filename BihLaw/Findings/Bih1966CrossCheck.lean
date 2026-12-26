import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1966, cross-check (MH-1751)

Second formalization, written without reading `BihLaw.Findings.Bih1966` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1751 and the texts in `corpus/`.

**The texts**

* USK čl. 33 st. 3: 'Arbitražno tijelo čine predstavnici Federalnog ministarstva finansija, kantonalnog Ministarstva finansija, vijeća
  i načelnika te nezavisni ekspert iz oblasti finansija i predstavnik Saveza općina i gradova Federacije Bosne i Hercegovine, ukoliko je
  dotična jedinica lokalne samouprave član tog Saveza.'
* FBiH čl. 19 st. 3: the same list, without the last clause.
* St. 1 is the same in both articles: 'Ukoliko načelnik/ca, vijeće ili jedna trećina vijećnika smatraju da usvojeni budžet u
  određenoj poziciji može ugroziti funkcioniranje jedinice lokalne samouprave, mogu u roku od sedam dana tražiti arbitražu.'
  Neither says from when the seven days run; the adoption is taken, in both alike.

**Readings**

* The clause 'ukoliko je … član tog Saveza' qualifies the last item, the association's representative; the other members do not
  depend on membership.
* 'Čine' gives the whole composition. For a unit outside the association the cantonal body therefore has no representative of
  it. Read as merely silent about non-members, the clause would do nothing. The conflict rests on this reading.
* Membership is voluntary under the federal law too (čl. 51 st. 1: 'mogu formirati saveze'; čl. 13 st. 2), so the federal
  legislator knew of units outside the association and made no difference for them in čl. 19 st. 3.
* The collision is only in the cases outside the association; for members the two lists agree (`clan_nema_sukoba`).
* The federal law on the principles binds the cantons: its čl. 58 st. 2 orders them to bring their laws into line with it, and its st. 4
  ended contrary provisions of the cantonal laws in force on 7. 9. 2006. The cantonal law is later, so st. 4 did not end it. The
  two laws are of different legal orders; neither has a clause giving way to the other.

-/

namespace BihLaw.Findings.Bih1966CrossCheck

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
  /-- the unit is a member of the Savez općina i gradova FBiH -/
  clanSaveza : Bool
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
def izvorUSK (clanak : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article := clanak }

/-- FBiH čl. 19 st. 3: the body consists of representatives of the two ministries, the council and the mayor, an independent expert
and a representative of the association. The plural 'predstavnici' is read as at least one from each of the four; 'nezavisni ekspert' and
'predstavnik Saveza' are one each; nobody else is listed. -/
def sastavFBiH (c : Sastav) : Prop :=
  1 ≤ c.federalnoMinistarstvo ∧ 1 ≤ c.kantonalnoMinistarstvo ∧ 1 ≤ c.vijece ∧ 1 ≤ c.nacelnik ∧
    c.nezavisniEkspert = 1 ∧ c.savez = 1 ∧ c.ostali = 0

/-- USK čl. 33 st. 3: the same list, the association's representative only for its members. -/
def sastavUSK (s : Situation) (c : Sastav) : Prop :=
  1 ≤ c.federalnoMinistarstvo ∧ 1 ≤ c.kantonalnoMinistarstvo ∧ 1 ≤ c.vijece ∧ 1 ≤ c.nacelnik ∧
    c.nezavisniEkspert = 1 ∧ c.savez = (if s.clanSaveza then 1 else 0) ∧ c.ostali = 0

/-- USK čl. 33 st. 3, for the arbitration of st. 1. -/
def kantonalni : Norm Situation Sastav where
  source := izvorUSK "čl. 33 st. 3"
  enacted := 20110528
  scope := arbitraza
  deontic := .duty sastavUSK

/-- FBiH čl. 19 st. 3, for the arbitration of st. 1. -/
def federalni : Norm Situation Sastav where
  source := izvorFBiH "čl. 19 st. 3"
  enacted := 20060907
  scope := arbitraza
  deontic := .duty fun _ c => sastavFBiH c

/-- The mayor asks for arbitration five days after the council adopted the budget; the unit is not in the association. -/
def zahtjevNacelnika : Situation :=
  { budzetUsvojen := true, trazilac := .nacelnik, ukupnoVijecnika := 25, smatraDaUgrozava := true
    danaDoZahtjeva := 5, clanSaveza := false }

theorem zahtjev_arbitraza : arbitraza zahtjevNacelnika := by
  simp [arbitraza, ovlasten, zahtjevNacelnika]

/-- Every arbitration over the budget of a unit outside the association. -/
theorem sukob (s : Situation) (h : arbitraza s) (hc : s.clanSaveza = false) :
    GenuineConflictAt kantonalni federalni s := by
  refine ⟨⟨⟨h, ?_⟩, ⟨h, ?_⟩, ?_⟩, unsettled_of_order_ne ?_ id id⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro c ⟨⟨_, _, _, _, _, h0, _⟩, ⟨_, _, _, _, _, h1, _⟩⟩
    simp [hc] at h0
    omega
  · exact fun e => Jurisdiction.noConfusion e

/-- Witness: the mayor of a municipality in Unsko-sanski kanton that is not in the association asks for arbitration five days after
the budget was adopted. The cantonal law leaves the association out of the body, the federal law puts it in. -/
theorem conflict : GenuineConflict kantonalni federalni :=
  ⟨zahtjevNacelnika, sukob _ zahtjev_arbitraza rfl⟩

/-- Control: for a unit in the association nothing collides. -/
theorem clan_nema_sukoba (s : Situation) (hc : s.clanSaveza = true) : ¬ GenuineConflictAt kantonalni federalni s := by
  intro h
  refine h.1.2.2 ⟨1, 1, 1, 1, 1, 1, 0⟩ ⟨?_, ?_⟩ <;> simp [sastavUSK, sastavFBiH, hc]

end BihLaw.Findings.Bih1966CrossCheck
