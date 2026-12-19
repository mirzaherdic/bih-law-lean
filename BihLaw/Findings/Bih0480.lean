import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0480: the FBiH business unit of a foreign company, managed in the Federation, earns revenue from an installation job it carries out in Banja Luka: the unit is a taxpayer only for profit from operations in the Federation, so it may leave that revenue out (Pravilnik o primjeni Zakona o porezu na dobit čl. 6 st. 2) vs that revenue is expressly taxable (čl. 45 st. 1 of the same rulebook)

The Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH 88/16,
11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26; the Tax Administration's consolidation of
3 June 2026, compared with the amending rulebooks in MH-297), under čl. 60 st. 1 of the Zakon o porezu na dobit
(Službene novine Federacije BiH 15/16, 15/20). Formalized in MH-613.

Dates. Neither čl. 6 nor čl. 45 is among the provisions an amending rulebook wrote (`meta.json`, the amendment edit
list): both have the text of 88/16, in force since late 2016. One act, one date: no temporal question. The witness is
in 2026.

The texts, read whole.
* Rulebook čl. 4 tač. e: '"neograničena porezna obaveza" uključuje pravo države rezidentnosti da oporezuje prihod
  odnosno dobiti neovisno o teritoriju na kojem je taj prihod odnosno dobit ostvarena'; tač. f: '"ograničena porezna
  obaveza" uključuje pravo države na čijem teritoriju je ostvaren prihod odnosno dobit da oporezuje taj prihod odnosno
  dobit.'
* Rulebook čl. 6 ('Ograničeni porezni obveznik') st. 1: the RS or Brčko branch that operates in the Federation through a
  permanent establishment is taxpayer 'za dobit koju je ona ostvarila poslovanjem na teritoriju Federacije'. St. 2:
  'Poslovna jedinica nerezidenta prema članu 6. Zakona je porezni obveznik, ukoliko se mjesto stvarne uprave i nadzora
  poslovanja nalazi na teritoriju Federacije, samo za dobit koju je ona ostvarila poslovanjem na teritoriju Federacije.'
* Rulebook čl. 45 ('Oporezivi prihodi nerezidenta') st. 1: 'Svi prihodi nerezidentnih pravnih osoba koje imaju poslovnu
  jedinicu na teritoriju Federacije su predmet oporezivanja, uključujući i prihode te poslovne jedinice ostvarene izvan
  teritorija Federacije.' St. 2: without a unit, only revenue earned in the Federation. St. 3: 'U svrhu stava (1) ovoga
  člana prihodi ostvareni na teritoriju Federacije uključuju prihode koji se mogu pripisati stalnom mjestu poslovanja
  koje ih je tu i ostvarilo, uključujući i sljedeće: …' (property, shares, royalties and the like); st. 4: income paid
  through a permanent establishment outside the Federation is not income realised in it.
* Law čl. 3 st. 3: 'Obveznik poreza na dobit je i poslovna jedinica nerezidentnog pravnog lica koja posluje putem
  stalnog mjesta poslovanja na teritoriji Federacije i koja je rezident Federacije.' (St. 2, for the RS and Brčko branch,
  adds 'za dobit koju ostvari poslovanjem u Federaciji'; st. 3 adds no such words.) Čl. 5 st. 1: a resident is a legal
  person whose seat is registered in the Federation or whose 'mjesto stvarne uprave i nadzor poslovanja … se nalazi na
  teritoriji Federacije'. Čl. 6: the business unit is the permanent establishment. Čl. 7 st. 3: 'Svaki prihod i
  kapitalna dobit koju ostvari porezni obveznik uključuje se u poreznu osnovicu …'; st. 8: the unit's profit is the
  profit it would earn as an independent person (arm's length). The law does not limit the unit's base to the
  Federation; it settles nothing between two provisions of the rulebook, which are both bylaws of it.
* Zakon o Poreznoj upravi FBiH čl. 2 st. 1 gives that law priority over other laws in the areas it lists (registration,
  returns, assessment, collection, …); it says nothing on which revenue enters a profit-tax base and decides nothing here.

Readings the proof rests on.
* **What 'poslovanjem na teritoriju Federacije' in čl. 6 st. 2 means (`Reading`).** Read territorially
  (`Reading.territorial`): profit from operations carried out in the Federation's territory. So the article's heading
  ('Ograničeni porezni obveznik') and the rulebook's own definition of limited tax liability (čl. 4 tač. f: the right of
  the state 'na čijem teritoriju je ostvaren prihod') read it, and so st. 1 uses the same words for the RS and Brčko
  branch. Read as the unit's own operations (`Reading.unitOperations`): every operation of the unit, which sits in the
  Federation, wherever the revenue arises; 'samo' then shuts out only the head office's profit, and nothing collides
  (`no_collision_on_unitOperations`). That reading reconciles the two articles but leaves 'Ograničeni' and čl. 4 tač. f
  without effect. The module proves the conflict on `Reading.territorial`.
* Čl. 45 st. 1 is encoded by its clause that names the case ('uključujući i prihode te poslovne jedinice ostvarene izvan
  teritorija Federacije'): revenue of the unit earned outside the Federation is taxable. Its first limb ('Svi prihodi')
  adds the revenue earned in the Federation, on which both articles agree (both tax it). A clause that names the very case
  is not a general rule a narrower one carves an exception out of, so *lex specialis* has nothing to work on; encoding
  the whole paragraph would make čl. 6 st. 2 look narrower only because the first limb covers revenue no one disputes.
* The situation type is the revenue of a business unit that is a taxpayer under law čl. 3 st. 3 and is managed in the
  Federation (čl. 6 st. 2's condition, and law čl. 5 st. 1 tač. 2): a restriction of the type, so it applies to both
  norms alike. 'Poslovna jedinica nerezidenta' of čl. 6 st. 2 and 'nerezidentnih pravnih osoba koje imaju poslovnu
  jedinicu' of čl. 45 st. 1 are the same units (law čl. 6).
* Čl. 6 st. 2 is read as a permission: the unit is not liable for profit from outside operations, so it may leave that
  revenue (and the profit it yields) out of its base. Čl. 45 st. 1 is a duty to include it.

Modelling choices.
* Situation: one item of revenue of the unit, and whether it comes from operations carried out outside the Federation.
  Conduct: whether the item (with the profit it yields) is included in the unit's tax base.
* Two provisions of one act, same legal order and rank, the same conditions on the stated reading, neither yields nor
  overrides: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih0480

/-- How 'poslovanjem na teritoriju Federacije' in rulebook čl. 6 st. 2 is read. -/
inductive Reading where
  /-- Profit from operations carried out in the Federation's territory. -/
  | territorial
  /-- Every operation of the unit, which sits in the Federation, wherever the revenue arises. -/
  | unitOperations
  deriving Repr, DecidableEq

/-- An item of revenue of the business unit (permanent establishment) of a non-resident legal person, the unit being a
taxpayer under law čl. 3 st. 3 and managed in the Federation. -/
structure Revenue where
  /-- The revenue comes from operations the unit carries out outside the Federation's territory. -/
  earnedOutsideFBiH : Bool
  deriving Repr

/-- What the unit does with the item. -/
structure Treatment where
  /-- The item, with the profit it yields, is included in the unit's tax base. -/
  included : Bool
  deriving DecidableEq, Repr

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Rulebook čl. 6 st. 2: "Poslovna jedinica nerezidenta prema članu 6. Zakona je porezni obveznik, ukoliko se mjesto
stvarne uprave i nadzora poslovanja nalazi na teritoriju Federacije, samo za dobit koju je ona ostvarila poslovanjem na
teritoriju Federacije."

Conditions encoded: the unit managed in the Federation (the situation type); on `Reading.territorial`, revenue from
operations outside the Federation. Allowed: the item is left out of the base. On `Reading.unitOperations` no revenue of
the unit is outside the paragraph's 'poslovanjem na teritoriju Federacije'. -/
def onlyFBiHProfit (r : Reading) : Norm Revenue Treatment :=
  { source := rulebookSrc "čl. 6 st. 2"
    scope := fun s => r = .territorial ∧ s.earnedOutsideFBiH = true
    deontic := .permission fun _ a => a.included = false }

/-- Rulebook čl. 45 st. 1: "Svi prihodi nerezidentnih pravnih osoba koje imaju poslovnu jedinicu na teritoriju
Federacije su predmet oporezivanja, uključujući i prihode te poslovne jedinice ostvarene izvan teritorija Federacije."

Conditions encoded: the clause naming the case, revenue of the unit earned outside the Federation. Compliant: the item is
included in the base. -/
def outsideRevenueTaxable : Norm Revenue Treatment :=
  { source := rulebookSrc "čl. 45 st. 1"
    scope := fun s => s.earnedOutsideFBiH = true
    deontic := .duty fun _ a => a.included = true }

/-- Witness: revenue from an installation job carried out in Banja Luka. -/
def witness : Revenue := { earnedOutsideFBiH := true }

theorem collide : Collide (onlyFBiHProfit .territorial) outsideRevenueTaxable witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨false⟩, rfl, fun h => Bool.noConfusion h⟩

/-- On the territorial reading the two provisions have the same conditions. -/
theorem same_scope (t : Revenue) : (onlyFBiHProfit .territorial).scope t ↔ outsideRevenueTaxable.scope t :=
  ⟨fun h => h.2, fun h => ⟨rfl, h⟩⟩

/-- The witness in words: the Sarajevo business unit of a Slovenian company, managed in Sarajevo, sends its own fitters
to Banja Luka (Republika Srpska) for a two-month installation job in 2026 and invoices 200.000 KM. Čl. 6 st. 2: the unit
is a taxpayer only for profit from operations in the Federation's territory, and the job was carried out outside it, so
the unit may leave the revenue out of its 2026 base. Čl. 45 st. 1: revenue of the unit earned outside the Federation is
expressly taxable, so it must be included. One allows what the other forbids. They are provisions of one act with the
same conditions and neither yields to the other, so no reconciling rule decides. -/
theorem conflict : GenuineConflict (onlyFBiHProfit .territorial) outsideRevenueTaxable :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl same_scope (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On `Reading.unitOperations` nothing collides: čl. 6 st. 2 then excludes none of the unit's revenue. -/
theorem no_collision_on_unitOperations (s : Revenue) :
    ¬ Collide (onlyFBiHProfit .unitOperations) outsideRevenueTaxable s := by
  intro ⟨⟨⟨hr, _⟩, _⟩, _⟩
  exact Reading.noConfusion hr

/-- Control: revenue from operations in the Federation is taxed under both; nothing collides. -/
theorem no_collision_inside (r : Reading) (s : Revenue) (h : s.earnedOutsideFBiH = false) :
    ¬ Collide (onlyFBiHProfit r) outsideRevenueTaxable s := by
  intro ⟨_, ⟨hs, _⟩, _⟩
  have hs' : s.earnedOutsideFBiH = true := hs
  rw [h] at hs'
  exact Bool.noConfusion hs'

end BihLaw.Findings.Bih0480
