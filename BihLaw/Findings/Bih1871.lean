import BihLaw.Defeasible

/-!
# BIH-1871: the name of an institution in Kanton 10 only in the Latin script (Zakon o ustanovama čl. 22 st. 1) vs Cyrillic is an official script (Ustav Federacije BiH čl. I.6 st. 1)

Zakon o ustanovama (Narodne novine Hercegbosanske županije 10/98):
* čl. 22 st. 1: 'Naziv ustanove mora biti na službenom jeziku i latiničnom pismu.'
* čl. 22 st. 1, second sentence: the name may contain single foreign words. It does not touch the script and is not modelled.
* čl. 22 st. 2: an institution founded to protect and promote the education, culture and information of members of a national and ethnic community or
  minority 'može imati dvojezični naziv i to na hrvatskom jeziku, ispisan latiničnim pismom i jeziku i pismu te nacionalne i etničke zajednice ili manjine'.
* čl. 23: the institution must use its name as entered in the court register.

Ustav Federacije Bosne i Hercegovine, čl. I.6 st. 1: 'Službeni jezici Federacije Bosne i Hercegovine su: bosanski jezik, hrvatski jezik i srpski jezik.
Službena pisma su latinica i ćirilica.'

Modelling choices.
* Situation: an institution is given its name. Conduct: the language and script of the name, taken as one name in one script.
* **'službenom jeziku'**: the law does not say which language is official. All three languages of the Constitution are taken as official, the reading least
  favourable to a conflict, so that only the script collides.
* **Reading of čl. I.6 st. 1**: as in BIH-1140 and BIH-1538 it lets a public body in the Federation act in any official language and script; a canton acts
  'u skladu sa ovim ustavom' (čl. V.1 a). The permission is therefore limited here to institutions founded by the canton or a municipality (čl. 7 st. 1 items 1 and 2).
  Whether it also reaches the name a private founder chooses is not needed and not claimed.
* Two legal orders, neither text yields (`unsettled_of_order_ne`). The higher rank of the Constitution names the norm to apply; the defect stays.
-/

namespace BihLaw.Findings.Bih1871

inductive Language where
  | bosnian
  | croatian
  | serbian
  | other
  deriving DecidableEq, Repr

inductive Script where
  | latin
  | cyrillic
  deriving DecidableEq, Repr

/-- An institution that is given its name. -/
structure Institution where
  /-- Founded by the canton or by one or more municipalities. -/
  publicFounder : Bool
  /-- Founded for the purpose čl. 22 st. 2 names (a national and ethnic community or minority). -/
  forCommunity : Bool
  deriving DecidableEq, Repr

structure Name where
  language : Language
  script : Script
  deriving DecidableEq, Repr

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o ustanovama"
    gazette := "Narodne novine Hercegbosanske županije 10/98", article }

/-- Čl. 22 st. 2 (quoted above): these institutions may have a bilingual name. All of them are taken out of st. 1, though the Croatian name stays in the
Latin script: the reading least favourable to a conflict. -/
def communityName : Exception Institution :=
  { source := cantonSource "čl. 22 st. 2"
    holds := fun i => i.forCommunity = true }

/-- Čl. 22 st. 1 (quoted above). Conditions encoded: every institution. Compliant: a name in an official language and in the Latin script. In force
11. 7. 1998 (čl. 74). -/
def latinName : Norm Institution Name :=
  { source := cantonSource "čl. 22 st. 1"
    enacted := 19980711
    scope := fun _ => True
    exceptions := [communityName]
    deontic := .duty fun _ n => n.language ≠ .other ∧ n.script = .latin }

/-- Ustav FBiH čl. I.6 st. 1 (quoted above). Conditions encoded: a publicly founded institution. Allowed: a name in any of the three official languages, in
either official script. -/
def officialScripts : Norm Institution Name :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
        article := "čl. I.6 st. 1" }
    scope := fun i => i.publicFounder = true
    deontic := .permission fun _ n => n.language ≠ .other }

/-- Witness: a municipal library, open to everyone. -/
def witness : Institution := { publicFounder := true, forCommunity := false }

theorem latin_applies (i : Institution) (h : i.forCommunity = false) : latinName.applies i := by
  refine ⟨trivial, fun e he hh => ?_⟩
  have he' : e = communityName := List.mem_singleton.mp he
  subst he'
  have ht : i.forCommunity = true := hh
  rw [h] at ht
  cases ht

theorem unsettled : ¬ Settled latinName officialScripts ∧ ¬ Settled officialScripts latinName :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The script alone: in any official language, for every publicly founded institution not founded for a community or minority. -/
theorem conflict_every_language (i : Institution) (hp : i.publicFounder = true) (hc : i.forCommunity = false) (l : Language)
    (hl : l ≠ .other) : GenuineConflictAt latinName officialScripts i :=
  ⟨⟨latin_applies i hc, Norm.applies_of_no_exceptions rfl hp, ⟨l, .cyrillic⟩, hl, fun h => Script.noConfusion h.2⟩, unsettled⟩

/-- A municipality founds a library and names it in Serbian, in Cyrillic: an official language and script of the Federation (čl. I.6 st. 1), but not the
script čl. 22 st. 1 requires. -/
theorem conflict : GenuineConflict latinName officialScripts :=
  ⟨witness, conflict_every_language witness rfl rfl .serbian (by decide)⟩

/-- Control: a name in the Latin script, in whichever official language, meets čl. 22 st. 1. Only the script collides. -/
theorem latin_script_complies (i : Institution) (n : Name) (hl : n.language ≠ .other) (hs : n.script = .latin) :
    ∃ f, latinName.deontic = .duty f ∧ f i n :=
  ⟨_, rfl, hl, hs⟩

/-- Control: čl. I.6 read as binding the federal authorities only, so that it reaches no institution of the canton. -/
def federalOnly : Norm Institution Name := { officialScripts with scope := fun _ => False }

theorem no_collision_if_federal_only (i : Institution) : ¬ Collide latinName federalOnly i :=
  fun h => h.2.1.1

end BihLaw.Findings.Bih1871
