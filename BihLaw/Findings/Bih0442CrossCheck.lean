import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0442, cross-check (MH-554)

Second formalization, written without reading `BihLaw.Findings.Bih0442` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-554 and the text in
`corpus/rs/zakon-o-poljoprivrednom-zemljistu/` (93/06 with the six amending laws and U-8/19 applied by the
project, not an official consolidation; see its `meta.json` and the edit list
`scripts/corpus/amendments/rs-zakon-o-poljoprivrednom-zemljistu.json`).

**The texts** (Закон о пољопривредном земљишту, Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12,
58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22), čl. 20 "Контрола плодности обрадивог пољопривредног
земљишта и количине минералних ђубрива и пестицида", as it stands after 58/19 čl. 10:

* st. 1: the owner or user ("власник, односно корисник") of at least one hectare of arable agricultural land
  entered in the Register of agricultural holdings "обавезан је да врши контролу плодности … најмање сваке
  четири године".
* st. 2: "Утврђивање стања и контролу плодности … из става 1. овог члана може да врши организација,
  предузеће и установа која има одговарајућу опрему и стручне кадрове и коју овласти Министарство."
* st. 3: "Контрола плодности обрадивог пољопривредног земљишта и утврђивање количине унесених минералних
  ђубрива и пестицида врши се под условима, на начин и према методама утврђеним посебним прописом који
  доноси Министарство."
* st. 4: "Министарство прописује ближе услове у погледу опреме и стручних кадрова …".
* st. 5: "Организација, предузеће и установа из става 3. овог члана дужна је да уз извјештај о резултатима
  испитивања даје и препоруку за употребу појединих врста минералних и органских ђубрива, као и мјере за
  побољшање хемијских и биолошких својстава земљишта."
* 58/19 čl. 10 (the edit list): replaces st. 1, deletes st. 2 ("(2) Контрола плодности …") and "Досадашњи ст.
  3, 4, 5. и 6. постају ст. 2, 3, 4. и 5.", without changing the reference in the former st. 6, now st. 5.

**The dead rule.** st. 5's condition: the addressee is an *организација, предузеће и установа* and it is the
one *из става 3.* of this article, an addressee st. 3 names. The situation type lists every addressee čl. 20
names, with the paragraphs that name it (`Addressee.namedIn`) and whether it is an organisation, enterprise
or institution (`Addressee.isOrgEntInst`), and `other` for anyone čl. 20 does not name. st. 3 names only the
Ministry, as the maker of the special regulation, and the Ministry is not an organisation, enterprise or
institution: the act calls it "Министарство" throughout and gives it the powers of a body of the Republic
administration (it authorises the organisations of st. 2 and prescribes the conditions of st. 3 and 4). So no
addressee is an organisation, enterprise or institution "из става 3." (`defect`).

**Readings.**

* *'организација, предузеће и установа' as alternatives*: any one of them, as in st. 2, whose list is the same
  words with "која има … и коју овласти Министарство". Read as joined ('и'), the rule is dead a fortiori.
* *'из става 3.' is the addressee that paragraph names*, as st. 2 names its organisation ("може да врши
  организација, предузеће и установа"). st. 3 is in the passive ("врши се"): it says how the control is
  carried out and names no one who carries it out. Reading "из става 3." as "whoever carries out the
  control st. 3 speaks of" would add an addressee the paragraph does not name; the rule is read as written.
* *The owner or user of st. 1* may be an enterprise (`owner` is counted as one, the case least favourable to
  the defect), but st. 1 is not st. 3.
* *Why it is dead.* Before 58/19 the paragraph was st. 6 and "става 3." was the authorised organisation (now
  st. 2): what was meant, a reading the defect does not rest on. The repaired rule ("из става 2.") is live
  (`repaired_live`).
-/

namespace BihLaw.Findings.Bih0442CrossCheck

open BihLaw

/-- The addressees čl. 20 names, and anyone it does not. -/
inductive Addressee where
  /-- st. 1: "власник, односно корисник минимално једног хектара обрадивог пољопривредног земљишта" -/
  | owner
  /-- st. 2: "организација, предузеће и установа која има одговарајућу опрему и стручне кадрове и коју
  овласти Министарство" -/
  | authorisedBody
  /-- st. 2, 3, 4: "Министарство" -/
  | ministry
  /-- anyone čl. 20 does not name -/
  | other
  deriving DecidableEq, Repr

/-- The paragraphs of čl. 20 that name the addressee (st. 5, the rule itself, aside). -/
def Addressee.namedIn : Addressee → List Nat
  | .owner => [1]
  | .authorisedBody => [2]
  | .ministry => [2, 3, 4]
  | .other => []

/-- Whether the addressee is an organisation, enterprise or institution. The owner may be an enterprise and
anyone else may be one; the Ministry is not. -/
def Addressee.isOrgEntInst : Addressee → Bool
  | .owner => true
  | .authorisedBody => true
  | .ministry => false
  | .other => true

/-- What st. 5 asks: with the test report, a fertiliser recommendation and the improvement measures. -/
structure Conduct where
  givesRecommendation : Bool
  givesMeasures : Bool

def zpz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о пољопривредном земљишту",
    gazette := "Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12, 58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22",
    article }

/-- čl. 20 st. 5 citing paragraph `k`: "Организација, предузеће и установа из става [k]. овог члана дужна је
да уз извјештај о резултатима испитивања даје и препоруку …". Conditions: an organisation, enterprise or
institution, named in st. `k`. -/
def recommendRule (k : Nat) : Norm Addressee Conduct :=
  { source := zpz "čl. 20 st. 5"
    scope := fun a => a.isOrgEntInst = true ∧ k ∈ a.namedIn
    deontic := .duty fun _ c => c.givesRecommendation = true ∧ c.givesMeasures = true }

/-- čl. 20 st. 5 as written: "из става 3.". -/
def recommendSt5 : Norm Addressee Conduct := recommendRule 3

/-- Only the Ministry is named in st. 3, and it is no organisation, enterprise or institution. -/
theorem defect : DeadRule recommendSt5 := by
  intro a ⟨ho, hk⟩
  cases a <;> simp [Addressee.namedIn, Addressee.isOrgEntInst] at ho hk

/-- The repaired st. 5, citing st. 2 (the authorised organisation, st. 3 before 58/19). -/
def recommendRepaired : Norm Addressee Conduct := recommendRule 2

theorem repaired_live : ¬ DeadRule recommendRepaired :=
  not_deadRule_of_scope (s := Addressee.authorisedBody) ⟨rfl, by simp [Addressee.namedIn]⟩

end BihLaw.Findings.Bih0442CrossCheck
