import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0633, cross-check (MH-721)

Second formalization, written without reading `BihLaw.Findings.Bih0633` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-721 and the texts in
`corpus/fbih/uredba-o-sumama/` (Uredba o šumama, Službene novine Federacije BiH 83/09 with 26/10, 38/10 and
60/11 applied by the project; no amending decree read touches čl. 33 or 47; čl. 46 st. 5 was inserted by 26/10
čl. 7; the correction 33/10 is not read, `meta.json` notes) and
`corpus/fbih/naputak-o-nacinu-obracunavanja-rokovima-i-postupku-placanja-naknada-za-zastitu-i-unaprjedjenje-suma/`
(the federal minister's Naputak, 44/10, in force 29. 7. 2010, never amended; its points are cited as `čl. N`).

**The texts.**

* Uredba čl. 33: "Korisnik državnih šuma dužan je plaćati naknadu u visini 7% od ostvarenog prihoda od drveta
  računajući cijenu drveta na panju i prihoda ostvarenog od nedrvnih šumskih proizvoda, u skladu sa odredbama
  člana 47. ove Uredbe."
* Uredba čl. 47 st. 1: "Naknada za korištenje državnih šuma iz člana 33. ove Uredbe obračunava se od prihoda od
  drveta računajući cijenu drveta na panju i prihoda ostvarenog od nedrvnih šumskih proizvoda i uplaćuje se u
  sljedećim iznosima: … c) 5,0 % na namjenski račun općine na čijoj teritoriji se ostvaruje prihod."; st. 2:
  paid "po ostvarenom prihodu, tromjesečno i po završnom godišnjem računovodstvenom izvještaju".
* Naputak point 10: the payer is "korisnik šuma (kantonalno šumskogospodarsko društvo) kojem su ugovorom
  preneseni poslovi gospodarenja državnim šumama" (the user of Uredba čl. 31 st. 2); point 11: "Mjesto nastanka
  obveze plaćanja naknade je općina gdje se nalazi šuma u kojoj je izvršena sječa, odnosno u kojoj su prikupljeni
  nedrvni šumski proizvodi."; point 13: the base is "ostvareni prihod od drveta računajući cijenu drveta na panju
  i prihod ostvaren od nedrvnih šumskih proizvoda"; point 14 st. 1: "Visina naknade iznosi ukupno 7 % od osnovice
  i uplaćuje se kako slijedi: … c) 5,0 % od osnovice na račune općina na kojima je ostvaren prihod."; st. 2:
  "Ukupna visina naknade koja se uplaćuje općinama se raspoređuje proporcionalno ostvarenom prihodu na području
  općina na kojima je izvršena sječa."

**The norms.** Both bind the user of state forests (Uredba čl. 33 "Korisnik državnih šuma"; Naputak point 10)
and say what it pays to each municipality's account out of the charge on one period's revenue. The model has two
municipalities, M1 and M2, the revenue (from wood at the stumpage price and from non-wood products) earned on
each one's territory, and whether felling was done in each; amounts are in fening.

* *Uredba čl. 47 st. 1 tač. c*: each municipality receives 5,0 % of the revenue earned on its territory:
  `100 · toMᵢ = 5 · revMᵢ`.
* *Naputak point 14 st. 1 tač. c with st. 2*: the municipalities together receive 5,0 % of the base (the whole
  revenue, point 13), shared in proportion to the revenue earned in the municipalities where felling was done;
  a municipality where no felling was done has no share. With `fᵢ` the revenue of Mᵢ if felling was done there
  and 0 otherwise: `toMᵢ · (f₁ + f₂) · 100 = 5 · (revM1 + revM2) · fᵢ`. Where felling was done nowhere,
  st. 2 gives no rule and the equations ask nothing (this only weakens the Naputak's duty).

**Reading of 'na čijoj teritoriji se ostvaruje prihod'.** The witness does not need to settle where revenue
from non-wood products is earned (where they are collected, as point 11 assumes, or elsewhere): it only takes a
period in which revenue from non-wood products is earned on M2's territory and no felling was done there. Under
the Uredba M2 then receives 5,0 % of that revenue; under the Naputak nothing, its share going to M1.

**The witness.** In a quarter the forest company earns 100,00 KM from wood felled in M1 and 100,00 KM from
non-wood products collected and earned in M2, where nothing was felled. The Uredba sends 5,00 KM to each of M1
and M2; point 14 st. 2 sends all 10,00 KM to M1 and none to M2. No payment honours both.

**Temporal scope.** The Naputak entered into force on 29. 7. 2010; the Uredba applied from 31. 12. 2009 until
six months after the publication of U-28/10 (34/11 of 6. 6. 2011; `corpus/notes/fbih.md`). The witness is a
quarter in that window (for example the fourth quarter of 2010); dates are not modelled, the norms being
unchanged throughout it.

**Priority.** Both acts are `.bylaw` of the Federation in `Rank`, which has no step between a Government decree
and a minister's instruction. The Naputak is issued "Temeljem članka 46. stavak 5. Uredbe o šumama" (preamble) to
implement the charges "propisanih Uredbom o šumama" (point 1): the Uredba's norm is given `outranks` for the
Naputak only, from those quoted clauses (`superior`, which decides but does not settle). Čl. 46 st. 5 delegates
"način obračunavanja, rokovi i postupak plaćanja", not the recipients and shares the Uredba fixes in čl. 47, and
is not read as a `yields`. *Lex posterior* points to the Naputak, the scopes are the same (no *specialis*), and
superior points to the Uredba: a genuine conflict.
-/

namespace BihLaw.Findings.Bih0633CrossCheck

open BihLaw

/-- One period's charge for the use of state forests, with two municipalities. Revenue in fening. -/
structure Situation where
  /-- the payer is the user of state forests, the cantonal forest company to which the management of state
  forests was transferred by contract (Uredba čl. 31 st. 2, čl. 33; Naputak point 10) -/
  stateForestUser : Bool
  /-- revenue (wood at the stumpage price, and non-wood forest products) earned on M1's territory -/
  revM1 : Nat
  /-- revenue earned on M2's territory -/
  revM2 : Nat
  /-- felling was done in a forest in M1 -/
  felledM1 : Bool
  /-- felling was done in a forest in M2 -/
  felledM2 : Bool
  deriving DecidableEq, Repr

/-- The amounts paid to each municipality's account, in fening. -/
structure Conduct where
  toM1 : Nat
  toM2 : Nat
  deriving DecidableEq, Repr

def uredbaAct : String := "Uredba o šumama"

def naputakAct : String :=
  "Naputak o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i unaprjeđenje šuma"

def uredbaSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := uredbaAct
    gazette := "Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11", article }

def naputakSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := naputakAct
    gazette := "Službene novine Federacije BiH 44/10", article }

/-- The revenue of a municipality where felling was done, 0 where none was. -/
def fellingRev (rev : Nat) (felled : Bool) : Nat := if felled then rev else 0

/-- Uredba čl. 47 st. 1 tač. c (with čl. 33): the charge "obračunava se od prihoda od drveta računajući cijenu
drveta na panju i prihoda ostvarenog od nedrvnih šumskih proizvoda i uplaćuje se …: c) 5,0 % na namjenski račun
općine na čijoj teritoriji se ostvaruje prihod". Condition: the payer is the user of state forests (čl. 33).
Complies: each municipality receives 5,0 % of the revenue earned on its territory. `outranks` the Naputak only:
it is issued "Temeljem članka 46. stavak 5. Uredbe o šumama" for the charges "propisanih Uredbom o šumama". Added after the comparison, for the convention of MH-722 (`formalizing.md`,
"A bylaw against a bylaw issued under it"): Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine
(Službene novine Federacije BiH 35/05) čl. 66 st. 1 "u cilju omogućavanja izvršavanja zakona i drugih propisa za
koje su zaduženi", čl. 67 st. 1 "samo onda kada su za to izričito ovlašteni … i u granicama ovlaštenja". -/
def perTerritory : Norm Situation Conduct :=
  { source := uredbaSrc "čl. 47 st. 1 tač. c"
    enacted := 20091231
    scope := fun s => s.stateForestUser = true
    outranks := fun src => src.act = naputakAct
    deontic := .duty fun s c => 100 * c.toM1 = 5 * s.revM1 ∧ 100 * c.toM2 = 5 * s.revM2 }

/-- Naputak point 14 st. 1 tač. c and st. 2: "5,0 % od osnovice na račune općina na kojima je ostvaren
prihod"; "Ukupna visina naknade koja se uplaćuje općinama se raspoređuje proporcionalno ostvarenom prihodu na
području općina na kojima je izvršena sječa", the base being the whole revenue (point 13). Condition: the payer
of point 10, the forest company managing state forests. Complies: each municipality receives its share of 5,0 %
of the whole revenue in proportion to its revenue if felling was done there, nothing otherwise. -/
def byFelling : Norm Situation Conduct :=
  { source := naputakSrc "čl. 14 st. 2"
    enacted := 20100729
    scope := fun s => s.stateForestUser = true
    deontic := .duty fun s c =>
      let f1 := fellingRev s.revM1 s.felledM1
      let f2 := fellingRev s.revM2 s.felledM2
      c.toM1 * (f1 + f2) * 100 = 5 * (s.revM1 + s.revM2) * f1 ∧
        c.toM2 * (f1 + f2) * 100 = 5 * (s.revM1 + s.revM2) * f2 }

/-- 100,00 KM from wood felled in M1; 100,00 KM from non-wood products earned in M2, where nothing was
felled. -/
def witness : Situation :=
  { stateForestUser := true, revM1 := 10000, revM2 := 10000, felledM1 := true, felledM2 := false }

/-- The Uredba's norm prevails on the `superior` basis (through `outranks`). -/
theorem superior_uredba : PrevailsBy .superior perTerritory byFelling :=
  ⟨Or.inr (Or.inr rfl), fun h => h⟩

/-- *Lex posterior* points to the Naputak. -/
theorem posterior_naputak : PrevailsBy .posterior byFelling perTerritory :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Neither norm is settled over the other. -/
theorem unsettled : ¬ Settled perTerritory byFelling ∧ ¬ Settled byFelling perTerritory := by
  refine ⟨?_, fun h => h.2 .superior superior_uredba⟩
  intro ⟨⟨β, hr, hp⟩, _⟩
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨hb, ha⟩ => ha hb
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior => cases hr
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- The collision: M2 must receive 5,00 KM under the Uredba and nothing under the Naputak. -/
theorem collide : Collide perTerritory byFelling witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c ⟨⟨_, h2⟩, ⟨_, h2'⟩⟩
  simp [witness, fellingRev] at h2 h2'
  omega

/-- In the witness, a cantonal forest company earns in one quarter 100,00 KM from wood felled in M1 and
100,00 KM from non-wood forest products earned in M2, where nothing was felled. Uredba čl. 47 st. 1 tač. c
requires 5,00 KM to be paid to M2, on whose territory that revenue was earned; Naputak point 14 st. 2 shares the
municipalities' whole 10,00 KM by the revenue of the municipalities where felling was done, so M2 receives
nothing. Both acts are bylaws of the Federation, with the same conditions; *posterior* points to the Naputak,
*superior* to the Uredba: no reconciling rule decides it. -/
theorem conflict : GenuineConflict perTerritory byFelling :=
  ⟨witness, collide, unsettled⟩

/-- Control: where felling was done in both municipalities and nothing else was earned, the two agree (each
municipality's revenue is then all from felling): 100,00 KM in each gives 5,00 KM to each under both. -/
theorem agree_when_felled_everywhere :
    let s : Situation := { witness with felledM2 := true }
    (100 * 500 = 5 * s.revM1 ∧ 100 * 500 = 5 * s.revM2) ∧
      (500 * (fellingRev s.revM1 s.felledM1 + fellingRev s.revM2 s.felledM2) * 100 =
          5 * (s.revM1 + s.revM2) * fellingRev s.revM1 s.felledM1 ∧
        500 * (fellingRev s.revM1 s.felledM1 + fellingRev s.revM2 s.felledM2) * 100 =
          5 * (s.revM1 + s.revM2) * fellingRev s.revM2 s.felledM2) := by
  decide

end BihLaw.Findings.Bih0633CrossCheck
